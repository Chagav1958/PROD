# -*- coding: utf-8 -*-
"""src у SQL-объектов, max id в sqlite; наличие собранного N4.Scan."""
import sqlite3, os
c = sqlite3.connect(r'file:C:\AIS\AI\Prod\NEXT\NEXT4\data\next4.db?mode=ro', uri=True)
print("src:", c.execute("SELECT src, count(*) FROM objects WHERE kind='SQL' GROUP BY src").fetchall())
print("max obj id:", c.execute("SELECT max(id) FROM objects").fetchone()[0])
print("max link id:", c.execute("SELECT max(id) FROM links").fetchone()[0])
print("mis tables in objects:", c.execute("SELECT count(*) FROM objects WHERE lib='mis|Tables'").fetchone()[0])
print("mis views in objects:", c.execute("SELECT count(*) FROM objects WHERE lib='mis|Views'").fetchone()[0])
for p in [r'C:\AIS\AI\Prod\NEXT\NEXT4\Script\N4.Scan\bin\Release\net6.0\N4.Scan.exe',
          r'C:\AIS\AI\Prod\NEXT\NEXT4\Script\N4.Scan\bin\Debug\net6.0\N4.Scan.exe']:
    print(p, os.path.isfile(p))
