# -*- coding: utf-8 -*-
"""Импорт файлов mis/Tables + mis/Views в next4.db objects (замечание 6).

Конвенция как у mis|Procedure: kind=SQL, src=main, lib=mis|<Type>, db=mis,
status=new, priority=100. Только недостающие (UNIQUE name/kind/src/lib).
Перед импортом — копия next4.db в temp/.
"""
import hashlib
import os
import shutil
import sqlite3
import sys
from datetime import datetime

SQLITE_DB = r'C:\AIS\AI\Prod\NEXT\NEXT4\data\next4.db'
BASE = r'C:\AIS\AI\Prod\BD\galaxy\mis'
DIRS = [('Tables', 'Table'), ('Views', 'View')]
BACKUP_DIR = r'C:\AIS\AI\Prod\NEXT\NEXT4\temp'


def main():
    ts = datetime.now().strftime('%Y%m%d_%H%M')
    os.makedirs(BACKUP_DIR, exist_ok=True)
    bak = os.path.join(BACKUP_DIR, f'next4_backup_{ts}.db')
    shutil.copy2(SQLITE_DB, bak)
    print(f"backup: {bak}")

    con = sqlite3.connect(SQLITE_DB)
    cur = con.cursor()
    now = datetime.now().strftime('%Y-%m-%d %H:%M:%S')
    added, skipped = 0, 0
    for dirname, otype in DIRS:
        d = os.path.join(BASE, dirname)
        files = sorted(f for f in os.listdir(d) if f.lower().endswith('.sql'))
        print(f"{dirname}: файлов {len(files)}")
        for f in files:
            name = os.path.splitext(f)[0]
            lib = f'mis|{dirname}'
            ex = cur.execute(
                "SELECT COUNT(*) FROM objects WHERE name=? AND kind='SQL' AND src='main' AND lib=?",
                (name, lib)).fetchone()[0]
            if ex:
                skipped += 1
                continue
            fp = os.path.join(d, f)
            with open(fp, 'rb') as fh:
                data = fh.read()
            sha = hashlib.sha256(data).hexdigest()[:16].upper()
            cur.execute(
                "INSERT INTO objects (name, kind, obj_type, lib, src, db, file_path, file_size,"
                " file_sha256, title, describe, status, priority, created_at)"
                " VALUES (?, 'SQL', ?, ?, 'main', 'mis', ?, ?, ?, NULL, NULL, 'new', 100, ?)",
                (name, otype, lib, fp, len(data), sha, now))
            added += 1
    con.commit()
    print(f"added: {added}, skipped (уже есть): {skipped}")
    print("total objects:", cur.execute("SELECT COUNT(*) FROM objects").fetchone()[0])
    con.close()
    return 0


if __name__ == '__main__':
    sys.exit(main())
