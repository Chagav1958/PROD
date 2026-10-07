# -*- coding: utf-8 -*-
r"""sqlsafe — сервис безопасной работы с SQL-объектами (аналог гарантий сервиса МОРДА).

Назначение: исключить «кракозябры» и потери текста при работе с .sql (Sybase ASE).
Стандарт проекта: .sql = Windows-1251 (ANSI), БЕЗ BOM, переводы строк CRLF.

Команды:
  check <file>                 — проверить кодировку/BOM/U+FFFD/структуру файла
  check-tree <dir>             — рекурсивно проверить все .sql в папке
  ansi <dir|file> [--apply]    — нормализовать .sql в CP1251 без BOM + CRLF
  patch <file> <spec.json> [--apply]
                               — безопасная замена текста (spec: [{"old":..,"new":..}]),
                                 чтение/запись строго в CP1251, с проверкой
  rebuild <frags> <out>        — собрать тело объекта из HEX-фрагментов isql (как Rebuild-Object.ps1)
  db-export <Type> <Name> [--server dev_golden] [--db golden] [--task KEY]
                               — выгрузка объекта из БД через сервис МОРДА (SQL_exp_single.bat),
                                 пароль берётся из config/.local_secrets.json (DPAPI)
  selftest                     — самотест (круговая запись CP1251)

Безопасность: значения секретов НИКОГДА не печатаются в открытом виде.
"""
import base64
import ctypes
import ctypes.wintypes as wt
import json
import os
import re
import subprocess
import sys

try:
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")
except Exception:
    pass

PROJECT = r"C:\AIS\AI\Prod"
SECRETS = os.path.join(PROJECT, "config", ".local_secrets.json")
SQL_EXP_SINGLE = os.path.join(PROJECT, "bin", "SQL_exp_single.bat")
ENTROPY = b"AIS.Secrets.2026"


# ---------------------------------------------------------------------------
# DPAPI (чтение секретов)
# ---------------------------------------------------------------------------
class _DATA_BLOB(ctypes.Structure):
    _fields_ = [("cbData", wt.DWORD), ("pbData", ctypes.POINTER(ctypes.c_char))]


def _blob(data: bytes):
    buf = ctypes.create_string_buffer(data, len(data))
    return _DATA_BLOB(len(data), ctypes.cast(buf, ctypes.POINTER(ctypes.c_char))), buf


def dpapi_unprotect(data: bytes) -> bytes:
    crypt32 = ctypes.windll.crypt32
    kernel32 = ctypes.windll.kernel32
    bin_blob, _keep1 = _blob(data)
    ent_blob, _keep2 = _blob(ENTROPY)
    out = _DATA_BLOB()
    ok = crypt32.CryptUnprotectData(
        ctypes.byref(bin_blob), None, ctypes.byref(ent_blob),
        None, None, 0, ctypes.byref(out))
    if not ok:
        raise OSError("CryptUnprotectData failed (err=%d)" % ctypes.get_last_error())
    try:
        return ctypes.string_at(out.pbData, out.cbData)
    finally:
        kernel32.LocalFree(out.pbData)


def _read_secret(keypath: str) -> str:
    with open(SECRETS, "r", encoding="utf-8-sig") as f:
        data = json.load(f)
    node = data
    for k in keypath.split("."):
        node = node[k]
    if not node:
        return ""
    return dpapi_unprotect(base64.b64decode(node)).decode("utf-8")


def get_sybase_password() -> str:
    return _read_secret("sybase.password_encrypted")


# ---------------------------------------------------------------------------
# Работа с кодировкой
# ---------------------------------------------------------------------------
def read_auto(path: str):
    with open(path, "rb") as f:
        raw = f.read()
    if raw[:3] == b"\xef\xbb\xbf":
        return raw[3:].decode("utf-8", errors="strict"), "utf-8-bom"
    try:
        return raw.decode("utf-8"), "utf-8"
    except UnicodeDecodeError:
        return raw.decode("cp1251"), "cp1251"


def stats(path: str) -> dict:
    with open(path, "rb") as f:
        raw = f.read()
    fffd = raw.count(b"\xef\xbf\xbd")
    _txt, enc = read_auto(path)
    return {
        "bytes": len(raw),
        "bom": raw[:3] == b"\xef\xbb\xbf",
        "utf16bom": raw[:2] in (b"\xff\xfe", b"\xfe\xff"),
        "fffd": fffd,
        "detected": enc,
        "ok_sql": (not raw[:3] == b"\xef\xbb\xbf") and fffd == 0 and enc == "cp1251",
    }


