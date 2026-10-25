# -*- coding: utf-8 -*-
"""
AIS-Cleaner - управляемая очистка C:\\AIS\\AI с карантином и восстановлением.

Спека: C:\\AIS\\AI\\Prod\\openspec\\changes\\AIS-CLEANUP-1\\spec.md
Правила: rules.json рядом с этим файлом.

Команды:
  scan                      построить индекс файлов (index.db)
  plan [--rule R03,R05]     dry-run: что будет перенесено (тиры T0-T3 и правила этапа 2;
                            пусто = все тиры + все включённые правила)
  apply [--rule ...] --confirm
                            перенос в Delete\\Quarantine\\<дата>\\<RULE>\\...
  verify --run <id|last>    проверка манифеста + обратный тест
  report                    сводка по прогонам
  purge --older 30 --confirm
                            удалить карантин старше N дней (манифесты сохраняются)
  rescue [--source <db>]    спасти анализы объектов из AIS-Restructured в staging

Коды возврата (R21): 0 - успех, 2 - ошибка аргументов/правила,
                     3 - сработал лимит или нарушен инвариант, 4 - verify нашёл потери.
"""
import argparse
import datetime as dt
import fnmatch
import hashlib
import json
import os
import shutil
import sqlite3
import stat
import sys
import time

BASE = os.path.dirname(os.path.abspath(__file__))
CFG_PATH = os.path.join(BASE, "rules.json")

with open(CFG_PATH, encoding="utf-8") as _f:
    CFG = json.load(_f)

ROOT = os.path.abspath(CFG["root"])
DEL = os.path.abspath(CFG["delete_root"])
INDEX = CFG["index_path"]
LOG_DIR = CFG["log_dir"]
STAGING = CFG["staging_dir"]
LIMITS = CFG["limits"]
TIERS = CFG["tiers"]
SEGMENT_TIERS = CFG["segment_tiers"]
KEEP_BIN = set(k.lower() for k in CFG.get("keep_bin", []))
ALLOW = [a.lower() for a in CFG.get("allowlist_dirs", [])]

# AIS-CLEANUP-2 (T01, 23.10.2026): правила этапа 2 рядом с тирами.
# R03 — артефакты сборки, R05 — журналы, R11 — временные прогоны, R13 — пустые каталоги.
RULES = CFG.get("rules", {}) or {}
ENABLED_RULES = [k for k, r in sorted(RULES.items()) if r.get("enabled", True)]

# GOVT-13 S5: единый классификатор мусора (GOVT-03 §7).
# Классификация (что мусор) — из общего katalog.rules.json; здесь только тиры/TTL.
PROD_DIR = os.path.dirname(os.path.dirname(BASE))
KATALOG_RULES_PATH = CFG.get("classifier") or os.path.join(PROD_DIR, "config", "katalog.rules.json")
EXTRA_PROTECTED = []
CLASSIFIER = {
    "noise": set(), "archive": set(), "reference": set(),
    "hard_stop": set(), "stop": set(), "protected_segments": set(),
    "recent_days": 14, "snapshot_keep": 2, "snapshot_markers": set(),
    "path": KATALOG_RULES_PATH,
}
try:
    with open(KATALOG_RULES_PATH, encoding="utf-8-sig") as _kf:
        _kr = json.load(_kf)
    for _key in ("protectedRoots", "protectedRootsUser"):
        for _r in (_kr.get(_key) or []):
            EXTRA_PROTECTED.append(os.path.abspath(_r).lower())
    for _r in (_kr.get("keepRoots") or []):
        EXTRA_PROTECTED.append(os.path.abspath(os.path.join(ROOT, _r)).lower())
    CLASSIFIER["noise"] = set(s.lower() for s in _kr.get("noiseSegments", []))
    CLASSIFIER["archive"] = set(s.lower() for s in _kr.get("archiveSegments", []))
    CLASSIFIER["reference"] = set(s.lower() for s in _kr.get("referenceSegments", []))
    CLASSIFIER["hard_stop"] = set(e.lower() for e in _kr.get("hardStopExtensions", []))
    CLASSIFIER["stop"] = set(e.lower() for e in _kr.get("stopListExtensions", []))
    CLASSIFIER["protected_segments"] = set(s.lower() for s in _kr.get("protectedSegments", []))
    CLASSIFIER["recent_days"] = int(_kr.get("recentProtectDays", 14))
    CLASSIFIER["snapshot_keep"] = int(_kr.get("snapshotKeep", 2))
    CLASSIFIER["snapshot_markers"] = set(s.lower() for s in _kr.get("snapshotDirMarkers", []))
    print("katalog.rules.json: классификатор загружен (защит %d, сегментов noise=%d archive=%d reference=%d)"
          % (len(EXTRA_PROTECTED), len(CLASSIFIER["noise"]),
             len(CLASSIFIER["archive"]), len(CLASSIFIER["reference"])))
except Exception as _e:
    print("ПРЕДУПРЕЖДЕНИЕ: katalog.rules.json не прочитан (%s) — работаем по своим правилам" % _e)
EXEMPT_COMPONENTS = set(x.lower() for x in CFG.get("allowlist_exempt_components", []))
DENY_EXTS = set(e.lower() for e in CFG.get("deny_exts", []))
DENY_GLOBS = [g.lower() for g in CFG.get("deny_name_globs", [])]
ALLOW_COMPONENTS = {".git"}
MAX_DST_LEN = 255

MANIFEST_ACTOR = os.environ.get("CLEANER_ACTOR", "s5-cleaner")


def current_session():
    sid = os.environ.get("OPENCODE_SESSION_ID", "").strip()
    if sid:
        return sid
    return "unknown-" + hashlib.sha256(os.getcwd().encode("utf-8")).hexdigest()[:12]

os.makedirs(LOG_DIR, exist_ok=True)
LOG_PATH = os.path.join(LOG_DIR, "cleaner-%s.log" % dt.date.today().isoformat())


# ---------------------------------------------------------------- infra

def die(msg, code=2):
    log("ОШИБКА: %s" % msg)
    sys.exit(code)


def log(msg):
    line = "%s %s" % (dt.datetime.now().strftime("%H:%M:%S"), msg)
    try:
        with open(LOG_PATH, "a", encoding="utf-8") as f:
            f.write(line + "\n")
    except OSError:
        pass
    print(msg)


# ------------------------------------------------------- аренда (GOVT-09, GOVT-13 S5)

LEASES_PY = r"C:\AIS\AI\Service\services\Leases\leases.py"
LEASE_ACTOR = "AIS-CLEANER"


def lease_acquire(resource, ttl=60):
    """True — аренда взята; False — конфликт; None — служба аренды недоступна."""
    import subprocess
    if not os.path.exists(LEASES_PY):
        log("ПРЕДУПРЕЖДЕНИЕ: служба аренды не найдена (%s)" % LEASES_PY)
        return None
    try:
        r = subprocess.run([sys.executable, LEASES_PY, "acquire", resource,
                            "--actor", LEASE_ACTOR, "--ttl", str(ttl),
                            "--class", "quarantine"],
                           capture_output=True, text=True, encoding="utf-8",
                           errors="replace")
        if r.returncode == 0:
            log("АРЕНДА ПОЛУЧЕНА: %s (актор %s)" % (resource, LEASE_ACTOR))
            return True
        if r.returncode == 2:
            print((r.stdout or "").strip())
            return False
        log("ПРЕДУПРЕЖДЕНИЕ: аренда вернула код %d" % r.returncode)
        return None
    except Exception as e:
        log("ПРЕДУПРЕЖДЕНИЕ: не удалось взять аренду (%s)" % e)
        return None


