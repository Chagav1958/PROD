# -*- coding: utf-8 -*-
"""spec_check.py — исполняемые проверки приёмки для спек OpenSpec (SDD).

В секции «Исполняемые проверки» спеки spec.md размещаются блоки:

    ```check sql S1 expect=value>0
    SELECT COUNT(*) FROM sysobjects WHERE type = 'P'
    ```

    ```check file S2 path=C:\\path\\to\\file.md expect=contains:SDD
    ```

Запуск (из корня проекта, где лежит scripts\\):
    scripts\\spec_check.bat <spec.md>

Коды выхода: 0 — все проверки зелёные; 1 — есть FAIL/ERROR/SKIP
(SKIP переводится в 0 флагом --allow-skip); 2 — ошибка разбора спеки/аргументов.

Пароль БД: --password > переменная окружения AIS_SYBASE_PASSWORD >
DPAPI-расшифровка secrets-файла проекта. Пароль никогда не печатается и не пишется
в отчёты.

ПЕРЕНОС НА ДРУГОЙ ПК/ПРОЕКТ. Настройки берутся из spec_check.config.json в корне
проекта (или из --config <файл>); файл необязателен — при его отсутствии действуют
значения по умолчанию, совместимые с проектом AIS. Ключи:
    isql_path        полный путь к isql.exe (по умолчанию ищется в PATH);
    login            логин БД по умолчанию;
    default_server   сервер БД по умолчанию;
    default_database база данных по умолчанию;
    dpapi_entropy    entropy для DPAPI (только Windows);
    sql_encoding     кодировка SQL-файлов (по умолчанию cp1251);
    secrets_file     файл с password_encrypted (по умолчанию config\\.local_secrets.json);
    config_file      файл с настройками подключения (по умолчанию config\\config.json);
    timeout_sec      таймаут SQL-проверки, сек.

Правила: без .ps1; секреты не в git и не в логах.
"""

import argparse
import base64
import ctypes
import ctypes.wintypes as wintypes
import json
import os
import re
import shutil
import subprocess
import sys

PROD = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CONFIG_JSON = os.path.join(PROD, "config", "config.json")
SECRETS_JSON = os.path.join(PROD, "config", ".local_secrets.json")
DPAPI_ENTROPY = "AIS.Secrets.2026"
SQL_TMP_DIR = os.path.join(PROD, "temp", "spec_check")
ISQL_TIMEOUT_SEC = 60
ISQL_EXE = "isql"              # имя в PATH либо полный путь к isql.exe
SQL_ENCODING = "cp1251"        # кодировка SQL-файлов (правило проекта: Windows-1251)
# логин БД НЕ зашит в код: задаётся spec_check.config.json -> "login",
# переменной окружения AIS_DB_LOGIN или флагом --login
DEFAULT_LOGIN = os.environ.get("AIS_DB_LOGIN", "")
DEFAULT_SERVER = "dev_golden"   # сервер БД по умолчанию
DEFAULT_DATABASE = "golden"    # база данных по умолчанию
CONFIG_NAME = "spec_check.config.json"

CHECK_START_RE = re.compile(r"^\s*```check\s+(\S+)\s+(S\d+)\s*(.*?)\s*$")
SCEN_HEAD_RE = re.compile(r"^##+\s*(.*приёмк.*|.*acceptance.*)\s*$", re.IGNORECASE)
SCEN_INLINE_RE = re.compile(r"\bS\d+\b")
EXPECT_RE = re.compile(r"^(rows|value)(=|>=|<=|>|<)(\d+)$")
ISQL_ERR_RE = re.compile(r"^(Msg \d+|Error:|CT-LIBRARY|Login failed|Seriously bad message)", re.IGNORECASE)

EXIT_OK, EXIT_FAIL, EXIT_USAGE = 0, 1, 2


# ------------------------------------------------------------------- конфигурация

def _as_bool(v):
    if isinstance(v, bool):
        return v
    return str(v).strip().lower() in ("1", "true", "yes", "on", "да")

def _as_int(v, default=None):
    try:
        return int(v)
    except (TypeError, ValueError):
        return default