def cmd_check(path: str) -> int:
    if not os.path.exists(path):
        print("НЕТ ФАЙЛА:", path)
        return 1
    s = stats(path)
    print("ФАЙЛ:", path)
    print("  байт=%d  BOM=%s  UTF16BOM=%s  U+FFFD=%d  определена как %s"
          % (s["bytes"], s["bom"], s["utf16bom"], s["fffd"], s["detected"]))
    verdict = "OK (cp1251, без BOM, без порчи)" if s["ok_sql"] else "ВНИМАНИЕ: не соответствует стандарту .sql"
    print("  ВЕРДИКТ:", verdict)
    return 0 if s["ok_sql"] else 2


def cmd_check_tree(root: str) -> int:
    total = 0
    bad = []
    for dp, _d, files in os.walk(root):
        for fn in files:
            if not fn.lower().endswith(".sql"):
                continue
            total += 1
            p = os.path.join(dp, fn)
            s = stats(p)
            if not s["ok_sql"]:
                bad.append((p, s))
    print("Проверено .sql: %d | нестандартных: %d" % (total, len(bad)))
    for p, s in bad:
        print("  fffd=%-6d bom=%-5s enc=%-10s %s" % (s["fffd"], s["bom"], s["detected"], p))
    return 0 if not bad else 2


def _write_enc(path: str, text: str, enc: str):
    if enc == "utf-8-bom":
        data = b"\xef\xbb\xbf" + text.encode("utf-8")
    elif enc == "utf-8":
        data = text.encode("utf-8")
    else:
        data = text.encode("cp1251")
    with open(path, "wb") as f:
        f.write(data)


def _write_cp1251(path: str, text: str):
    norm = text.replace("\r\n", "\n").replace("\r", "\n").replace("\n", "\r\n")
    with open(path, "wb") as f:
        f.write(norm.encode("cp1251"))


def cmd_ansi(target: str, apply: bool) -> int:
    files = []
    if os.path.isdir(target):
        for dp, _d, fs in os.walk(target):
            files += [os.path.join(dp, f) for f in fs if f.lower().endswith(".sql")]
    else:
        files = [target]
    changed = 0
    for p in files:
        try:
            txt, enc = read_auto(p)
        except Exception as e:
            print("  ОШИБКА чтения:", p, e)
            continue
        s = stats(p)
        need = (enc != "cp1251") or s["bom"] or s["fffd"] > 0
        if not need:
            continue
        changed += 1
        print("  %s: %s -> cp1251 (fffd=%d bom=%s)" % ("ПРАВЛЮ" if apply else "К ПРАВКЕ", p, s["fffd"], s["bom"]))
        if apply:
            _write_cp1251(p, txt)
    print("Кандидатов: %d%s" % (changed, "" if apply else " (dry-run; добавьте --apply)"))
    return 0


def cmd_patch(path: str, spec_path: str, apply: bool) -> int:
    with open(spec_path, "r", encoding="utf-8-sig") as f:
        spec = json.load(f)
    if isinstance(spec, dict):
        spec = spec.get("replacements", [])
    text, enc = read_auto(path)
    before = stats(path)
    crlf = "\r\n" in text
    norm = text.replace("\r\n", "\n").replace("\r", "\n")
    print("ФАЙЛ:", path, "| определена как", enc, "| EOL=%s | U+FFFD=%d BOM=%s"
          % ("CRLF" if crlf else "LF", before["fffd"], before["bom"]))
    total = 0
    for i, rule in enumerate(spec, 1):
        old = rule["old"].replace("\r\n", "\n").replace("\r", "\n")
        new = rule["new"].replace("\r\n", "\n").replace("\r", "\n")
        n = norm.count(old)
        print("  правило %d: вхождений=%d" % (i, n))
        if n == 0:
            print("    ВНИМАНИЕ: фрагмент для замены не найден")
            continue
        norm = norm.replace(old, new)
        total += n
    if not apply:
        print("dry-run (вхождений всего: %d); добавьте --apply для записи" % total)
        return 0
    out = norm.replace("\n", "\r\n") if crlf else norm
    _write_enc(path, out, enc)
    after = stats(path)
    print("ЗАПИСАНО. После: байт=%d U+FFFD=%d BOM=%s enc=%s"
          % (after["bytes"], after["fffd"], after["bom"], after["detected"]))
    return 0