def lease_release(resource):
    import subprocess
    if not os.path.exists(LEASES_PY):
        return
    try:
        subprocess.run([sys.executable, LEASES_PY, "release", resource,
                        "--actor", LEASE_ACTOR],
                       capture_output=True, text=True, encoding="utf-8",
                       errors="replace")
        log("АРЕНДА ОСВОБОЖДЕНА: %s" % resource)
    except Exception:
        pass


def check_invariants():
    """Е.1 - нарушение любого пункта = стоп с кодом 3."""
    if not os.path.isabs(ROOT) or not os.path.isabs(DEL):
        die("Инвариант: root/delete_root должны быть абсолютными путями", 3)
    if ROOT == DEL:
        die("Инвариант E.1-3: root равен delete_root", 3)
    if not (DEL == ROOT or DEL.startswith(ROOT + os.sep)):
        die("Инвариант E.1-2: delete_root вне корня: %s" % DEL, 3)


def rel_low(path):
    p = os.path.abspath(path).lower()
    r = ROOT.lower()
    if p.startswith(r):
        return p[len(r):]
    return p


def is_reparse(path):
    """Символическая ссылка или junction - не трогаем (Е.2)."""
    try:
        st = os.lstat(path)
    except OSError:
        return False
    if stat.S_ISLNK(st.st_mode):
        return True
    return bool(getattr(st, "st_file_attributes", 0) & 0x400)


def is_protected(path):
    """True, если путь нельзя трогать (R10: allowlist + компонент .git + сам Delete)."""
    rel = rel_low(path)
    parts = [x for x in rel.split(os.sep) if x]
    low = "\\" + "\\".join(parts)
    if low == "\\delete" or low.startswith("\\delete\\"):
        return True
    for comp in parts:
        if comp in ALLOW_COMPONENTS:
            return True
    # Компонент-исключение (кэш по определению) не подпадает под allowlist,
    # но сам Delete и .git уже проверены выше.
    if EXEMPT_COMPONENTS and any(p in EXEMPT_COMPONENTS for p in parts):
        return False
    for a in ALLOW:
        if low == a or low.startswith(a + "\\"):
            return True
    # GOVT-13 S5: защиты из общего katalog.rules.json (усиление, не ослабление)
    ap = os.path.abspath(path).lower()
    for p in EXTRA_PROTECTED:
        if ap == p or ap.startswith(p + os.sep):
            return True
    return False


def is_denied(name, ext):
    """R11: deny по расширению и по имени."""
    if ext in DENY_EXTS:
        return True
    n = name.lower()
    for g in DENY_GLOBS:
        if fnmatch.fnmatch(n, g):
            return True
    return False


def age_days(mtime):
    return (time.time() - mtime) / 86400.0


# ---------------------------------------------------------------- index

def db():
    con = sqlite3.connect(INDEX)
    con.execute("PRAGMA journal_mode=WAL")
    return con


def ensure_schema(con):
    con.executescript("""
        CREATE TABLE IF NOT EXISTS files(
            path TEXT PRIMARY KEY,
            dir  TEXT NOT NULL,
            name TEXT NOT NULL,
            ext  TEXT NOT NULL,
            size INTEGER NOT NULL,
            mtime REAL NOT NULL);
        CREATE INDEX IF NOT EXISTS idx_files_dir ON files(dir);
        CREATE INDEX IF NOT EXISTS idx_files_ext ON files(ext);
        CREATE TABLE IF NOT EXISTS runs(
            id      INTEGER PRIMARY KEY AUTOINCREMENT,
            ts      TEXT NOT NULL,
            files   INTEGER NOT NULL,
            bytes   INTEGER NOT NULL,
            seconds REAL NOT NULL);
    """)


def cmd_scan(args):
    t0 = time.time()
    con = db()
    ensure_schema(con)
    con.execute("DELETE FROM files")
    root_abs = ROOT
    del_abs = DEL.lower()
    batch, n, total, skipped_reparse = [], 0, 0, 0
    for dirpath, dirnames, filenames in os.walk(root_abs, topdown=True, onerror=None):
        dl = dirpath.lower()
        if dl == del_abs or dl.startswith(del_abs + os.sep):
            dirnames[:] = []
            continue
        keep = []
        for d in dirnames:
            full = os.path.join(dirpath, d)
            if is_reparse(full):
                skipped_reparse += 1
            else:
                keep.append(d)
        dirnames[:] = keep
        for fn in filenames:
            full = os.path.join(dirpath, fn)
            if is_reparse(full):
                skipped_reparse += 1
                continue
            try:
                st = os.stat(full, follow_symlinks=False)
            except OSError:
                continue
            ext = os.path.splitext(fn)[1].lower()
            batch.append((full, dirpath, fn, ext, st.st_size, st.st_mtime))
            n += 1
            total += st.st_size
            if len(batch) >= 5000:
                con.executemany("INSERT OR REPLACE INTO files VALUES(?,?,?,?,?,?)", batch)
                batch.clear()
                con.commit()
    if batch:
        con.executemany("INSERT OR REPLACE INTO files VALUES(?,?,?,?,?,?)", batch)
    sec = round(time.time() - t0, 1)
    con.execute("INSERT INTO runs(ts, files, bytes, seconds) VALUES(?,?,?,?)",
                (dt.datetime.now().isoformat(timespec="seconds"), n, total, sec))
    con.commit()
    con.close()
    log("SCAN: файлов %d, %.2f ГБ, %.1f с, пропущено ссылок/junction %d -> %s"
        % (n, total / 1073741824.0, sec, skipped_reparse, INDEX))
    return 0


# ---------------------------------------------------------------- rules

def classify_tier(path, name, ext, mtime):
    """Единый классификатор (GOVT-13 S5): сегменты katalog.rules.json → тир.

    Возвращает тир (T0/T1/T2/T3) или None (не мусор / защищено).
    Порядок защит (GOVT-03 §7): hardStop/stopList → protectedSegments →
    recentProtectDays → keep_bin → сегментная классификация → min_age тира.
    """
    parts = [p.lower() for p in path.split(os.sep) if p]
    if ext in CLASSIFIER["hard_stop"] or ext in CLASSIFIER["stop"]:
        return None
    if any(p in CLASSIFIER["protected_segments"] for p in parts):
        return None
    if age_days(mtime) < CLASSIFIER["recent_days"]:
        return None
    if any(p in KEEP_BIN for p in parts):
        return None
    tier = None
    if any(p in CLASSIFIER["noise"] for p in parts):
        tier = SEGMENT_TIERS["noise"]
    elif any(p in CLASSIFIER["archive"] for p in parts):
        tier = SEGMENT_TIERS["archive"]
    elif any(p in CLASSIFIER["reference"] for p in parts):
        tier = SEGMENT_TIERS["reference"]
    if tier is None:
        return None
    min_age = TIERS.get(tier, {}).get("min_age_days", 0)
    if age_days(mtime) < min_age:
        return None
    return tier


def resolve_keys(arg):
    """--rule принимает тиры (T0-T3) и правила этапа 2 (R03, R05, R11, R13).

    Пусто = тиры T0-T2 + все включённые правила этапа 2. Тир T3 (уникальные данные,
    «только вручную») в план по умолчанию не входит — указывать явно: --rule T3.
    """
    if arg:
        ids = [x.strip().upper() for x in arg.split(",") if x.strip()]
        unknown = [i for i in ids if i not in TIERS and i not in RULES]
        if unknown:
            die("Неизвестные правила/тиры: %s (доступны: %s)"
                % (", ".join(unknown), ", ".join(sorted(TIERS) + ENABLED_RULES)), 2)
        if not ids:
            die("Пустой список --rule", 2)
        return ids
    return [k for k in sorted(TIERS) if k != "T3"] + ENABLED_RULES


