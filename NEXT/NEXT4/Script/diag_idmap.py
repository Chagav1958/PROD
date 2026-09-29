# -*- coding: utf-8 -*-
"""Проверка соответствия obj_id: локальная next4.db vs golden."""
import sqlite3
c = sqlite3.connect(r'file:C:\AIS\AI\Prod\NEXT\NEXT4\data\next4.db?mode=ro', uri=True)
sample = c.execute("SELECT id, name FROM objects WHERE id IN (1294, 1295, 1, 7030)").fetchall()
for oid, nm in sample:
    print(oid, nm)
print("queue obj_ids in objects:", c.execute("SELECT count(*) FROM queue q LEFT JOIN objects o ON o.id=q.obj_id WHERE o.id IS NULL").fetchone()[0])
