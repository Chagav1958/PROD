# -*- coding: utf-8 -*-
"""Сэмплы queue из локальной next4.db: какие parent_key (кроме ENTRY)."""
import sqlite3
c = sqlite3.connect(r'file:C:\AIS\AI\Prod\NEXT\NEXT4\data\next4.db?mode=ro', uri=True)
print("total:", c.execute("SELECT count(*) FROM queue").fetchone()[0])
print("non-entry:", c.execute("SELECT count(*) FROM queue WHERE parent_key NOT LIKE 'ENTRY%' AND parent_key NOT LIKE 'auto:%'").fetchone()[0])
for r in c.execute("SELECT obj_id, parent_key, status FROM queue WHERE parent_key NOT LIKE 'ENTRY%' AND parent_key NOT LIKE 'auto:%' LIMIT 10"):
    print(r)
print("--- objects cols:", [d[0] for d in c.execute("SELECT * FROM objects LIMIT 1").description])
print("--- obj sample:", c.execute("SELECT id, name, kind, obj_type, lib, src, db FROM objects LIMIT 3").fetchall())
