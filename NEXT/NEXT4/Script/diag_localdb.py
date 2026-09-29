# -*- coding: utf-8 -*-
"""Диагностика локальной next4.db: таблицы, queue, связи."""
import sqlite3
c = sqlite3.connect(r'C:\AIS\AI\Prod\NEXT\NEXT4\data\next4.db')
print("TABLES:", [r[0] for r in c.execute("SELECT name FROM sqlite_master WHERE type='table'")])
for t in ['queue', 'links', 'objects', 'obj', 'lnk', 'sessions']:
    try:
        n = c.execute(f"SELECT count(*) FROM {t}").fetchone()[0]
        print(f"{t}: {n}")
    except Exception as ex:
        print(f"{t}: ERR {ex}")
try:
    print("QUEUE_COLS:", [r[1] for r in c.execute("PRAGMA table_info(queue)")])
    print("QUEUE_SAMPLE:", c.execute("SELECT * FROM queue LIMIT 5").fetchall())
except Exception as ex:
    print("queue detail ERR:", ex)