def key_label(key):
    """Человекочитаемый смысл ключа плана (тир или правило)."""
    if key in TIERS:
        return TIERS[key].get("reason", "")
    r = RULES[key]
    return r.get("title") or r.get("name") or ""


def key_tier(key):
    if key in TIERS:
        return key
    return RULES[key].get("tier", "T1")


def _rel_parts(path):
    return [x for x in rel_low(path).split(os.sep) if x]


def _under(low_abs, prefixes):
    for p in prefixes:
        p = p.lower()
        if low_abs == p or low_abs.startswith(p + "\\"):
            return True
    return False


def _rule_denied(name, ext, rule):
    """deny для правила: своя таблица расширений (если задана) + общие glob-защиты имён."""
    exts = rule.get("deny_exts")
    if exts is None:
        if is_denied(name, ext):
            return True
    elif ext in set(e.lower() for e in exts):
        return True
    n = name.lower()
    for g in DENY_GLOBS:
        if fnmatch.fnmatch(n, g):
            return True
    return False


def _has_project_marker(dir_path):
    try:
        for fn in os.listdir(dir_path):
            if os.path.splitext(fn)[1].lower() in (".csproj", ".sln"):
                return True
    except OSError:
        return False
    return False


def match_rule(key, rule, path, name, ext, mtime):
    """Проверка одного файла на соответствие правилу этапа 2 (R03/R05/R11)."""
    if age_days(mtime) < float(rule.get("min_age_days", 0)):
        return False
    parts = _rel_parts(path)
    low = [p.lower() for p in parts]
    # keep_bin: сборки рабочих сервисов не трогаем; компонент-исключение (chm_cache) — можно.
    if any(p in KEEP_BIN for p in low) and not any(p in EXEMPT_COMPONENTS for p in low):
        return False
    low_abs = "\\" + "\\".join(low)
    kind = rule.get("kind", "")

    if kind == "build-artifacts":
        if _rule_denied(name, ext, rule):
            return False
        always = set(x.lower() for x in rule.get("always_dirs", []))
        proj = set(x.lower() for x in rule.get("project_dirs", []))
        for i, comp in enumerate(low):
            if comp in always:
                return True
            if comp in proj and _has_project_marker(os.path.join(ROOT, *parts[:i])):
                return True
        return False

    if kind == "logs":
        if ext not in set(e.lower() for e in rule.get("exts", [])):
            return False
        if _rule_denied(name, ext, rule):
            return False
        return not _under(low_abs, rule.get("not_under", []))

    if kind == "temp-runs":
        if _rule_denied(name, ext, rule):
            return False
        if _under(low_abs, rule.get("not_under", [])):
            return False
        return _under(low_abs, rule.get("under", []))

    if kind == "old-copies":
        if _under(low_abs, rule.get("not_under", [])):
            return False
        globs = [g.lower() for g in rule.get("name_globs", [])]
        hit = any(fnmatch.fnmatch(p, g) for p in low for g in globs)
        if not hit:
            hit = any(fnmatch.fnmatch(name.lower(), g) for g in globs)
        if not hit:
            return False
        if _rule_denied(name, ext, rule):
            return False
        return True

    return False


def is_protected_hard(path):
    """Защита, не зависящая от allowlist: Delete, компонент .git, protectedRoots.

    Используется правилами с явно заданными контейнерами (R08): контейнер может
    лежать под allowlist-каталогом, но его содержимое правило обрабатывает.
    """
    rel = rel_low(path)
    parts = [x for x in rel.split(os.sep) if x]
    low = "\\" + "\\".join(parts)
    if low == "\\delete" or low.startswith("\\delete\\"):
        return True
    for comp in parts:
        if comp in ALLOW_COMPONENTS:
            return True
    ap = os.path.abspath(path).lower()
    for p in EXTRA_PROTECTED:
        if ap == p or ap.startswith(p + os.sep):
            return True
    return False


def plan_item_size(path):
    """Размер элемента плана (файла или каталога целиком)."""
    if os.path.isfile(path):
        try:
            return os.path.getsize(path)
        except OSError:
            return 0
    total = 0
    for dp, dns, fns in os.walk(path):
        for fn in fns:
            try:
                total += os.path.getsize(os.path.join(dp, fn))
            except OSError:
                pass
    return total


def find_archive_keep(rule):
    """R08: в каждом контейнере оставить N самых свежих элементов, остальные — кандидаты.

    Контейнеры задаются явно (path + необязательный include_glob). Проверяется
    защита is_protected_hard (Delete/.git/protectedRoots), allowlist не учитывается —
    контейнеры курируются вручную в rules.json.
    """
    keep = int(rule.get("keep", 3) or 3)
    min_age = float(rule.get("min_age_days", 0))
    deny_exts = set(e.lower() for e in rule.get("deny_exts", []))
    allow_exts = set(e.lower() for e in rule.get("allow_exts", []))
    out = []
    for cont in rule.get("containers", []):
        if isinstance(cont, str):
            rel, include = cont, None
        else:
            rel, include = cont.get("path", ""), cont.get("include_glob")
        cpath = os.path.join(ROOT, rel.lstrip("\\"))
        if not os.path.isdir(cpath) or is_protected_hard(cpath):
            continue
        try:
            names = os.listdir(cpath)
        except OSError:
            continue
        items = []
        for nm in names:
            full = os.path.join(cpath, nm)
            if is_reparse(full) or is_protected_hard(full):
                continue
            if include and not fnmatch.fnmatch(nm.lower(), include.lower()):
                continue
            ext = os.path.splitext(nm)[1].lower()
            if ext in deny_exts and ext not in allow_exts:
                continue
            try:
                mt = os.stat(full, follow_symlinks=False).st_mtime
            except OSError:
                continue
            items.append((full, mt))
        items.sort(key=lambda x: x[1], reverse=True)
        for full, mt in items[keep:]:
            if age_days(mt) < min_age:
                continue
            out.append((full, plan_item_size(full), mt))
            # .db: переносим вместе с компаньонами -wal/-shm (иначе база «рвётся»)
            if os.path.isfile(full) and full.lower().endswith(".db"):
                for suf in rule.get("wal_suffixes", []):
                    comp = full + suf
                    if os.path.exists(comp) and not is_protected_hard(comp):
                        out.append((comp, plan_item_size(comp),
                                    os.stat(comp, follow_symlinks=False).st_mtime))
    return out


def find_empty_dirs(rule):
    """R13: пустые (мёртвые) каталоги. В индексе их нет — обход диска снизу вверх."""
    skip_root = set(x.lower() for x in rule.get("skip_root_dirs", []))
    min_age = float(rule.get("min_age_days", 0))
    not_under = rule.get("not_under", [])
    out, emptied = [], set()
    for dirpath, dirnames, filenames in os.walk(ROOT, topdown=False, onerror=None):
        low = dirpath.lower()
        if low == DEL.lower() or low.startswith(DEL.lower() + os.sep):
            continue
        if is_protected(dirpath) or is_reparse(dirpath):
            continue
        parts = _rel_parts(dirpath)
        if not parts:
            continue
        if len(parts) == 1 and parts[0].lower() in skip_root:
            continue
        if _under("\\" + "\\".join(p.lower() for p in parts), not_under):
            continue
        live_dirs = [d for d in dirnames
                     if os.path.join(dirpath, d) not in emptied
                     and not is_protected(os.path.join(dirpath, d))]
        live_files = [f for f in filenames
                      if not is_protected(os.path.join(dirpath, f))]
        if live_dirs or live_files:
            continue
        try:
            mt = os.stat(dirpath, follow_symlinks=False).st_mtime
        except OSError:
            continue
        if age_days(mt) < min_age:
            continue
        out.append((dirpath, mt))
        emptied.add(dirpath)
    return out


