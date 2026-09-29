# -*- coding: utf-8 -*-
import sqlite3
c = sqlite3.connect(r'file:C:\AIS\AI\Prod\NEXT\NEXT4\data\next4.db?mode=ro', uri=True)
print("mis->mis case-sensitive:", c.execute(
    "SELECT count(*) FROM links WHERE from_obj IN (SELECT name FROM objects WHERE db='mis')"
    " AND to_obj IN (SELECT name FROM objects WHERE db='mis')").fetchone()[0])
print("mis->mis case-insensitive:", c.execute(
    "SELECT count(*) FROM links WHERE lower(from_obj) IN (SELECT lower(name) FROM objects WHERE db='mis')"
    " AND lower(to_obj) IN (SELECT lower(name) FROM objects WHERE db='mis')").fetchone()[0])
print("total links:", c.execute("SELECT count(*) FROM links").fetchone()[0])