def load_config(path=None):
    """Читает spec_check.config.json (корень проекта или --config).

    Необязательный файл: при его отсутствии действуют значения по умолчанию,
    совместимые с проектом AIS. Возвращает список применённых ключей.
    """
    global CONFIG_JSON, SECRETS_JSON, DPAPI_ENTROPY, SQL_TMP_DIR, ISQL_TIMEOUT_SEC
    global ISQL_EXE, SQL_ENCODING, DEFAULT_LOGIN, DEFAULT_SERVER, DEFAULT_DATABASE
    cfg_path = path or os.path.join(PROD, CONFIG_NAME)
    if not os.path.isfile(cfg_path):
        return []
    try:
        with open(cfg_path, encoding="utf-8-sig") as f:
            cfg = json.load(f)
        if not isinstance(cfg, dict):
            raise ValueError("ожидался объект JSON")
    except Exception as e:
        print(f"[SPEC] конфиг не прочитан ({os.path.basename(cfg_path)}): {e}")
        return []

    applied = []

    def take(key, setter, conv=None):
        if key in cfg and cfg[key] not in (None, ""):
            try:
                val = conv(cfg[key]) if conv else cfg[key]
                if val is None:
                    print(f"[SPEC] ключ {key!r} не применён: ожидалось число, получено {cfg[key]!r}")
                    return
                setter(val)
                applied.append(f"{key}={cfg[key]}")
            except Exception as e:
                print(f"[SPEC] ключ {key!r} не применён: {e}")

    take("isql_path", lambda v: set_isql(v))
    take("login", lambda v: set_login(v))
    take("default_server", lambda v: set_default_server(v))
    take("default_database", lambda v: set_default_database(v))
    take("dpapi_entropy", lambda v: set_entropy(v))
    take("sql_encoding", lambda v: set_encoding(v))
    take("secrets_file", lambda v: set_secrets(v))
    take("config_file", lambda v: set_config(v))
    take("timeout_sec", lambda v: set_timeout(v), _as_int)
    return applied

def set_isql(v):
    global ISQL_EXE
    ISQL_EXE = str(v).strip('"')

def set_login(v):
    global DEFAULT_LOGIN
    DEFAULT_LOGIN = str(v)

def set_default_server(v):
    global DEFAULT_SERVER
    DEFAULT_SERVER = str(v)

def set_default_database(v):
    global DEFAULT_DATABASE
    DEFAULT_DATABASE = str(v)

def set_entropy(v):
    global DPAPI_ENTROPY
    DPAPI_ENTROPY = str(v)

def set_encoding(v):
    global SQL_ENCODING
    SQL_ENCODING = str(v)

def set_timeout(v):
    global ISQL_TIMEOUT_SEC
    ISQL_TIMEOUT_SEC = v

def set_secrets(v):
    global SECRETS_JSON
    SECRETS_JSON = os.path.join(PROD, str(v))

def set_config(v):
    global CONFIG_JSON
    CONFIG_JSON = os.path.join(PROD, str(v))

def resolve_isql():
    """Путь к isql: явный путь из конфига, затем поиск в PATH."""
    if os.path.isfile(ISQL_EXE):
        return ISQL_EXE
    return shutil.which(ISQL_EXE) or (ISQL_EXE if os.path.isabs(ISQL_EXE) else None)


# ---------------------------------------------------------------- спецификация

def read_text(path):
    """Чтение файла: UTF-8 (с BOM или без), fallback — CP1251."""
    with open(path, "rb") as f:
        raw = f.read()
    try:
        return raw.decode("utf-8-sig")
    except UnicodeDecodeError:
        return raw.decode("cp1251", errors="replace")


def parse_spec(path):
    """Возвращает (текст, id сценариев из раздела приёмки, список проверок)."""
    if not os.path.isfile(path):
        raise SystemExit(f"[SPEC] файл спеки не найден: {path}")
    text = read_text(path)
    lines = text.splitlines()

    # Сценарии приёмки: первый заголовок, содержащий «приёмк»/«acceptance».
    scen_ids = []
    in_section = False
    for i, line in enumerate(lines):
        if SCEN_HEAD_RE.match(line):
            in_section = True
            continue
        if in_section and re.match(r"^##\s", line):
            break
        if in_section:
            scen_ids.extend(SCEN_INLINE_RE.findall(line))
    if not scen_ids:
        # Фолбэк: точки-списки вида «- S1: ...» по всему документу.
        for line in lines:
            m = re.match(r"^\s*[-*]\s*(S\d+)\s*[:：]", line)
            if m:
                scen_ids.append(m.group(1))
    scen_ids = list(dict.fromkeys(scen_ids))

    # Блоки ```check ... ``` до закрывающих ```
    checks = []
    i = 0
    while i < len(lines):
        m = CHECK_START_RE.match(lines[i])
        if not m:
            i += 1
            continue
        kind, sid, attr_str = m.group(1), m.group(2), m.group(3)
        body = []
        i += 1
        while i < len(lines) and not lines[i].strip().startswith("```"):
            body.append(lines[i])
            i += 1
        if i >= len(lines):
            raise SystemExit(f"[SPEC] блок check {sid} не закрыт тройными кавычками")
        attrs = parse_attrs(attr_str)
        checks.append({"kind": kind, "sid": sid, "attrs": attrs,
                       "body": "\n".join(body).strip(), "line": None})
        i += 1
    return text, scen_ids, checks


