r"""db_backup.py — консистентные резервные копии баз знаний SQLite (backup API, корректно при WAL).

ПЕРЕНОС НА ДРУГОЙ ПК/ПРОЕКТ. Порядок определения баз:
1) аргументы командной строки (пути к .db);
2) db_backup.config.json в корне проекта (ключ "databases", необязательный "out_dir");
3) список по умолчанию (проект AIS).

Примеры:
    python db_backup.py                                  набор по умолчанию
    python db_backup.py C:\\data\\a.db C:\\data\\b.db     явные базы
    python db_backup.py --out C:\\backup\\db              свой каталог копий
"""
import argparse
import datetime
import json
import os
import sqlite3
import sys

PROD = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CONFIG_NAME = "db_backup.config.json"

DEFAULT_DATABASES = [
    r"scripts\ais_catalog_mcp\knowledge.db",
    r"scripts\opencode_mcp\knowledge.db",
    r"scripts\ais_objects_mcp\objects.db",
]
DEFAULT_OUT = os.path.join("archives", "KNOWLEDGE-BACKUP")
TABLES = ("knowledge", "object_metadata", "objects", "dependencies", "business_rules")


def load_settings(config_path=None):
    """Читает db_backup.config.json (если есть). Возвращает (databases, out_dir)."""
    path = config_path or os.path.join(PROD, CONFIG_NAME)
    if not os.path.isfile(path):
        return list(DEFAULT_DATABASES), os.path.join(PROD, DEFAULT_OUT), None
    try:
        with open(path, encoding="utf-8-sig") as f:
            cfg = json.load(f)
    except Exception as e:
        print("КОНФИГ не прочитан (%s): %s" % (os.path.basename(path), e))
        return list(DEFAULT_DATABASES), os.path.join(PROD, DEFAULT_OUT), None
    dbs = cfg.get("databases") or list(DEFAULT_DATABASES)
    out = cfg.get("out_dir") or DEFAULT_OUT
    out = out if os.path.isabs(out) else os.path.join(PROD, out)
    return [d if os.path.isabs(d) else os.path.join(PROD, d) for d in dbs], out, path


def backup_one(src, dst_dir, stamp):
    base = os.path.splitext(os.path.basename(src))[0]
    dst = os.path.join(dst_dir, "%s_%s.db" % (base, stamp))
    s = sqlite3.connect("file:%s?mode=ro" % src.replace("\\", "/"), uri=True)
    d = sqlite3.connect(dst)
    try:
        s.backup(d)                      # консистентная копия, источник не останавливается
        integrity = d.execute("PRAGMA integrity_check").fetchone()[0]
        count = None
        for t in TABLES:
            try:
                count = d.execute("SELECT COUNT(*) FROM %s" % t).fetchone()[0]
                break
            except sqlite3.Error:
                continue
    finally:
        d.close()
        s.close()
    ok = integrity == "ok"
    print("%-4s %-18s -> %-36s строк=%-7s integrity=%-4s %d байт"
          % ("OK" if ok else "ОШИБКА", base, os.path.basename(dst), count, integrity,
             os.path.getsize(dst)))
    return 0 if ok else 1


def main():
    ap = argparse.ArgumentParser(description="Резервные копии баз знаний SQLite")
    ap.add_argument("databases", nargs="*", help="пути к .db (по умолчанию — набор проекта)")
    ap.add_argument("--out", help="каталог копий (по умолчанию archives\\KNOWLEDGE-BACKUP)")
    ap.add_argument("--config", help="файл db_backup.config.json")
    args = ap.parse_args()

    dbs, out_dir, cfg_path = load_settings(args.config)
    if args.databases:
        dbs = [d if os.path.isabs(d) else os.path.join(PROD, d) for d in args.databases]
    if args.out:
        out_dir = args.out if os.path.isabs(args.out) else os.path.join(PROD, args.out)
    if cfg_path:
        print("КОНФИГ: %s" % cfg_path)

    os.makedirs(out_dir, exist_ok=True)
    stamp = datetime.datetime.now().strftime("%Y%m%d_%H%M")
    fail = 0
    for src in dbs:
        if not os.path.exists(src):
            print("НЕТ ФАЙЛА:", src)
            fail += 1
            continue
        fail += backup_one(src, out_dir, stamp)
    print("ИТОГ: ошибок =", fail, "| копии:", out_dir)
    return 1 if fail else 0


if __name__ == "__main__":
    sys.exit(main())
