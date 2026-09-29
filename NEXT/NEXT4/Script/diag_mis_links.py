# -*- coding: utf-8 -*-
"""mis в локальной next4.db: объекты, file_path, связи."""
import sqlite3, os
c = sqlite3.connect(r'file:C:\AIS\AI\Prod\NEXT\NEXT4\data\next4.db?mode=ro', uri=True)
print("objs by db:", c.execute("SELECT db, count(*) FROM objects WHERE kind='SQL' GROUP BY db").fetchall())
print("mis file sample:", c.execute("SELECT name, file_path FROM objects WHERE db='mis' LIMIT 5").fetchall())
print("mis files exist:", sum(1 for r in c.execute("SELECT file_path FROM objects WHERE db='mis' LIMIT 200") if r[0] and os.path.isfile(r[0])), "/200 checked")
print("links from mis:", c.execute("SELECT count(*) FROM links WHERE from_obj IN (SELECT name FROM objects WHERE db='mis')").fetchone()[0])
print("links to mis:", c.execute("SELECT count(*) FROM links WHERE to_obj IN (SELECT name FROM objects WHERE db='mis')").fetchone()[0])
print("links mis->mis:", c.execute("SELECT count(*) FROM links WHERE from_obj IN (SELECT name FROM objects WHERE db='mis') AND to_obj IN (SELECT name FROM objects WHERE db='mis')").fetchone()[0])
print("links dep sample mis:", c.execute("SELECT dep_type, count(*) FROM links WHERE from_obj IN (SELECT name FROM objects WHERE db='mis') GROUP BY dep_type").fetchall())
