# -*- coding: utf-8 -*-
"""
av_monitor.py — R7/R8 (спека C:\\AIS\\AI\\Problem\\SPEC_KES_JSON_DELETIONS.md).

Наблюдатель удалений KES: опрашивает журнал Windows «Kaspersky Endpoint Security»
на события Id 302 («Удаление объекта»), фильтрует пути проекта C:\\AIS\\AI,
пишет человекочитаемый лог + досье JSONL для администратора KES (единственный,
кто может добавить исключение), эскалирует и при удалении из кэша descriptions
запускает регенерацию R4 (katalog update).

Только Python (НЕ .ps1 — антивирус атакует скрипты).

Команды:
  python av_monitor.py check [--hours N]     один опрос журнала
  python av_monitor.py loop [-i СЕК]         фоновый цикл (pid-guard, автозапуск
                                             из CatalogService.Update, R7)
  python av_monitor.py report [--days N]     досье для админа KES (R8)
  python av_monitor.py test --fixture FILE   самопроверка парсера (приёмка S2)

Хранение: C:\\AIS\\AI\\Prod\\archives\\AV-MONITOR\\
  av_monitor.log      — лог наблюдателя
  av_dossier.jsonl    — досье (R8): ts, event_id, path, file, threat, sha256, md5,
                        quarantine, exists_now
  av_monitor.state    — контрольная точка (последний опрос, последняя регенерация)
  av_monitor.pid      — pid фонового цикла
"""
import argparse
import json
import os
import re
import subprocess
import sys
import time
from collections import Counter
from datetime import datetime, timedelta
from pathlib import Path

PROD = Path(os.environ.get("AIS_PROD", r"C:\AIS\AI\Prod"))
PROJECT = os.environ.get("AIS_PROJECT_ROOT", r"C:\AIS\AI")
STATE_DIR = PROD / "archives" / "AV-MONITOR"
LOG_FILE = STATE_DIR / "av_monitor.log"
DOSSIER = STATE_DIR / "av_dossier.jsonl"
STATE_FILE = STATE_DIR / "av_monitor.state"
PID_FILE = STATE_DIR / "av_monitor.pid"
KES_LOG = "Kaspersky Endpoint Security"
EVENT_ID = 302
MAX_EVENTS = 800
PS_TIMEOUT = 90
KATALOG_EXE = os.environ.get(
    "KATALOG_EXE",
    str(PROD / "services" / "Katalog" / "Katalog.Cli" / "bin" / "Release" / "net6.0" / "katalog.exe"))
DESC_DIR = Path(os.environ.get(
    "KATALOG_DATA", str(PROD / "services" / "Katalog" / "data"))) / "descriptions"
REGEN_MIN_INTERVAL_MIN = 30

# --- Парсер событий строится ТОЛЬКО на ASCII-якорях (кодировка консоли
# может гасить кириллицу — пути, HEUR:, SHA256/MD5 при этом целы). ---
RE_PATH = re.compile(r'[A-Za-z]:\\[^\r\n"]+')
RE_SIG = re.compile(r'HEUR:[^\r\n]+|not-a-virus:[^\r\n]+|Trojan\.[A-Za-z0-9][A-Za-z0-9.]*')
RE_SHA = re.compile(r'\b[A-F0-9]{64}\b', re.I)
RE_MD5 = re.compile(r'(?<![A-Fa-f0-9])[A-Fa-f0-9]{32}(?![A-Fa-f0-9])')
RE_FILEVAL = re.compile(r'^[^\\/:*?"<>|]+\.[A-Za-z0-9]{1,8}$')
PATH_EXTS = {
    ".json", ".jsonl", ".ps1", ".pyw", ".py", ".txt", ".md", ".csv", ".xml",
    ".html", ".htm", ".bat", ".cmd", ".cs", ".dll", ".exe", ".db", ".enc",
    ".log", ".zip", ".png", ".pdf", ".srd", ".sru", ".srw", ".sra", ".srs",
    ".config", ".yml", ".yaml", ".ini", ".cfg", ".spec",
}


def log(msg: str, echo: bool = False):
    STATE_DIR.mkdir(parents=True, exist_ok=True)
    line = f"{datetime.now().isoformat(timespec='seconds')}  {msg}"
    with LOG_FILE.open("a", encoding="utf-8") as fh:
        fh.write(line + "\n")
    if echo:
        print(line)


