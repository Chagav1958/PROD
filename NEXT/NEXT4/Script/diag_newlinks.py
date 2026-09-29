# -*- coding: utf-8 -*-
"""Срез новых данных после скана: пример новых связей, их регистр, max id."""
import sqlite3
c = sqlite3.connect(r'file:C:\AIS\AI\Prod\NEXT\NEXT4\data\next4.db?mode=ro', uri=True)
print("new links:", c.execute("SELECT count(*) FROM links WHERE id > 547516").fetchone()[0])
for r in c.execute("SELECT id, from_id, from_obj, from_kind, to_id, to_obj, to_kind, dep_type, context, location, comment, source, confidence, created_at FROM links WHERE id > 547516 LIMIT 5"):
    print(r)
print("new mis->mis:", c.execute("SELECT count(*) FROM links WHERE id > 547516 AND from_obj IN (SELECT name FROM objects WHERE db='mis') AND to_obj IN (SELECT name FROM objects WHERE db='mis')").fetchone()[0])
print("new to mis-tables:", c.execute("SELECT count(*) FROM links WHERE id > 547516 AND to_obj IN (SELECT name FROM objects WHERE lib IN ('mis|Tables','mis|Views'))").fetchone()[0])
print("max link id now:", c.execute("SELECT max(id) FROM links").fetchone()[0])