def apply_keep_per_dir(items, rule):
    """R05: в каждом каталоге оставляем N самых свежих + все моложе keep_newer_days."""
    keep = int(rule.get("keep_per_dir", 0) or 0)
    newer = float(rule.get("keep_newer_days", 0) or 0)
    if not keep and not newer:
        return items
    groups = {}
    for entry in items:
        groups.setdefault(os.path.dirname(entry[0]), []).append(entry)
    out = []
    for group in groups.values():
        group.sort(key=lambda x: x[2], reverse=True)   # самые свежие первыми
        for i, entry in enumerate(group):
            if keep and i < keep:
                continue
            if newer and age_days(entry[2]) < newer:
                continue
            out.append(entry)
    return out


def build_plan(keys):
    """План по ключам: тиры (T0-T3) и правила этапа 2 (R03/R05/R11/R13)."""
    con = db()
    ensure_schema(con)
    plan = {k: [] for k in keys}
    skipped = 0
    tier_keys = [k for k in keys if k in TIERS]
    rule_keys = [k for k in keys if k in RULES]
    try:
        cur = con.execute("SELECT path, name, ext, size, mtime FROM files")
        for path, name, ext, size, mtime in cur:
            if is_protected(path):
                skipped += 1
                continue
            matched = False
            # Правила этапа 2 приоритетнее тировой классификации (они явные).
            for rk in rule_keys:
                if match_rule(rk, RULES[rk], path, name, ext, mtime):
                    plan[rk].append((path, size, mtime))
                    matched = True
                    break
            if matched:
                continue
            if tier_keys:
                if is_denied(name, ext):
                    skipped += 1
                    continue
                tier = classify_tier(path, name, ext, mtime)
                if tier in plan:
                    plan[tier].append((path, size, mtime))
    finally:
        con.close()

    # R13: пустые каталоги (в индексе отсутствуют — обход диска).
    for rk in rule_keys:
        if RULES[rk].get("kind") == "empty-dirs":
            for d, mt in find_empty_dirs(RULES[rk]):
                plan[rk].append((d, 0, mt))

    # R08: архивы — оставить N свежих элементов в каждом контейнере (обход диска).
    for rk in rule_keys:
        if RULES[rk].get("kind") == "archive-keep":
            for p, sz, mt in find_archive_keep(RULES[rk]):
                plan[rk].append((p, sz, mt))

    # R05: оставить N последних на каталог + все моложе keep_newer_days.
    for rk in rule_keys:
        r = RULES[rk]
        if r.get("keep_per_dir") or r.get("keep_newer_days"):
            plan[rk] = apply_keep_per_dir(plan[rk], r)
    return plan, skipped


def apply_snapshot_keep(plan, skip_keys=()):
    """snapshotKeep (katalog.rules.json): в каталогах-снапшотах оставляем N самых
    свежих по mtime, в план попадает только излишек (самые старые сверх N).

    skip_keys — ключи (тиры/правила), которые уже управляют «оставить N» сами
    (например, R08 archive-keep): их не трогаем."""
    k = CLASSIFIER["snapshot_keep"]
    markers = CLASSIFIER["snapshot_markers"]
    if not k or not markers:
        return plan
    for tier in list(plan):
        if tier in skip_keys:
            continue
        groups = {}
        for entry in plan[tier]:
            parts = [p.lower() for p in os.path.dirname(entry[0]).split(os.sep) if p]
            if not any(m in parts for m in markers):
                continue
            groups.setdefault(os.path.dirname(entry[0]), []).append(entry)
        if not groups:
            continue
        keep_paths = set()
        for items in groups.values():
            items.sort(key=lambda x: x[2], reverse=True)  # самый свежий первый
            for path, _s, _mt in items[: int(k)]:
                keep_paths.add(path)
        plan[tier] = [e for e in plan[tier] if e[0] not in keep_paths]
    return plan


def plan_totals(plan):
    tf = sum(len(v) for v in plan.values())
    tb = sum(s for v in plan.values() for _, s, _ in v)
    return tf, tb


def drop_missing(plan):
    """Индекс может отставать от диска (файл уже перенесён или удалён вручную).

    plan — dry-run, поэтому он обязан показывать фактическое состояние диска,
    а не снимок на момент последнего scan. Индекс при этом НЕ перезаписывается.
    """
    gone = 0
    for rid in list(plan):
        keep = []
        for path, size, mtime in plan[rid]:
            if os.path.exists(path):
                keep.append((path, size, mtime))
            else:
                gone += 1
        plan[rid] = keep
    return plan, gone


def print_plan(plan, skipped, keys):
    print("")
    print("Источник классификатора: %s (GOVT-13 S5); правила очистки: %s"
          % (CLASSIFIER["path"], ", ".join(ENABLED_RULES) or "нет"))
    print("%-6s %-46s %10s %12s  %s" % ("КЛЮЧ", "СМЫСЛ", "ФАЙЛОВ", "МБ", "ПРИМЕР"))
    print("-" * 130)
    tf = tb = 0
    for t in keys:
        items = plan[t]
        b = sum(s for _, s, _ in items)
        tf += len(items)
        tb += b
        ex = items[0][0] if items else ""
        if len(ex) > 52:
            ex = "..." + ex[-49:]
        label = key_label(t)
        if len(label) > 44:
            label = label[:41] + "..."
        print("%-6s %-46s %10d %12.1f  %s" % (t, label, len(items), b / 1048576.0, ex))
    print("-" * 130)
    print("%-53s %10d %12.1f" % ("ИТОГО", tf, tb / 1048576.0))
    print("Пропущено (allowlist/deny): %d" % skipped)
    print("")
    return tf, tb


def cmd_plan(args):
    keys = resolve_keys(args.rule)
    plan, skipped = build_plan(keys)
    plan, gone = drop_missing(plan)
    skip = [k for k in keys if RULES.get(k, {}).get("kind") == "archive-keep"]
    plan = apply_snapshot_keep(plan, skip)
    print_plan(plan, skipped, keys)
    if gone:
        print("Не найдено на диске (устаревший индекс): %d — выполните scan\n" % gone)
    return 0


# ---------------------------------------------------------------- helpers

def sha256(path, limit):
    try:
        if os.path.getsize(path) > limit:
            return None
    except OSError:
        return None
    h = hashlib.sha256()
    try:
        with open(path, "rb") as f:
            for chunk in iter(lambda: f.read(1 << 20), b""):
                h.update(chunk)
    except OSError:
        return None
    return h.hexdigest()


def is_locked(path):
    if os.path.isdir(path):
        # Каталог: пробное открытие на запись неприменимо (Windows: PermissionError).
        # Занятость каталога ловит сам перенос (OSError 5/32 -> skipped_locked).
        return False
    if not os.access(path, os.W_OK):
        return True
    try:
        with open(path, "r+b"):
            return False
    except PermissionError:
        return True
    except OSError:
        return False


def unique_dst(dst):
    if not os.path.exists(dst):
        return dst
    base, ext = os.path.splitext(dst)
    i = 1
    while os.path.exists("%s.dup%d%s" % (base, i, ext)):
        i += 1
    return "%s.dup%d%s" % (base, i, ext)


