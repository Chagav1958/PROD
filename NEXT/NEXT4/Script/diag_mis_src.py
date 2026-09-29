# -*- coding: utf-8 -*-
import sqlite3
c = sqlite3.connect(r'file:C:\AIS\AI\Prod\NEXT\NEXT4\data\next4.db?mode=ro', uri=True)
print("mis proc src:", c.execute("SELECT src, count(*) FROM objects WHERE lib='mis|Procedure' GROUP BY src").fetchall())
print("golden tables src:", c.execute("SELECT src, count(*) FROM objects WHERE lib='golden|Tables' GROUP BY src").fetchall())
print("golden views src:", c.execute("SELECT src, count(*) FROM objects WHERE lib='golden|Views' GROUP BY src").fetchall())
print("mis files sample:", c.execute("SELECT name, src, file_path FROM objects WHERE lib='mis|Procedure' LIMIT 3").fetchall())