def load_state() -> dict:
    try:
        return json.loads(STATE_FILE.read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return {}


def save_state(state: dict):
    STATE_DIR.mkdir(parents=True, exist_ok=True)
    STATE_FILE.write_text(json.dumps(state, ensure_ascii=False, indent=2),
                          encoding="utf-8")


def fetch_events(hours: float) -> list:
    """Опрос журнала KES через PowerShell (subprocess, .ps1-файл НЕ создаётся)."""
    ps = (
        "$OutputEncoding=[Console]::OutputEncoding=[System.Text.UTF8Encoding]::new(); "
        "Get-WinEvent -FilterHashtable @{"
        f"LogName='{KES_LOG}'; Id={EVENT_ID}; StartTime=(Get-Date).AddHours(-{hours})"
        "} -ErrorAction SilentlyContinue | "
        f"Select-Object -First {MAX_EVENTS} "
        "@{n='ts';e={$_.TimeCreated.ToString('o')}},Message | ConvertTo-Json -Compress"
    )
    r = subprocess.run(
        ["powershell", "-NoLogo", "-NonInteractive", "-Command", ps],
        capture_output=True, timeout=PS_TIMEOUT)
    text = r.stdout.decode("utf-8", errors="replace").strip()
    if not text:
        return []
    try:
        data = json.loads(text)
    except ValueError:
        log(f"[WARN] журнал не распарсен (stdout {len(text)} байт)")
        return []
    return data if isinstance(data, list) else [data]


def has_ext(name: str) -> bool:
    return Path(name).suffix.lower() in PATH_EXTS


def parse_event(ev: dict) -> dict | None:
    """Разбор одного события 302. None — событие не про проект C:\\AIS\\AI."""
    msg = ev.get("Message") or ev.get("msg") or ""  # фикстуры используют "msg"
    ts = ev.get("ts") or ""

    proj_paths = [p.strip() for p in RE_PATH.findall(msg)
                  if p.strip().lower().startswith(PROJECT.lower())]
    if not proj_paths:
        return None

    # имя файла: строка-значение после последнего «: », похожая на файл с расширением
    file_name = ""
    for raw_line in msg.splitlines():
        line = raw_line.strip()
        value = line.rsplit(":", 1)[-1].strip() if ":" in line else line
        if RE_FILEVAL.match(value) and has_ext(value) and "\\" not in value:
            file_name = value

    dirs = [p for p in proj_paths if not has_ext(p)]
    if dirs and file_name:
        full = dirs[-1] + "\\" + file_name
    else:
        full = proj_paths[-1]
        file_name = Path(full).name if has_ext(full) else file_name or ""

    m_sha = RE_SHA.search(msg)
    m_md5 = RE_MD5.search(msg)
    m_sig = RE_SIG.search(msg)

    return {
        "ts": ts,
        "event_id": EVENT_ID,
        "path": str(Path(full).parent) if has_ext(full) else full,
        "file": file_name,
        "full": full,
        "threat": m_sig.group(0).strip() if m_sig else "",
        "sha256": m_sha.group(0).upper() if m_sha else "",
        "md5": m_md5.group(0).upper() if m_md5 else "",
        "quarantine": True,
        "exists_now": Path(full).exists(),
    }


def known_keys() -> set:
    keys = set()
    if DOSSIER.is_file():
        with DOSSIER.open(encoding="utf-8") as fh:
            for line in fh:
                try:
                    r = json.loads(line)
                    keys.add((r.get("ts", ""), r.get("full", ""), r.get("sha256", "")))
                except ValueError:
                    continue
    return keys


def append_dossier(records: list):
    STATE_DIR.mkdir(parents=True, exist_ok=True)
    with DOSSIER.open("a", encoding="utf-8") as fh:
        for r in records:
            fh.write(json.dumps(r, ensure_ascii=False) + "\n")


def katalog_running() -> bool:
    try:
        r = subprocess.run(
            ["tasklist", "/FI", "IMAGENAME eq katalog.exe"],
            capture_output=True, text=True, timeout=15)
        return "katalog.exe" in r.stdout.lower()
    except Exception:
        return True  # не смог проверить — консервативно не запускаем


def maybe_regen(new_records: list, state: dict) -> dict:
    """R7: триггер регенерации R4 — если из кэша descriptions удалены файлы."""
    desc_prefix = str(DESC_DIR).lower()
    missing = [r for r in new_records
               if r["full"].lower().startswith(desc_prefix) and not r["exists_now"]]
    if not missing:
        return state

    last = state.get("last_regen")
    if last:
        try:
            elapsed = (datetime.now() - datetime.fromisoformat(last)).total_seconds() / 60
            if elapsed < REGEN_MIN_INTERVAL_MIN:
                log(f"[REGEN] пропущен (последняя регенерация {elapsed:.0f} мин назад)")
                return state
        except ValueError:
            pass

    if not Path(KATALOG_EXE).is_file():
        log(f"[REGEN] katalog.exe не найден: {KATALOG_EXE} — выполните сборку "
            "(dotnet build Katalog.sln -c Release) и katalog update")
        return state
    if katalog_running():
        log("[REGEN] katalog.exe уже работает — пропуск (защита от параллельного update)")
        return state

    log(f"[REGEN] удалено из кэша {len(missing)} файл(ов) — запускаю katalog update (R4)",
        echo=True)
    try:
        r = subprocess.run([KATALOG_EXE, "update"], capture_output=True,
                           timeout=1800, text=True, errors="replace")
        log(f"[REGEN] katalog update завершён, код={r.returncode}")
    except (subprocess.TimeoutExpired, OSError) as ex:
        log(f"[REGEN] ошибка: {ex}")
    state["last_regen"] = datetime.now().isoformat(timespec="seconds")
    return state


def check(hours: float | None = None) -> int:
    state = load_state()
    if hours is None:
        # первый опрос — за сутки, дальше — за 3 часа (дедуп по досье)
        hours = 24.0 if not state else 3.0

    events = fetch_events(hours)
    known = known_keys()
    new_records = []
    for ev in events:
        rec = parse_event(ev)
        if rec is None:
            continue
        key = (rec["ts"], rec["full"], rec["sha256"])
        if key not in known:
            known.add(key)
            new_records.append(rec)

    if new_records:
        append_dossier(new_records)
        for r in new_records:
            log(f"[УДАЛЕНИЕ] {r['full']}  threat={r['threat'] or '?'}  "
                f"exists_now={r['exists_now']}")
        # R7: >0 удалений/час = эскалация
        log(f"[ESCALATION] новых удалений проекта: {len(new_records)} "
            f"(>0/час = эскалация, R7)", echo=True)
        state = maybe_regen(new_records, state)

    state["last_check"] = datetime.now().isoformat(timespec="seconds")
    state["last_hours"] = hours
    save_state(state)
    print(f"Журнал KES: событий Id={EVENT_ID} за {hours:g} ч — {len(events)}; "
          f"новых удалений проекта — {len(new_records)}; "
          f"досье: {DOSSIER}")
    return 0


def report(days: int) -> int:
    """R8: досье для администратора KES одной пачкой, без ручного парсинга."""
    if not DOSSIER.is_file():
        print("Досье пусто — наблюдатель ещё не фиксировал события.")
        return 0
    # ts в досье — aware (+03:00) от .NET ToString('o'); сравнение с наивным
    # datetime.now() бросало TypeError, ВСЕ строки молча пропускались → отчёт = 0.
    since = datetime.now().astimezone() - timedelta(days=days)
    rows = []
    with DOSSIER.open(encoding="utf-8") as fh:
        for line in fh:
            try:
                r = json.loads(line)
                raw = r.get("ts", "")
                try:
                    ts = datetime.fromisoformat(raw)
                except ValueError:
                    # .NET 'o' даёт 7 знаков дроби — срезаем до 6 (приём Python < 3.11)
                    m = re.match(r"^(.*\.\d{6})\d*(.*)$", raw)
                    if not m:
                        raise
                    ts = datetime.fromisoformat(m.group(1) + m.group(2))
                if ts.tzinfo is None:
                    ts = ts.astimezone()
                if ts >= since:
                    rows.append(r)
            except (ValueError, TypeError):
                continue

    by_day = Counter(r["ts"][:10] for r in rows)
    by_threat = Counter(r.get("threat", "?") for r in rows)
    by_dir = Counter(r.get("path", "?") for r in rows)
    # exists_now — снимок на МОМЕНТ события; «сейчас» перепроверяем по диску,
    # иначе отчёт врёт после авто-регенерации (файлы восстановлены, а строка «отсутствует»)
    missing = [r for r in rows if r.get("full") and not Path(r["full"]).exists()]

    print(f"ДОСЬЕ ДЛЯ АДМИНА KES за {days} дн. (R8)")
    print(f"  всего удалений проекта: {len(rows)}")
    print(f"  по дням:  " + ", ".join(f"{d}: {c}" for d, c in sorted(by_day.items())))
    print(f"  сигнатуры: " + "; ".join(f"{t} x{c}" for t, c in by_threat.most_common(5)))
    print(f"  топ каталогов: " + "; ".join(
        f"{d} x{c}" for d, c in by_dir.most_common(5)))
    print(f"  сейчас отсутствует (нет регенерации): {len(missing)}")
    max_day = max(by_day.values()) if by_day else 0
    if max_day >= 10 or missing:
        print("  ЭСКАЛАЦИЯ: передать JSONL администратору KES — запрос исключения на")
        print(f"    {DESC_DIR} и {PROJECT}\\Prod (единственный способ разорвать цикл).")
    print(f"  файл досье (приложить к заявке): {DOSSIER}")
    return 0


def pid_alive(pid: int) -> bool:
    try:
        import ctypes
        k32 = ctypes.windll.kernel32
        h = k32.OpenProcess(0x1000, False, int(pid))  # PROCESS_QUERY_LIMITED_INFORMATION
        if h:
            k32.CloseHandle(h)
            return True
        return False
    except Exception:
        return False


def claim_pid() -> bool:
    """Атомарный захват pid-файла (приёмка: гонка двух EnsureRunning 23.09.2026).

    Прежний read-check-write был небезопасен (TOCTOU): оба стартующих loop
    проверяли файл ДО того, как winner его записывал, — проходили оба (было 2 дубля).
    O_CREAT|O_EXCL: из гонки выигрывает ровно один.
    """
    STATE_DIR.mkdir(parents=True, exist_ok=True)
    for _ in range(4):
        try:
            fd = os.open(PID_FILE, os.O_CREAT | os.O_EXCL | os.O_WRONLY)
            with os.fdopen(fd, "w") as fh:
                fh.write(str(os.getpid()))
            return True
        except FileExistsError:
            try:
                raw = PID_FILE.read_text().strip()
            except OSError:
                return False
            if not raw:
                time.sleep(0.15)   # файл создан, pid ещё пишется — ждём и перечитаем
                continue
            try:
                pid = int(raw)
            except ValueError:
                try:
                    PID_FILE.unlink()
                except OSError:
                    return False
                continue           # мусор в файле — снимаем и пересоздаём
            if pid == os.getpid():
                return True        # это наш собственный захват
            if pid_alive(pid):
                print(f"av_monitor уже работает (pid {pid})")
                return False
            try:
                PID_FILE.unlink()  # владелец умер — снимаем труп
            except OSError:
                return False
    return False


def loop(interval: int) -> int:
    # pid-guard: второй экземпляр не запускаем (R7, атомарно — см. claim_pid)
    if not claim_pid():
        return 0
    log(f"[START] фоновый цикл, интервал {interval} с, pid={os.getpid()}", echo=True)
    try:
        while True:
            try:
                check()
            except Exception as ex:  # наблюдатель не должен падать
                log(f"[ERROR] {ex}")
            time.sleep(interval)
    except KeyboardInterrupt:
        log("[STOP]")
    finally:
        # удаляем только СВОЙ pid: если нас убили силой и loop уже новый — не сносим чужой
        try:
            if PID_FILE.read_text().strip() == str(os.getpid()):
                PID_FILE.unlink()
        except OSError:
            pass
    return 0


def test_fixture(path: str) -> int:
    """Приёмка S2: разбор фикстуры события без доступа к журналу."""
    data = json.loads(Path(path).read_text(encoding="utf-8-sig"))
    if isinstance(data, dict):
        data = [data]
    parsed = [parse_event(ev) for ev in data]
    ok = [p for p in parsed if p]
    for p in ok:
        print(json.dumps(p, ensure_ascii=False, indent=2))
    print(f"Всего событий: {len(data)}, распознано как проект C:\\AIS\\AI: {len(ok)}")
    return 0 if ok else 2


def main():
    ap = argparse.ArgumentParser(description="Наблюдатель удалений KES (R7/R8)")
    sub = ap.add_subparsers(dest="cmd")
    p_check = sub.add_parser("check", help="один опрос журнала")
    p_check.add_argument("--hours", type=float, default=None)
    p_loop = sub.add_parser("loop", help="фоновый цикл")
    p_loop.add_argument("-i", "--interval", type=int, default=180)
    p_rep = sub.add_parser("report", help="досье для админа KES")
    p_rep.add_argument("--days", type=int, default=7)
    p_test = sub.add_parser("test", help="самопроверка парсера")
    p_test.add_argument("--fixture", required=True)
    args = ap.parse_args()

    if args.cmd == "loop":
        return loop(args.interval)
    if args.cmd == "report":
        return report(args.days)
    if args.cmd == "test":
        return test_fixture(args.fixture)
    return check(args.hours)


if __name__ == "__main__":
    sys.exit(main())