def parse_attrs(s):
    """Аргументы вида key=value; значения с пробелами — в двойных кавычках.
    shlex не используется: posix-режим съедает обратные слэши в путях C:\\..."""
    attrs = {}
    for m in re.finditer(r'(\w+)\s*=\s*(?:"([^"]*)"|(\S+))', s):
        attrs[m.group(1)] = m.group(2) if m.group(2) is not None else m.group(3)
    residue = re.sub(r'(\w+)\s*=\s*(?:"[^"]*"|\S+)', '', s).strip()
    if residue:
        raise SystemExit(f"[SPEC] неверный аргумент блока check: {residue!r} "
                         f"(нужен key=value; значения с пробелами — в двойных кавычках)")
    return attrs


# ------------------------------------------------------------- секреты / DPAPI

class _DATA_BLOB(ctypes.Structure):
    _fields_ = (("cbData", wintypes.DWORD), ("pbData", ctypes.POINTER(ctypes.c_byte)))


def dpapi_unprotect(b64_value, entropy=DPAPI_ENTROPY):
    """Расшифровка DPAPI CurrentUser с entropy (совместимо с SetupSecrets C#)."""
    data = base64.b64decode(b64_value)
    ent = entropy.encode("utf-8")
    buf_data = ctypes.create_string_buffer(data, len(data))
    buf_ent = ctypes.create_string_buffer(ent, len(ent))
    in_blob = _DATA_BLOB(len(data), ctypes.cast(buf_data, ctypes.POINTER(ctypes.c_byte)))
    ent_blob = _DATA_BLOB(len(ent), ctypes.cast(buf_ent, ctypes.POINTER(ctypes.c_byte)))
    out_blob = _DATA_BLOB()

    crypt32 = ctypes.WinDLL("crypt32", use_last_error=True)
    crypt32.CryptUnprotectData.argtypes = [ctypes.POINTER(_DATA_BLOB), ctypes.c_void_p,
                                            ctypes.POINTER(_DATA_BLOB), ctypes.c_void_p,
                                            ctypes.c_void_p, wintypes.DWORD,
                                            ctypes.POINTER(_DATA_BLOB)]
    crypt32.CryptUnprotectData.restype = wintypes.BOOL
    CRYPTPROTECT_UI_FORBIDDEN = 0x1
    ok = crypt32.CryptUnprotectData(ctypes.byref(in_blob), None, ctypes.byref(ent_blob),
                                     None, None, CRYPTPROTECT_UI_FORBIDDEN, ctypes.byref(out_blob))
    if not ok:
        raise OSError(ctypes.get_last_error(), "CryptUnprotectData failed")
    try:
        return ctypes.string_at(out_blob.pbData, out_blob.cbData).decode("utf-8")
    finally:
        ctypes.WinDLL("kernel32", use_last_error=True).LocalFree(out_blob.pbData)


def get_password(cli_password):
    """Цепочка: --password > AIS_SYBASE_PASSWORD > DPAPI из секретов. Пароль не логируется."""
    if cli_password:
        return cli_password, "--password"
    env = os.environ.get("AIS_SYBASE_PASSWORD")
    if env:
        return env, "AIS_SYBASE_PASSWORD"
    for src in (SECRETS_JSON, CONFIG_JSON):
        try:
            with open(src, encoding="utf-8-sig") as f:
                val = (json.load(f).get("sybase") or {}).get("password_encrypted") or ""
            if not val:
                continue
            return dpapi_unprotect(val), f"DPAPI:{os.path.basename(src)}"
        except SystemExit:
            raise
        except Exception:
            continue
    return None, ""


def db_defaults(server, database):
    """Сервер/БД по умолчанию: аргументы > config.json проекта > spec_check.config.json."""
    try:
        with open(CONFIG_JSON, encoding="utf-8-sig") as f:
            cfg = json.load(f)
        return (server or cfg.get("bd_current_server") or DEFAULT_SERVER,
                database or cfg.get("bd_database") or DEFAULT_DATABASE)
    except Exception:
        return (server or DEFAULT_SERVER, database or DEFAULT_DATABASE)


