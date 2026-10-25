#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Обслуживание opencode.db: онлайн-бэкап, integrity_check, VACUUM.
Запускать при ЗАКРЫТОМ OpenCode (см. Maintain-OpenCode-Db.bat)."""
import os
import sqlite3
import shutil
import datetime

DB = r'C:\Users\vchaga\.local\share\opencode\opencode.db'
BK_DIR = r'C:\AIS\AI\Service\backups\opencode-db'
os.makedirs(BK_DIR, exist_ok=True)
stamp = datetime.datetime.now().strftime('%Y%m%d_%H%M%S')
bk = os.path.join(BK_DIR, 'opencode_%s.db' % stamp)

print('размер до:', os.path.getsize(DB))
con = sqlite3.connect(DB, timeout=30)
print('integrity_check:', con.execute('PRAGMA integrity_check').fetchone()[0])
print('бэкап ->', bk)
bck = sqlite3.connect(bk)
with bck:
    con.backup(bck)
bck.close()
print('бэкап готов:', os.path.getsize(bk))
print('VACUUM...')
con.execute('VACUUM')
con.close()
print('размер после:', os.path.getsize(DB))
print('ГОТОВО')
