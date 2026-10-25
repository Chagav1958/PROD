#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""do_common.py — общий слой журналов ДО проекта Prod (GOVT-13 S11).

Зачем:
  * единый технический журнал ДО в C:\\AIS\\AI\\Prod\\logs\\do\\<имя>\\ (НЕ в %TEMP%);
  * ЯВНЫЙ источник для команды ОБР: каждое ДО пишет ``last_event.json`` с точным
    путём своего журнала — вместо эвристики «самый свежий файл в %TEMP%»;
  * обратная совместимость 1 релиз: чтение старых путей
    (``%TEMP%\\tech_journal_*.log`` и ``Prod\\temp\\last_output.log``).

Библиотека журнала — общий сервис DoKit (``Service\\services\\DoKit``, СТАНДАРТ3).
Если DoKit недоступен, используется встроенный минимальный ``Journal`` с тем же
форматом строк и тем же каталогом по умолчанию.

Правила GOVT: код общих сервисов — в ``Service\\services\\``; здесь только тонкий
проектный слой-обёртка (пути проекта Prod и файл события ДО).
"""

import io
import json
import os
import sys
from datetime import datetime
from pathlib import Path

try:
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    sys.stderr.reconfigure(encoding="utf-8", errors="replace")
except Exception:
    pass

PROJECT_ROOT = r"C:\AIS\AI\Prod"
LOGS_DO_ROOT = os.path.join(PROJECT_ROOT, "logs", "do")
DOKIT_DIR = r"C:\AIS\AI\Service\services\DoKit"

# Старые (совместимость 1 релиз) источники вывода
LEGACY_LAST_OUTPUT = os.path.join(PROJECT_ROOT, "temp", "last_output.log")
LEGACY_TEMP_GLOB = "tech_journal_*.log"


# --------------------------------------------------------------------- DoKit

def load_dokit():
    """Подключить библиотеку DoKit (СТАНДАРТ3). None, если недоступна."""
    try:
        if DOKIT_DIR not in sys.path:
            sys.path.insert(0, DOKIT_DIR)
        import dokit  # noqa: WPS433
        return dokit
    except Exception:
        return None


class _MiniJournal:
    """Минимальная замена DoKit.Journal (тот же формат и каталог)."""

    LEVELS = ("DEBUG", "INFO", "CLICK", "AUTOTEST", "WARN", "ERROR")

    def __init__(self, name, journal_dir=None, json_mode=False):
        self.name = name
        self.dir = Path(journal_dir) if journal_dir else Path(LOGS_DO_ROOT) / name
        self.dir.mkdir(parents=True, exist_ok=True)
        stamp = datetime.now().strftime("%Y%m%d_%H%M%S")
        self.path = self.dir / ("tech_journal_%s.log" % stamp)
        self.json_path = self.dir / ("tech_journal_%s.jsonl" % stamp)
        self.json_mode = bool(json_mode)
        self._fh = io.open(self.path, "w", encoding="utf-8", newline="\n")
        self._jfh = io.open(self.json_path, "w", encoding="utf-8", newline="\n") if self.json_mode else None
        self._quiet = sys.stdout is None

    def _write(self, level, msg):
        level = level.upper()
        if level not in self.LEVELS:
            level = "INFO"
        ts = datetime.now().strftime("%H:%M:%S.%f")[:-3]
        line = "[%s] [%s] %s" % (ts, level, msg)
        try:
            self._fh.write(line + "\n")
            self._fh.flush()
        except OSError:
            pass
        if self._jfh:
            try:
                self._jfh.write(json.dumps({
                    "ts": datetime.now().isoformat(timespec="milliseconds"),
                    "level": level, "event": self.name, "msg": str(msg),
                }, ensure_ascii=False) + "\n")
                self._jfh.flush()
            except OSError:
                pass
        if not self._quiet:
            try:
                print(line)
            except Exception:
                pass

    def debug(self, m): self._write("DEBUG", m)
    def info(self, m): self._write("INFO", m)
    def click(self, m): self._write("CLICK", m)
    def autotest(self, m): self._write("AUTOTEST", m)
    def warn(self, m): self._write("WARN", m)
    def error(self, m): self._write("ERROR", m)

    def text(self):
        try:
            return io.open(self.path, encoding="utf-8", errors="replace").read()
        except OSError:
            return ""

    def rotate(self, max_bytes=10 * 1024 * 1024, keep=5):
        files = sorted(self.dir.glob("tech_journal_*.log"),
                       key=lambda p: p.stat().st_mtime, reverse=True)
        removed = 0
        for i, p in enumerate(files):
            if i >= keep or p.stat().st_size > max_bytes:
                try:
                    p.unlink()
                    removed += 1
                except OSError:
                    pass
        return removed

    def close(self):
        for fh in (self._fh, self._jfh):
            try:
                if fh:
                    fh.close()
            except Exception:
                pass


def make_journal(name, journal_dir=None, json_mode=False, version=""):
    """Создать журнал ДО: DoKit, если доступен, иначе встроенный мини-журнал."""
    dokit = load_dokit()
    if dokit is not None:
        j = dokit.Journal(name, journal_dir=journal_dir, json_mode=json_mode, version=version)
        # pythonw (без консоли): print() в DoKit уронил бы ДО
        if sys.stdout is None:
            j._quiet = True
        return j
    j = _MiniJournal(name, journal_dir=journal_dir, json_mode=json_mode)
    if version:
        j.info("version: %s" % version)
    return j


# --------------------------------------------------------------- события ДО

def journal_dir_for(name):
    return Path(LOGS_DO_ROOT) / name


def event_path(name):
    return journal_dir_for(name) / "last_event.json"


def _atomic_write_json(path, obj):
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    tmp = path.with_name(path.name + ".tmp%d" % os.getpid())
    tmp.write_text(json.dumps(obj, ensure_ascii=False, indent=2), encoding="utf-8")
    last = None
    for _ in range(6):
        try:
            os.replace(tmp, path)
            return True
        except PermissionError as e:  # антивирус/индексатор держит файл
            last = e
            import time
            time.sleep(0.05)
    if last:
        raise last
    return False


def record_event(name, journal=None, event="start", extra=None):
    """Записать ЯВНОЕ событие ДО (last_event.json + events.jsonl).

    Именно этот файл читает команда ОБР: источник журнала берётся отсюда,
    а не по свежести файлов в %TEMP%.
    """
    rec = {
        "do": name,
        "event": event,
        "ts": datetime.now().isoformat(timespec="seconds"),
        "pid": os.getpid(),
        "journal": str(journal.path) if journal is not None else None,
        "journal_dir": str(journal.dir) if journal is not None else str(journal_dir_for(name)),
        "jsonl": str(getattr(journal, "json_path", "")) if journal is not None else None,
        "argv": list(sys.argv),
        "legacy": {
            "last_output": LEGACY_LAST_OUTPUT,
            "temp_glob": os.path.join(os.environ.get("TEMP", "%TEMP%"), LEGACY_TEMP_GLOB),
        },
    }
    if extra:
        rec.update(extra)
    try:
        _atomic_write_json(event_path(name), rec)
        with io.open(journal_dir_for(name) / "events.jsonl", "a", encoding="utf-8") as fh:
            fh.write(json.dumps(rec, ensure_ascii=False) + "\n")
    except Exception:
        pass
    return rec


def read_last_event(name):
    try:
        return json.loads(Path(event_path(name)).read_text(encoding="utf-8-sig"))
    except Exception:
        return None


def list_events():
    """Все ДО, у которых есть last_event.json (в порядке свежести события)."""
    root = Path(LOGS_DO_ROOT)
    out = []
    if not root.exists():
        return out
    for d in sorted(root.iterdir()):
        if not d.is_dir():
            continue
        ev = read_last_event(d.name)
        if ev:
            out.append(ev)
    out.sort(key=lambda e: e.get("ts") or "", reverse=True)
    return out


def newest_journal_in(dirpath):
    d = Path(dirpath)
    if not d.exists():
        return None
    files = sorted(d.glob("tech_journal_*.log"),
                   key=lambda p: p.stat().st_mtime, reverse=True)
    return files[0] if files else None


def resolve_journal(ev):
    """Точный путь журнала по событию ДО. Возвращает (path, source) или (None, причина)."""
    if not ev:
        return None, "нет события ДО"
    j = ev.get("journal")
    if j and Path(j).exists():
        return Path(j), "событие ДО (last_event.json)"
    # журнал мог быть удалён ротацией — берём самый свежий в каталоге ДО
    d = ev.get("journal_dir") or str(journal_dir_for(ev.get("do", "")))
    n = newest_journal_in(d)
    if n:
        return n, "каталог ДО (свежий в %s)" % d
    if j:
        return Path(j), "событие ДО (файл отсутствует)"
    return None, "нет журнала"


# ------------------------------------------------------- старые пути (1 релиз)

def legacy_sources():
    """Старые источники вывода (совместимость 1 релиз). Возвращает список dict."""
    out = []
    lo = Path(LEGACY_LAST_OUTPUT)
    if lo.exists():
        out.append({
            "source": "МОРДА (старое: temp\\last_output.log)",
            "path": str(lo),
            "mtime": lo.stat().st_mtime,
            "legacy": True,
        })
    temp = os.environ.get("TEMP", "")
    if temp:
        for p in Path(temp).glob(LEGACY_TEMP_GLOB):
            try:
                out.append({
                    "source": "МОРДА2 (старое: %%TEMP%%\\%s)" % p.name,
                    "path": str(p),
                    "mtime": p.stat().st_mtime,
                    "legacy": True,
                })
            except OSError:
                pass
    return out
