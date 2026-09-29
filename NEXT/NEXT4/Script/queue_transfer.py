# -*- coding: utf-8 -*-
"""Перенос Queue из локальной next4.db в galaxy.golden (замечание 5: цепочки от первоисточника).

obj_id в golden совпадают с локальными (проверено). Таблица Queue в golden пуста (0 строк).
Генерирует SQL-файл (cp1251) и выполняет через isql. Пароль — из env ODBC_PWD (в файл не пишется).
"""
import os
import sqlite3
import subprocess
import sys

SQLITE_DB = r'C:\AIS\AI\Prod\NEXT\NEXT4\data\next4.db'
OUT_SQL = r'C:\AIS\AI\Prod\NEXT\NEXT4\Script\queue_transfer.sql'


def esc(val):
    if val is None:
        return "NULL"
    if isinstance(val, str):
        s = val.replace("'", "''")
        if s == "":
            return "NULL"
        return "'" + s + "'"
    return str(val)


def main():
    pwd = os.environ.get('ODBC_PWD', '')
    if not pwd:
        print("ERROR: ODBC_PWD не задан")
        return 1
    con = sqlite3.connect('file:%s?mode=ro' % SQLITE_DB, uri=True)
    cur = con.cursor()
    cur.execute("SELECT id, obj_id, parent_key, cycle_key, status, priority, session, updated_at FROM queue ORDER BY id")
    rows = cur.fetchall()
    print(f"queue rows in sqlite: {len(rows)}")
    parts = ["SET NOCOUNT ON\n"]
    for r in rows:
        vals = ",".join([str(r[0]), str(r[1]), esc(r[2]), esc(r[3]), esc(r[4]), str(r[5]), esc(r[6]), esc(r[7])])
        parts.append(
            "INSERT INTO AS_1892_DescribeAIS_Queue "
            "(q_id,q_obj_id,q_parent,q_cycle,q_status,q_priority,q_session,q_updated) "
            f"VALUES ({vals})\nGO\n"
        )
    with open(OUT_SQL, "wb") as f:
        f.write("".join(parts).encode("cp1251", errors="replace"))
    print(f"SQL записан: {OUT_SQL}")
    r = subprocess.run(
        ['isql', '-S', 'galaxy', '-D', 'golden', '-U', 'vchaga', '-P', pwd,
         '-w', '300', '-i', OUT_SQL],
        capture_output=True, text=True, timeout=600)
    print("STDOUT:", (r.stdout or "")[-2000:])
    print("STDERR:", (r.stderr or "")[-2000:])
    print("code:", r.returncode)
    return r.returncode


if __name__ == '__main__':
    sys.exit(main())