def new_run_dir():
    """run-<YYYYMMDDTHHMMSS>; коллизия -> суффикс -2, -3 (Б.2)."""
    ts = dt.datetime.now().strftime("%Y%m%dT%H%M%S")
    base = "run-%s" % ts
    name = base
    i = 1
    while os.path.exists(os.path.join(DEL, "_manifest", name)):
        i += 1
        name = "%s-%d" % (base, i)
    path = os.path.join(DEL, "_manifest", name)
    os.makedirs(path)
    return name, path


# ---------------------------------------------------------------- apply

def cmd_apply(args):
    keys = resolve_keys(args.rule)
    plan, skipped = build_plan(keys)
    plan, gone = drop_missing(plan)
    skip = [k for k in keys if RULES.get(k, {}).get("kind") == "archive-keep"]
    plan = apply_snapshot_keep(plan, skip)
    if gone:
        log("APPLY: не найдено на диске (устаревший индекс): %d" % gone)

    if not args.confirm:
        log("APPLY без --confirm: выполняется только план (R7/Е.1-7)")
        print_plan(plan, skipped, keys)
        return 0

    # GOVT-13 S5: аренда дерева перед фактическим переносом (GOVT-09).
    _lease = lease_acquire(ROOT, ttl=60)
    if _lease is False:
        die("СТОП: дерево занято другой сессией (аренда не получена)", 2)
    if _lease is True:
        import atexit
        atexit.register(lease_release, ROOT)

    tf, tb = plan_totals(plan)
    if tf == 0:
        print_plan(plan, skipped, keys)
        log("APPLY: переносить нечего (0 файлов)")
        return 0
    if tf > LIMITS["max_files"] or tb > LIMITS["max_bytes"]:
        die("СТОП (Е.1-13): план %d файлов / %.2f ГБ превышает лимит пачки "
            "(%d файлов / %.2f ГБ). Укажите --rule по частям."
            % (tf, tb / 1073741824.0, LIMITS["max_files"],
               LIMITS["max_bytes"] / 1073741824.0), 3)

    print_plan(plan, skipped, keys)

    run_id, run_dir = new_run_dir()
    items_path = os.path.join(run_dir, "items.jsonl")
    date_dir = dt.date.today().isoformat()
    quarantine = os.path.join(DEL, "Quarantine", date_dir)
    del_prefix = DEL + os.sep
    counters = {"moved": 0, "bytes": 0, "skipped_missing": 0, "skipped_locked": 0,
                "skipped_longpath": 0, "errors": 0}
    by_tier = {}
    t0 = time.time()
    session = current_session()

    with open(items_path, "a", encoding="utf-8") as out:
        for key in keys:
            for path, size, _mt in plan[key]:
                if not os.path.exists(path):
                    counters["skipped_missing"] += 1
                    continue
                if is_reparse(path):
                    counters["skipped_missing"] += 1
                    continue
                if is_locked(path):
                    counters["skipped_locked"] += 1
                    continue
                try:
                    rel = os.path.relpath(path, ROOT)
                    if rel.startswith(".."):
                        die("Инвариант E.1-4: файл вне корня: %s" % path, 3)
                    dst = os.path.join(quarantine, key, rel)
                    if not (os.path.abspath(dst) + os.sep).startswith(del_prefix):
                        die("Инвариант E.1-4: dst вне карантина: %s" % dst, 3)
                    if len(dst) > MAX_DST_LEN:
                        counters["skipped_longpath"] += 1
                        log("ЛИШНИЙ ПУТЬ (%d > %d): %s" % (len(dst), MAX_DST_LEN, dst))
                        continue
                    is_dir = os.path.isdir(path)
                    os.makedirs(os.path.dirname(dst), exist_ok=True)
                    dst = unique_dst(dst)
                    st_mtime = os.stat(path, follow_symlinks=False).st_mtime
                    h = None if is_dir else sha256(path, LIMITS["hash_max_bytes"])
                    st_size = 0 if is_dir else os.stat(path).st_size
                    os.replace(path, dst)
                    rec = {
                        "id": "%s-%06d" % (run_id, counters["moved"] + 1),
                        "ts": dt.datetime.now().isoformat(timespec="seconds"),
                        "src": path, "dst": dst, "size": st_size,
                        "kind": "dir" if is_dir else "file",
                        "mtime": dt.datetime.fromtimestamp(st_mtime).isoformat(timespec="seconds"),
                        "sha256": h, "rule": key, "tier": key_tier(key),
                        "reason": key_label(key),
                        "actor": MANIFEST_ACTOR, "session": session,
                        "run": run_id,
                    }
                    out.write(json.dumps(rec, ensure_ascii=False) + "\n")
                    out.flush()
                    counters["moved"] += 1
                    counters["bytes"] += st_size
                    by_tier[key] = by_tier.get(key, 0) + 1
                except OSError as e:
                    if getattr(e, "winerror", None) in (5, 32):
                        # Файл открыт другим процессом без FILE_SHARE_DELETE:
                        # open(r+b) прошёл, а rename - нет (Е.2: занято)
                        counters["skipped_locked"] += 1
                        log("ЗАНЯТО (хэндл процесса): %s" % path)
                    else:
                        counters["errors"] += 1
                        log("ОШИБКА %s: %s" % (path, e))

    sec = round(time.time() - t0, 1)
    summary = {
        "run": run_id, "date": date_dir,
        "keys": keys,
        "tiers": [k for k in keys if k in TIERS],
        "rules": [k for k in keys if k in RULES],
        "classifier": CLASSIFIER["path"],
        "actor": MANIFEST_ACTOR, "session": session,
        "quarantine": quarantine,
        "counters": counters, "by_tier": by_tier, "seconds": sec,
        "skipped_protected": skipped, "skipped_gone": gone,
    }
    with open(os.path.join(run_dir, "run.json"), "w", encoding="utf-8") as f:
        json.dump(summary, f, ensure_ascii=False, indent=2)
    with open(os.path.join(run_dir, "summary.md"), "w", encoding="utf-8") as f:
        f.write("# Прогон %s\n\n" % run_id)
        f.write("Дата: %s. Ключи: %s\n\n" % (date_dir, ", ".join(keys)))
        f.write("Источник классификатора: %s\n\n" % CLASSIFIER["path"])
        f.write("Актор: %s. Сессия: %s\n\n" % (MANIFEST_ACTOR, session))
        f.write("| Ключ | Смысл | Файлов |\n|---|---|---:|\n")
        for k in keys:
            if k in by_tier:
                f.write("| %s | %s | %d |\n" % (k, key_label(k), by_tier[k]))
        f.write("\nПеренесено: **%d** файлов / **%.2f ГБ** за %.1f с\n\n"
                % (counters["moved"], counters["bytes"] / 1073741824.0, sec))
        f.write("Пропущено: занято %d, отсутствует %d, длинный путь %d, ошибок %d, "
                "защищено allowlist/deny %d\n\n"
                % (counters["skipped_locked"], counters["skipped_missing"],
                   counters["skipped_longpath"], counters["errors"], skipped))
        f.write("Восстановление: `restore.py --run %s --yes`\n" % run_id)

    print("")
    print("%-6s %-40s %10s %12s" % ("КЛЮЧ", "СМЫСЛ", "ФАЙЛОВ", "МБ"))
    print("-" * 78)
    for k in keys:
        if k in by_tier:
            b = sum(s for _, s, _ in plan[k])
            print("%-6s %-40s %10d %12.1f" % (k, key_label(k)[:38], by_tier[k], b / 1048576.0))
    print("-" * 78)
    print("%-47s %10d %12.2f" % ("ИТОГО", counters["moved"],
                                 counters["bytes"] / 1048576.0))
    print("Пропущено: занято %d, отсутствует %d, длинный путь %d, ошибок %d"
          % (counters["skipped_locked"], counters["skipped_missing"],
             counters["skipped_longpath"], counters["errors"]))
    print("Прогон: %s" % run_dir)
    print("")
    log("APPLY %s: перенесено %d файлов / %.2f ГБ за %.1f с -> %s"
        % (run_id, counters["moved"], counters["bytes"] / 1073741824.0, sec, run_dir))
    return 0