# ------------------------------------------------------------------- выполнение

def check_file(check, spec_dir):
    """Файловая проверка. Возвращает (ok, detail)."""
    a = check["attrs"]
    if "path" not in a:
        return False, "нет аргумента path"
    path = os.path.expandvars(a["path"].strip('"'))
    if not os.path.isabs(path):
        path = os.path.join(spec_dir, path)
    expect = a.get("expect", "exists")

    if expect in ("exists", "missing"):
        hit = os.path.exists(path)
        ok = hit if expect == "exists" else not hit
        return ok, f"{'найден' if hit else 'не найден'}: {path}"
    if not os.path.isfile(path):
        return False, f"файл не найден: {path}"

    raw = open(path, "rb").read()
    if expect == "bom":
        return raw.startswith(b"\xef\xbb\xbf"), f"BOM={'есть' if raw.startswith(b'\xef\xbb\xbf') else 'нет'}: {path}"
    if expect == "nobom":
        return not raw.startswith(b"\xef\xbb\xbf"), f"BOM={'есть' if raw.startswith(b'\xef\xbb\xbf') else 'нет'}: {path}"
    if expect.startswith("contains:") or expect.startswith("notcontains:"):
        needle = expect.split(":", 1)[1]
        try:
            text = raw.decode("utf-8-sig")
        except UnicodeDecodeError:
            text = raw.decode("cp1251", errors="replace")
        hit = needle in text
        ok = hit if expect.startswith("contains:") else not hit
        return ok, f"{'найден' if hit else 'НЕ найден'} текст {needle!r}: {path}"
    return False, f"неизвестный expect для file: {expect!r}"


def check_sql(check, ctx):
    """SQL-проверка через isql. ctx: server, db, login, password, counter."""
    a = check["attrs"]
    expect = a.get("expect", "rows>0")
    if not check["body"]:
        return False, "пустой SQL-запрос в блоке"
    if ctx.get("skip_reason"):
        return None, f"пропущено: {ctx['skip_reason']}"

    ok_parse = EXPECT_RE.match(expect) or expect.startswith("contains:")
    if not ok_parse:
        return False, f"неизвестный expect для sql: {expect!r}"

    isql = resolve_isql()
    if not isql:
        return False, ("isql не найден (укажите путь в spec_check.config.json -> isql_path "
                       "или добавьте каталог isql в PATH)")

    os.makedirs(SQL_TMP_DIR, exist_ok=True)
    n = ctx["counter"]
    ctx["counter"] += 1
    qf = os.path.join(SQL_TMP_DIR, f"q_{os.getpid()}_{n}.sql")
    of = os.path.join(SQL_TMP_DIR, f"o_{os.getpid()}_{n}.txt")
    try:
        with open(qf, "wb") as f:
            f.write(check["body"].encode(SQL_ENCODING, errors="replace"))
        cmd = [isql, "-S", ctx["server"], "-U", ctx["login"], "-P", ctx["password"],
               "-D", ctx["db"], "-b", "-h-1", "-w", "65535", "-i", qf, "-o", of]
        proc = subprocess.run(cmd, capture_output=True, timeout=ISQL_TIMEOUT_SEC)
        out = ""
        if os.path.isfile(of):
            with open(of, "rb") as f:
                out = f.read().decode("cp1251", errors="replace")
        if not out and proc.stderr:
            out = proc.stderr.decode("cp1251", errors="replace")
    except subprocess.TimeoutExpired:
        return False, f"timeout isql >{ISQL_TIMEOUT_SEC}c"
    except OSError as e:
        return False, f"запуск isql: {e}"
    finally:
        for p in (qf, of):
            try:
                os.remove(p)
            except OSError:
                pass

    lines = [l.strip() for l in out.splitlines() if l.strip()]
    errs = [l for l in lines if ISQL_ERR_RE.match(l)]
    if errs:
        return False, f"ошибка SQL: {errs[0][:200]}"
    return match_expect(expect, lines)


