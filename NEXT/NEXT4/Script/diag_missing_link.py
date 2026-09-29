# -*- coding: utf-8 -*-
"""Какая связь не вставилась: локальные id>547516 минус golden lnk_id."""
import sqlite3
import subprocess
import os

pwd = os.environ.get('SQLPWD', '')
q = "SET NOCOUNT ON\nSELECT lnk_id FROM AS_1892_DescribeAIS_Lnk WHERE lnk_id > 547516 ORDER BY lnk_id\ngo\n"
qf = r'C:\AIS\AI\Prod\NEXT\NEXT4\temp\golden_newlnk.sql'
of = r'C:\AIS\AI\Prod\NEXT\NEXT4\temp\golden_newlnk.txt'
open(qf, 'w').write(q)
subprocess.run(['isql', '-S', 'galaxy', '-D', 'golden', '-U', 'vchaga', '-P', pwd,
                '-w', '300', '-i', qf, '-o', of], capture_output=True, timeout=300)
golden_ids = set()
for ln in open(of, encoding='cp1251', errors='replace'):
    ln = ln.strip()
    if ln.isdigit():
        golden_ids.add(int(ln))
print(f"golden new ids: {len(golden_ids)}")

c = sqlite3.connect(r'file:C:\AIS\AI\Prod\NEXT\NEXT4\data\next4.db?mode=ro', uri=True)
local_ids = [r[0] for r in c.execute("SELECT id FROM links WHERE id > 547516 ORDER BY id")]
missing = [i for i in local_ids if i not in golden_ids]
print(f"local new: {len(local_ids)}, missing in golden: {len(missing)}")
for i in missing:
    print(c.execute("SELECT id, from_obj, from_kind, to_obj, to_kind, dep_type, context FROM links WHERE id=?", (i,)).fetchone())