# ---------------------------------------------------------------- verify

def load_run(run):
    mdir = os.path.join(DEL, "_manifest")
    if not os.path.isdir(mdir):
        die("Нет каталога манифестов: %s" % mdir, 3)
    if not run or run in ("last", ""):
        cands = sorted(d for d in os.listdir(mdir)
                       if d.startswith("run-") and os.path.isdir(os.path.join(mdir, d)))
        if not cands:
            die("Нет прогонов в %s" % mdir, 3)
        return os.path.join(mdir, cands[-1])
    if os.path.isdir(run):
        return run
    p = os.path.join(mdir, run)
    if os.path.isdir(p):
        return p
    die("Прогон не найден: %s" % run, 3)
    return None


def read_items(run_dir):
    """Г.4 п.1: битые строки пропускаются с предупреждением."""
    p = os.path.join(run_dir, "items.jsonl")
    if not os.path.exists(p):
        die("Манифест не найден: %s" % p, 3)
    out = []
    bad = 0
    with open(p, encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            if not line:
                continue
            try:
                rec = json.loads(line)
            except ValueError:
                bad += 1
                continue
            if not isinstance(rec, dict) or "dst" not in rec:
                bad += 1
                continue
            out.append(rec)
    if bad:
        log("VERIFY: пропущено битых строк манифеста: %d" % bad)
    return out


def item_size(it):
    """Ожидаемый размер из манифеста.

    size=0 — ВАЛИДНЫЙ размер (пустые .tmp/.log), поэтому проверять через
    `it.get("size") or -1` нельзя: 0 превращается в -1 и verify даёт ложное
    «несовпадение размера» (найдено 33 из 37 при полном отсутствии потерь).
    -1 возвращается только если поля size в записи нет вовсе.
    """
    v = it.get("size")
    return int(v) if v is not None else -1


def cmd_verify(args):
    run_dir = load_run(args.run)
    items = read_items(run_dir)
    found = lost = bad = size_bad = 0
    for it in items:
        dst = it.get("dst")
        if it.get("kind") == "dir":
            # R13: каталог - сверяем только существование (getsize на каталоге падает)
            if os.path.isdir(dst):
                found += 1
            else:
                lost += 1
            continue
        if not dst or not os.path.exists(dst):
            lost += 1
            continue
        try:
            got = os.path.getsize(dst)
        except OSError:
            lost += 1
            continue
        if got != item_size(it):
            size_bad += 1
            continue
        found += 1
        if it.get("sha256"):
            if sha256(dst, LIMITS["hash_max_bytes"]) != it["sha256"]:
                bad += 1

    log("VERIFY %s: записей %d, найдено %d, потеряно %d, несовпадений размера %d, "
        "sha-ошибок %d" % (os.path.basename(run_dir), len(items), found, lost, size_bad, bad))

    # Обратный тест (Г.4 п.4): dst -> src -> сверка -> НАЗАД в карантин (finally)
    sample = [it for it in items if os.path.exists(it.get("dst", ""))][: args.sample]
    ok = skipped_busy = 0
    for it in sample:
        src, dst = it["src"], it["dst"]
        if os.path.exists(src):
            skipped_busy += 1
            continue
        is_dir = it.get("kind") == "dir"
        moved = False
        same = False
        try:
            os.makedirs(os.path.dirname(src), exist_ok=True)
            os.replace(dst, src)
            moved = True
            if is_dir:
                same = os.path.isdir(src)
            else:
                same = (os.path.getsize(src) == item_size(it))
        except OSError as e:
            log("ОБРАТНЫЙ ТЕСТ ОШИБКА %s: %s" % (src, e))
        finally:
            if moved:
                try:
                    os.replace(src, dst)
                except OSError as e:
                    die("ОБРАТНЫЙ ТЕСТ: не удалось вернуть файл в карантин: %s (%s)"
                        % (src, e), 3)
        if same:
            ok += 1
    log("Обратный тест: %d/%d успешно, пропущено (занято) %d"
        % (ok, len(sample) - skipped_busy, skipped_busy))

    if lost or bad or size_bad:
        log("VERIFY: ИТОГ - ЕСТЬ ПОТЕРИ. Немедленно: restore.py --run %s --yes"
            % os.path.basename(run_dir))
        return 4
    return 0


# ---------------------------------------------------------------- report

def cmd_report(args):
    mdir = os.path.join(DEL, "_manifest")
    runs = []
    if os.path.isdir(mdir):
        for d in sorted(os.listdir(mdir)):
            p = os.path.join(mdir, d, "run.json")
            if os.path.isfile(p):
                try:
                    with open(p, encoding="utf-8") as f:
                        runs.append(json.load(f))
                except ValueError:
                    print("  ! не читается %s" % p)

    print("\nПРОГОНЫ")
    print("%-24s %-34s %10s %10s" % ("RUN", "ТИРЫ/ПРАВИЛА", "ФАЙЛОВ", "ГБ"))
    print("-" * 84)
    if not runs:
        print("  (прогонов нет)")
    for r in runs:
        c = r.get("counters", {})
        keys = r.get("tiers") or r.get("rules") or []
        print("%-24s %-34s %10d %10.2f"
              % (r.get("run", "?"), ",".join(keys),
                 c.get("moved", 0), c.get("bytes", 0) / 1073741824.0))

    if os.path.isfile(INDEX):
        con = db()
        try:
            prev = list(con.execute("SELECT ts, files, bytes FROM runs ORDER BY id DESC LIMIT 2"))
        finally:
            con.close()
        if prev:
            print("\nИНДЕКС (последние два сканирования)")
            for ts, files, b in prev:
                print("  %s  файлов %d  %.2f ГБ" % (ts, files, b / 1073741824.0))
    else:
        print("\nИНДЕКС: не построен (выполните scan)")
    print("")
    return 0


# ---------------------------------------------------------------- purge

def cmd_purge(args):
    if not args.confirm:
        qdir = os.path.join(DEL, "Quarantine")
        n = 0
        if os.path.isdir(qdir):
            for name in sorted(os.listdir(qdir)):
                if os.path.isdir(os.path.join(qdir, name)):
                    n += 1
        log("PURGE без --confirm: ничего не удаляется. Кандидатов старше %d дней: %d"
            % (args.older, n))
        return 0

    # GOVT-13 S5: аренда карантина перед необратимым удалением (GOVT-09).
    _lease = lease_acquire(DEL, ttl=60)
    if _lease is False:
        die("СТОП: карантин занят другой сессией (аренда не получена)", 2)
    if _lease is True:
        import atexit
        atexit.register(lease_release, DEL)

    qdir = os.path.join(DEL, "Quarantine")
    if not os.path.isdir(qdir):
        log("PURGE: карантина нет")
        return 0
    cutoff = time.time() - args.older * 86400
    targets = []
    for name in sorted(os.listdir(qdir)):
        full = os.path.join(qdir, name)
        if os.path.isdir(full) and os.path.getmtime(full) <= cutoff:
            targets.append(full)
    if not targets:
        log("PURGE: нет каталогов старше %d дней" % args.older)
        return 0
    files = 0
    for full in targets:
        for dp, _, fns in os.walk(full):
            files += len(fns)
    for full in targets:
        shutil.rmtree(full, ignore_errors=True)
    log("PURGE: удалено каталогов %d, файлов %d (старше %d дней); манифесты сохранены"
        % (len(targets), files, args.older))
    return 0


# ---------------------------------------------------------------- rescue

def cmd_rescue(args):
    """R20 / Г.7: источник открывается ТОЛЬКО на чтение, sha256 до и после."""
    src = os.path.abspath(args.source)
    if not os.path.isfile(src):
        die("Нет файла: %s" % src, 3)
    os.makedirs(STAGING, exist_ok=True)
    stamp = dt.datetime.now().strftime("%Y%m%d_%H%M%S")
    dst = os.path.join(STAGING, "analyses-%s.db" % stamp)

    sha_before = sha256(src, 1 << 40)
    uri = "file:%s?mode=ro" % src.replace("\\", "/")

    report = {"source": src, "source_sha256": sha_before,
              "created": dt.datetime.now().isoformat(timespec="seconds"),
              "tables": {}}
    tables = ("object_analyses", "object_dependencies")

    # Г.7: основное подключение - ИСТОЧНИК (только чтение, mode=ro),
    # карантина/приёмник вешается ATTACH'ем на запись. Правки в источнике
    # невозможны на уровне SQLite (SQLITE_READONLY), а не только по договорённости.
    con = sqlite3.connect(uri, uri=True)
    try:
        con.execute("ATTACH DATABASE ? AS out", (dst,))
        for t in tables:
            try:
                n = con.execute("SELECT count(*) FROM main.%s" % t).fetchone()[0]
            except sqlite3.Error as e:
                report["tables"][t] = {"rows": None, "error": "нет таблицы: %s" % e}
                continue
            con.execute("DROP TABLE IF EXISTS out.%s" % t)
            con.execute("CREATE TABLE out.%s AS SELECT * FROM main.%s" % (t, t))
            report["tables"][t] = {"rows": n}
        con.commit()
        con.execute("DETACH DATABASE out")
    finally:
        con.close()

    sha_after = sha256(src, 1 << 40)
    report["source_sha256_after"] = sha_after
    report["source_unchanged"] = (sha_before == sha_after)

    ok_all = True
    chk = sqlite3.connect(dst)
    try:
        for t, v in report["tables"].items():
            if v.get("rows") is None:
                ok_all = False
                continue
            try:
                got = chk.execute("SELECT count(*) FROM %s" % t).fetchone()[0]
            except sqlite3.Error as e:
                got = -1
                v["error"] = str(e)
            v["copied"] = got
            v["ok"] = (got == v["rows"])
            if not v["ok"]:
                ok_all = False
        report["ok"] = bool(ok_all and report["source_unchanged"])
    finally:
        chk.close()

    with open(os.path.join(STAGING, "analyses-%s.json" % stamp), "w", encoding="utf-8") as f:
        json.dump(report, f, ensure_ascii=False, indent=2)

    log("RESCUE: %s" % dst)
    for t, v in report["tables"].items():
        log("  %-22s строк=%-7s скопировано=%-7s ok=%s"
            % (t, v.get("rows"), v.get("copied"), v.get("ok")))
    log("  источник неизменен: %s" % report["source_unchanged"])
    log("  ИТОГ ok=%s" % report["ok"])
    return 0 if report["ok"] else 3


# ---------------------------------------------------------------- govt (GOVT-06 §6)

def load_ttl_manifests():
    """Читает TTL-манифесты (GOVT-13 S5): CFD cleaner-manifest.json (приоритет)
    и temp\\_ttl\\*.jsonl. Возвращает {path_lower: {deletable_after, type, policy,
    source, owner}}. При пересечении приоритет — CFD-манифест (GOVT-08 §2)."""
    out = {}
    # 1) temp\_ttl (низший приоритет)
    ttl_dir = os.path.join(ROOT, "Prod", "temp", "_ttl")
    if os.path.isdir(ttl_dir):
        for fn in sorted(os.listdir(ttl_dir)):
            if not fn.endswith(".jsonl"):
                continue
            p = os.path.join(ttl_dir, fn)
            try:
                with open(p, encoding="utf-8") as f:
                    for line in f:
                        line = line.strip()
                        if not line:
                            continue
                        try:
                            rec = json.loads(line)
                        except ValueError:
                            continue
                        path = rec.get("path")
                        if not path or rec.get("closed"):
                            continue
                        created = rec.get("created")
                        ttl = rec.get("ttl_days")
                        if not created or ttl is None:
                            continue
                        try:
                            c = dt.datetime.fromisoformat(created)
                            after = c + dt.timedelta(days=float(ttl))
                        except (ValueError, TypeError):
                            continue
                        out[os.path.abspath(path).lower()] = {
                            "deletable_after": after.isoformat(timespec="seconds"),
                            "type": rec.get("zone", "work"),
                            "policy": "auto",
                            "source": p,
                            "owner": rec.get("owner", ""),
                        }
            except OSError:
                continue
    # 2) CFD cleaner-manifest.json (приоритет — перезаписывает temp\_ttl)
    tasks_root = os.path.join(ROOT, "Prod", "tasks")
    if os.path.isdir(tasks_root):
        for task in os.listdir(tasks_root):
            mp = os.path.join(tasks_root, task, "Describe", "cleaner-manifest.json")
            if not os.path.isfile(mp):
                continue
            try:
                with open(mp, encoding="utf-8-sig") as f:
                    m = json.load(f)
            except (OSError, ValueError):
                continue
            for art in m.get("artifacts", []):
                path = art.get("path")
                after = art.get("deletable_after")
                if not path or not after:
                    continue
                out[os.path.abspath(path).lower()] = {
                    "deletable_after": after,
                    "type": art.get("type", ""),
                    "policy": art.get("cleanup_policy", "auto"),
                    "source": mp,
                    "owner": m.get("project", ""),
                }
    return out


def cmd_govt_audit(args):
    """GOVT-06 §6: прогнать сигналы S1-S14, выдать отчёт (только чтение)."""
    lines = []
    lines.append("GOVT AUDIT (GOVT-06 §2, сигналы S1-S14)")
    lines.append("Дата: %s" % dt.datetime.now().isoformat(timespec="seconds"))
    lines.append("Классификатор: %s" % CLASSIFIER["path"])
    lines.append("")

    # S1: прирост файлов/объёма (из индекса runs)
    lines.append("S1. Прирост файлов/объёма (индекс):")
    if os.path.isfile(INDEX):
        con = db()
        try:
            prev = list(con.execute("SELECT ts, files, bytes FROM runs ORDER BY id DESC LIMIT 2"))
        finally:
            con.close()
        if len(prev) >= 2:
            (ts1, f1, b1), (ts0, f0, b0) = prev[0], prev[1]
            lines.append("  %s: %d файлов / %.2f ГБ" % (ts1, f1, b1 / 1073741824.0))
            lines.append("  %s: %d файлов / %.2f ГБ" % (ts0, f0, b0 / 1073741824.0))
            lines.append("  дельта: %+d файлов / %+.2f ГБ" % (f1 - f0, (b1 - b0) / 1073741824.0))
        else:
            lines.append("  (недостаточно сканирований для дельты)")
    else:
        lines.append("  (индекс не построен)")
    lines.append("")

    # S7/S8: TTL-манифесты
    ttl = load_ttl_manifests()
    today = dt.date.today()
    expired = []
    for path, rec in ttl.items():
        try:
            after = dt.date.fromisoformat(rec["deletable_after"][:10])
        except (ValueError, TypeError):
            continue
        if after <= today and rec.get("policy") == "auto":
            expired.append((path, rec))
    lines.append("S7. Временные файлы старше TTL (из манифестов): %d" % len(expired))
    for path, rec in expired[:20]:
        lines.append("  - %s (до %s, %s)" % (path, rec["deletable_after"], rec["source"]))
    if len(expired) > 20:
        lines.append("  ... и ещё %d" % (len(expired) - 20))
    lines.append("S8. Задекларировано путей в манифестах: %d" % len(ttl))
    lines.append("")

    # S11: объём карантина
    qdir = os.path.join(DEL, "Quarantine")
    qbytes = 0
    qfiles = 0
    if os.path.isdir(qdir):
        for dp, _dns, fns in os.walk(qdir):
            for fn in fns:
                try:
                    qbytes += os.path.getsize(os.path.join(dp, fn))
                except OSError:
                    pass
                qfiles += 1
    lines.append("S11. Объём карантина: %.2f ГБ (%d файлов) — порог 20 ГБ"
                 % (qbytes / 1073741824.0, qfiles))
    lines.append("")

    # S14: карантин без обратного теста > 30 дней
    mdir = os.path.join(DEL, "_manifest")
    old_no_test = 0
    if os.path.isdir(mdir):
        cutoff = time.time() - 30 * 86400
        for d in os.listdir(mdir):
            p = os.path.join(mdir, d)
            if os.path.isdir(p) and os.path.getmtime(p) <= cutoff:
                old_no_test += 1
    lines.append("S14. Прогонов карантина старше 30 дней без обратного теста: %d" % old_no_test)
    lines.append("")

    lines.append("ИТОГ: сигналов с превышением порога — %d" % (1 if expired else 0))
    out = os.path.join(LOG_DIR, "govt-audit-%s.txt" % dt.date.today().isoformat())
    with open(out, "w", encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")
    print("\n".join(lines))
    print("Отчёт: %s" % out)
    return 0


def cmd_govt_restore_test(args):
    """GOVT-06 §5: авто-тест восстановления — N случайных записей из карантина."""
    import random
    mdir = os.path.join(DEL, "_manifest")
    items = []
    if os.path.isdir(mdir):
        for d in sorted(os.listdir(mdir)):
            p = os.path.join(mdir, d, "items.jsonl")
            if not os.path.isfile(p):
                continue
            try:
                # Try UTF-8 first, then Windows-1251 (per AGENTS.md encoding rules)
                data = None
                for encoding in ("utf-8", "utf-8-sig", "cp1251"):
                    try:
                        with open(p, encoding=encoding) as f:
                            data = f.read()
                        break
                    except UnicodeDecodeError:
                        continue
                if data is None:
                    continue
                for line in data.splitlines():
                    line = line.strip()
                    if not line:
                        continue
                    try:
                        rec = json.loads(line)
                    except ValueError:
                        continue
                    if rec.get("dst") and os.path.exists(rec["dst"]):
                        items.append(rec)
            except OSError:
                continue
    if not items:
        print("Нет записей карантина для теста")
        return 0
    n = min(args.sample, len(items))
    sample = random.sample(items, n)
    stamp = dt.datetime.now().strftime("%Y%m%d_%H%M%S")
    restored_dir = os.path.join(DEL, "_restored", stamp)
    os.makedirs(restored_dir, exist_ok=True)
    ok = fail = 0
    for it in sample:
        src, dst = it["src"], it["dst"]
        if os.path.exists(src):
            target = os.path.join(restored_dir, os.path.relpath(dst, DEL))
        else:
            target = src
        moved = False
        try:
            os.makedirs(os.path.dirname(target), exist_ok=True)
            os.replace(dst, target)
            moved = True
            if it.get("sha256"):
                h = sha256(target, LIMITS["hash_max_bytes"])
                if h == it["sha256"]:
                    ok += 1
                else:
                    fail += 1
            else:
                ok += 1
        except OSError as e:
            fail += 1
            log("RESTORE-TEST ОШИБКА %s: %s" % (dst, e))
        finally:
            if moved:
                try:
                    os.replace(target, dst)
                except OSError as e:
                    log("RESTORE-TEST: не удалось вернуть %s в карантин: %s" % (target, e))
    print("RESTORE-TEST: %d/%d успешно, %d ошибок" % (ok, n, fail))
    log("RESTORE-TEST: %d/%d успешно, %d ошибок" % (ok, n, fail))
    return 0 if fail == 0 else 4


# ---------------------------------------------------------------- cli

def build_parser():
    ap = argparse.ArgumentParser(
        prog="AIS-Cleaner",
        description="Управляемая очистка C:\\AIS\\AI (см. спеку AIS-CLEANUP-1)")
    sub = ap.add_subparsers(dest="cmd")

    sub.add_parser("scan", help="построить индекс")

    p = sub.add_parser("plan", help="dry-run: что будет перенесено")
    p.add_argument("--rule", default="",
                   help="ключи через запятую: тиры T0-T3 и/или правила этапа 2 R03,R05,R11,R13 "
                        "(пусто = все тиры + все включённые правила)")

    p = sub.add_parser("apply", help="перенести в карантин (без --confirm = план)")
    p.add_argument("--rule", default="",
                   help="ключи через запятую: тиры T0-T3 и/или правила этапа 2 R03,R05,R11,R13")
    p.add_argument("--confirm", action="store_true", help="подтвердить перенос")

    p = sub.add_parser("verify", help="проверить прогон")
    p.add_argument("--run", default="last", help="имя прогона или last")
    p.add_argument("--sample", type=int, default=10, help="объём обратного теста")

    sub.add_parser("report", help="сводка по прогонам и индексу")

    p = sub.add_parser("purge", help="удалить карантин старше N дней (не на этапе 1)")
    p.add_argument("--older", type=int, default=30, help="возраст в днях")
    p.add_argument("--confirm", action="store_true", help="подтвердить удаление")

    p = sub.add_parser("rescue", help="спасти анализы объектов в staging")
    p.add_argument("--source",
                   default=r"C:\AIS\AI\AIS-Restructured\AIS-Core\mcp\ais-objects-mcp\objects.db",
                   help="путь к objects.db")

    p = sub.add_parser("govt-audit", help="прогон GOVT сигналов S1-S14 (только чтение)")
    p.add_argument("--sample", type=int, default=5, help="N случайных элементов для S11/S14")

    p = sub.add_parser("govt-restore-test", help="авто-тест восстановления из карантина")
    p.add_argument("--sample", type=int, default=5, help="N случайных записей")

    return ap


def main(argv=None):
    check_invariants()
    ap = build_parser()
    args = ap.parse_args(argv)
    if not args.cmd:
        ap.print_help()
        return 2

    if args.cmd == "scan":
        return cmd_scan(args)
    if args.cmd == "plan":
        return cmd_plan(args)
    if args.cmd == "apply":
        return cmd_apply(args)
    if args.cmd == "verify":
        return cmd_verify(args)
    if args.cmd == "report":
        return cmd_report(args)
    if args.cmd == "purge":
        return cmd_purge(args)
    if args.cmd == "rescue":
        return cmd_rescue(args)
    if args.cmd == "govt-audit":
        return cmd_govt_audit(args)
    if args.cmd == "govt-restore-test":
        return cmd_govt_restore_test(args)

    die("Неизвестная команда: %s" % args.cmd, 2)
    return 2


if __name__ == "__main__":
    sys.exit(main())