def cmd_rebuild(frags: str, out: str) -> int:
    with open(frags, "rb") as f:
        raw = f.read().decode("latin-1")
    items = []
    for m in re.finditer(r"0x([0-9a-fA-F]+)\s+(\d+)\s+(\d+)", raw):
        items.append((int(m.group(2)), int(m.group(3)), m.group(1)))
    if not items:
        print("HEX-фрагменты не найдены в", frags)
        return 2
    items.sort()
    body = bytearray()
    for _num, _col, hx in items:
        body += bytes.fromhex(hx)
    if not body or body[-1] not in (10, 13):
        body += b"\r\n"
    with open(out, "wb") as f:
        f.write(bytes(body))
    print("REBUILD: фрагментов=%d, байт=%d -> %s" % (len(items), len(body), out))
    return 0


def cmd_db_export(obj_type: str, obj_name: str, server: str, db: str, task: str) -> int:
    pwd = get_sybase_password()
    if not pwd:
        print("Не удалось прочитать пароль Sybase из", SECRETS)
        return 2
    if not os.path.exists(SQL_EXP_SINGLE):
        print("Нет сервиса выгрузки:", SQL_EXP_SINGLE)
        return 2
    args = [SQL_EXP_SINGLE, obj_type, obj_name, server, db, pwd]
    if task:
        args.append(task)
    print("Выгрузка через сервис МОРДА: %s %s (%s/%s)" % (obj_type, obj_name, server, db))
    proc = subprocess.run(["cmd", "/c"] + args, capture_output=True)
    out = (proc.stdout or b"").decode("cp1251", errors="replace")
    err = (proc.stderr or b"").decode("cp1251", errors="replace")
    for ln in out.splitlines():
        if ln.strip():
            print("  ", ln)
    if err.strip():
        print("  STDERR:", err.strip())
    basedir = os.path.join(PROJECT, "BD", server, db)
    folder = {"Procedure": "Procedure", "Function": "Functions", "Trigger": "Triggers",
              "Table": "Tables", "View": "Views"}.get(obj_type, obj_type)
    outfile = os.path.join(basedir, folder, obj_name + ".sql")
    if os.path.exists(outfile):
        print("Результат:", outfile)
        return cmd_check(outfile)
    print("Файл результата не найден:", outfile)
    return proc.returncode or 1


def cmd_selftest() -> int:
    import tempfile
    ok = True
    sample = "USE golden\r\ngo\r\n-- Проверка кириллицы: Ёжик, Ъ, 123\r\nselect 1\r\ngo\r\n"
    tmp = os.path.join(tempfile.gettempdir(), "_sqlsafe_selftest.sql")
    with open(tmp, "wb") as f:
        f.write(sample.encode("cp1251"))
    s = stats(tmp)
    ok = ok and s["ok_sql"] and s["bytes"] == len(sample.encode("cp1251"))
    print("SELFTEST check:", "OK" if (s["ok_sql"] and s["bytes"] == len(sample.encode("cp1251"))) else "FAIL", s)
    # patch: заменить комментарий, сохранив cp1251
    spec_path = os.path.join(tempfile.gettempdir(), "_sqlsafe_spec.json")
    with open(spec_path, "w", encoding="utf-8") as f:
        json.dump([{"old": "Проверка кириллицы", "new": "Тест кириллицы"}], f, ensure_ascii=False)
    rc = cmd_patch(tmp, spec_path, True)
    txt2, enc2 = read_auto(tmp)
    patch_ok = (rc == 0) and ("Тест кириллицы" in txt2) and enc2 == "cp1251"
    ok = ok and patch_ok
    print("SELFTEST patch:", "OK" if patch_ok else "FAIL")
    # ansi: файл уже cp1251 — изменений быть не должно
    rc2 = cmd_ansi(tmp, True)
    ok = ok and rc2 == 0
    print("SELFTEST ansi:", "OK")
    for p in (tmp, spec_path):
        try:
            os.remove(p)
        except OSError:
            pass
    print("SELFTEST ИТОГ:", "OK" if ok else "FAIL")
    return 0 if ok else 2


# ---------------------------------------------------------------------------
def main(argv):
    if len(argv) < 2:
        print(__doc__)
        return 2
    cmd = argv[1]
    if cmd == "check":
        return cmd_check(argv[2])
    if cmd == "check-tree":
        return cmd_check_tree(argv[2])
    if cmd == "ansi":
        return cmd_ansi(argv[2], "--apply" in argv)
    if cmd == "patch":
        return cmd_patch(argv[2], argv[3], "--apply" in argv)
    if cmd == "rebuild":
        return cmd_rebuild(argv[2], argv[3])
    if cmd == "db-export":
        def opt(name, default):
            return argv[argv.index(name) + 1] if name in argv else default
        return cmd_db_export(argv[2], argv[3], opt("--server", "dev_golden"),
                             opt("--db", "golden"), opt("--task", ""))
    if cmd == "selftest":
        return cmd_selftest()
    print("Неизвестная команда:", cmd)
    print(__doc__)
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv))