def match_expect(expect, lines):
    """Сопоставление вывода isql с expect. (ok, detail)."""
    m = EXPECT_RE.match(expect)
    if m:
        op_name, op, bound = m.group(1), m.group(2), int(m.group(3))
        if op_name == "rows":
            actual = len(lines)
            cmp_ok = {"=": actual == bound, ">": actual > bound, "<": actual < bound,
                      ">=": actual >= bound, "<=": actual <= bound}[op]
            return cmp_ok, f"строк={actual} (ожидалось {op}{bound})"
        # value: первое число первой строки
        if not lines:
            return False, "пустой вывод isql"
        first = lines[0].split()[0].replace(",", ".")
        try:
            val = float(first)
            if val == int(val):
                val = int(val)
        except ValueError:
            return False, f"первый токен не число: {lines[0][:60]!r}"
        bound_v = float(bound) if isinstance(bound, int) else bound
        cmp_ok = {"=": val == bound_v, ">": val > bound_v, "<": val < bound_v,
                  ">=": val >= bound_v, "<=": val <= bound_v}[op]
        return cmp_ok, f"значение={val} (ожидалось {op}{bound})"
    if expect.startswith("contains:"):
        needle = expect.split(":", 1)[1]
        hit = any(needle in l for l in lines)
        return hit, (f"текст {needle!r} найден" if hit else f"текст {needle!r} НЕ найден ({len(lines)} строк)")
    return False, f"неизвестный expect: {expect!r}"


# ------------------------------------------------------------------------ main

def fmt_check(c):
    a = c["attrs"]
    parts = [f"{k}={v}" for k, v in a.items()]
    return f"{c['sid']} {c['kind']}{' ' + ' '.join(parts) if parts else ''}"


# --- GOVT-08 §1: обязательные разделы спеки (для объёмных задач) -------------
MANDATORY_SECTIONS = ("ИИ-технологии задачи", "Почему не существующий сервис")
VOLUME_TASK_RE = re.compile(r"(SYBASE|SUPRT)-\d+", re.I)


def check_sections(text, spec_path, strict=False):
    """Возвращает (отсутствующие_разделы, строгий_режим).

    GOVT-08 §1: для объёмных задач (ключ SYBASE-*/SUPRT-* или явный --strict-sections)
    спека обязана содержать разделы «ИИ-технологии задачи» и «Почему не существующий сервис».
    Для остальных спек отсутствие — предупреждение, а не ошибка.
    """
    missing = [s for s in MANDATORY_SECTIONS if s not in text]
    is_volume = bool(VOLUME_TASK_RE.search(os.path.abspath(spec_path)))
    return missing, bool(strict or is_volume)


def main(argv=None):
    # конфиг читаем до разбора аргументов, чтобы --login и --config применялись верно
    cfg_arg = None
    argv_list = list(sys.argv[1:] if argv is None else argv)
    for i, a in enumerate(argv_list):
        if a == "--config" and i + 1 < len(argv_list):
            cfg_arg = argv_list[i + 1]
        elif a.startswith("--config="):
            cfg_arg = a.split("=", 1)[1]
    applied = load_config(cfg_arg)

    ap = argparse.ArgumentParser(description="Исполняемые проверки приёмки спек OpenSpec")
    ap.add_argument("spec", help="путь к spec.md")
    ap.add_argument("--config", help="файл настроек (по умолчанию spec_check.config.json в корне проекта)")
    ap.add_argument("--list", action="store_true", help="только показать проверки и покрытие")
    ap.add_argument("--only", help="запустить только эти сценарии (например S1,S3)")
    ap.add_argument("--server", help="сервер БД (по умолчанию из настроек проекта)")
    ap.add_argument("--db", help="база данных (по умолчанию из настроек проекта)")
    ap.add_argument("--login", help="логин (по умолчанию из настроек проекта)")
    ap.add_argument("--password", help="пароль (не попадает в отчёт; иначе AIS_SYBASE_PASSWORD / DPAPI)")
    ap.add_argument("--allow-skip", action="store_true", help="не считать SKIP ошибкой")
    ap.add_argument("--strict-sections", action="store_true",
                    help="обязательные разделы спеки (GOVT-08) обязательны даже для не-объёмных задач")
    ap.add_argument("--json", help="записать отчёт JSON в файл")
    args = ap.parse_args(argv)
    login = args.login or DEFAULT_LOGIN

    if applied:
        print("КОНФИГ: применено " + ", ".join(applied))

    try:
        text, scen_ids, checks = parse_spec(args.spec)
    except SystemExit as e:
        print(e)
        return EXIT_USAGE
    if not checks:
        print(f"[SPEC] блоки ```check в спеке не найдены: {args.spec}")
        print("[SPEC] синтаксис — в openspec/specs/_template.md, раздел «Исполняемые проверки»")
        return EXIT_USAGE

    only = set(x.strip() for x in args.only.split(",")) if args.only else None
    scen_set = set(scen_ids)
    covered = sorted({c["sid"] for c in checks} & scen_set, key=lambda s: int(s[1:]))
    uncovered = [s for s in scen_set if s not in {c["sid"] for c in checks}]
    orphan = sorted({c["sid"] for c in checks} - scen_set, key=lambda s: int(s[1:]))

    print(f"СПЕКА: {os.path.abspath(args.spec)}")
    print(f"ПРОВЕРОК: {len(checks)}; сценариев приёмки: {len(scen_set)}; покрытие: {len(covered)}/{len(scen_set)}")
    if not scen_set:
        print("  ВНИМАНИЕ: раздел «Сценарии приёмки» не распознан — покрытие не проверяется")
    else:
        if uncovered:
            print(f"  без автопроверки (принимаются вручную): {', '.join(uncovered)}")
        if orphan:
            print(f"  ВНИМАНИЕ: проверки на несуществующие сценарии: {', '.join(orphan)}")

    sections_missing, sections_fail = check_sections(text, args.spec, args.strict_sections)
    if sections_missing:
        msg = "обязательные разделы (GOVT-08): отсутствуют — " + ", ".join(sections_missing)
        if sections_fail:
            print(f"  РАЗДЕЛЫ: FAIL — {msg}")
        else:
            print(f"  РАЗДЕЛЫ: предупреждение — {msg} (не объёмная задача: на код не влияет)")
    else:
        print("  РАЗДЕЛЫ: обязательные разделы (GOVT-08) на месте")
    if args.list:
        for c in checks:
            print(f"  [ ] {fmt_check(c)}")
        return EXIT_OK

    server, db = db_defaults(args.server, args.db)
    pwd, pwd_src = get_password(args.password)
    has_sql = any(c["kind"] == "sql" for c in checks)
    skip_reason = ""
    if has_sql and not pwd:
        skip_reason = ("нет пароля (укажите --password, AIS_SYBASE_PASSWORD "
                       "или настройте DPAPI в secrets-файле проекта)")
    ctx = {"server": server, "db": db, "login": login,
           "counter": 0, "skip_reason": skip_reason}
    ctx["password"] = pwd or ""          # ключ отдаётся isql; значение не печатается
    if pwd:
        print(f"БД: {server}/{db} (логин {login}, пароль из {pwd_src})")

    results = []
    for c in checks:
        if only and c["sid"] not in only:
            continue
        if c["kind"] == "file":
            ok, detail = check_file(c, os.path.dirname(os.path.abspath(args.spec)))
        elif c["kind"] == "sql":
            ok, detail = check_sql(c, ctx)
        else:
            ok, detail = False, f"неизвестный вид проверки: {c['kind']!r}"
        status = "SKIP" if ok is None else ("OK" if ok else "FAIL")
        results.append({"sid": c["sid"], "kind": c["kind"], "status": status, "detail": detail})
        tag = {"OK": "[OK  ]", "FAIL": "[FAIL]", "SKIP": "[SKIP]"}[status]
        print(f"{c['sid']:>4} {tag} {c['kind']}: {detail}")

    n_ok = sum(r["status"] == "OK" for r in results)
    n_fail = sum(r["status"] == "FAIL" for r in results)
    n_skip = sum(r["status"] == "SKIP" for r in results)
    print(f"ИТОГ: OK={n_ok} FAIL={n_fail} SKIP={n_skip}"
          + (f"; покрытие сценариев: {len(covered)}/{len(scen_set)}" if scen_set else "")
          + ("; разделы: FAIL (GOVT-08)" if sections_fail else ""))

    if args.json:
        report = {"spec": os.path.abspath(args.spec), "results": results,
                  "scenarios": scen_ids, "covered": covered, "uncovered": uncovered,
                  "sections_missing": sections_missing, "sections_fail": sections_fail,
                  "ok": n_ok, "fail": n_fail, "skip": n_skip}
        os.makedirs(os.path.dirname(os.path.abspath(args.json)), exist_ok=True)
        with open(args.json, "w", encoding="utf-8") as f:
            json.dump(report, f, ensure_ascii=False, indent=2)
        print(f"Отчёт: {os.path.abspath(args.json)}")

    if n_fail or sections_fail:
        return EXIT_FAIL
    if n_skip and not args.allow_skip:
        return EXIT_FAIL
    return EXIT_OK


if __name__ == "__main__":
    sys.exit(main())
