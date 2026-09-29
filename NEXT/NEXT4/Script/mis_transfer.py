# -*- coding: utf-8 -*-
"""Перенос новых объектов (id>7030) и связей (id>547516) в galaxy.golden (замечание 6).

Конвенции как в ais1892_import_v2.py: esc ('' -> NULL), связи — strip+lower
ключевых полей, дедуп по нормализованному ключу (первый = min id).
Пароль — из env ODBC_PWD. Выход: mis_transfer.sql (cp1251) + запуск isql.
"""
import os
import sqlite3
import subprocess
import sys

SQLITE_DB = r'C:\AIS\AI\Prod\NEXT\NEXT4\data\next4.db'
OUT_SQL = r'C:\AIS\AI\Prod\NEXT\NEXT4\Script\mis_transfer.sql'
OLD_MAX_OBJ = 7030
OLD_MAX_LNK = 547516


def esc(val):
    if val is None:
        return "NULL"
    if isinstance(val, str):
        s = val.replace("'", "''")
        if s == "":
            return "NULL"
        return "'" + s + "'"
    return str(val)


def norm(s):
    return (s or "").strip().lower()


def main():
    pwd = os.environ.get('ODBC_PWD', '')
    if not pwd:
        print("ERROR: ODBC_PWD не задан")
        return 1
    con = sqlite3.connect('file:%s?mode=ro' % SQLITE_DB, uri=True)
    con.row_factory = sqlite3.Row
    cur = con.cursor()

    parts = ["SET CHAINED OFF\nGO\n", "USE golden\nGO\n"]

    # --- objects ---
    objs = cur.execute("SELECT * FROM objects WHERE id > ? ORDER BY id", (OLD_MAX_OBJ,)).fetchall()
    print(f"new objects: {len(objs)}")
    seen_o = set()
    no, ndup_o = 0, 0
    parts.append("-- ==== new objects (mis Tables/Views) ====\n")
    for d in objs:
        key = (d["name"], d["kind"], d["src"], d["lib"])
        if key in seen_o:
            ndup_o += 1
            continue
        seen_o.add(key)
        vals = ",".join([
            str(d["id"]), esc(d["name"]), esc(d["kind"]), esc(d["obj_type"]),
            esc(d["lib"]), esc(d["src"]), esc(d["db"]), esc(d["file_path"]),
            str(d["file_size"]), esc(d["file_sha256"]), esc(d["title"]),
            esc(d["describe"]), esc(d["status"]), str(d["priority"]),
            esc(d["created_at"]), esc(d["processed_at"]), esc(d["processed_by"]),
        ])
        parts.append(
            "INSERT INTO AS_1892_DescribeAIS_Obj "
            "(obj_id,obj_name,obj_kind,obj_type,obj_lib,obj_src,obj_db,obj_path,obj_size,"
            "obj_sha,obj_title,obj_describe,obj_status,obj_priority,obj_created,obj_processed,obj_by) "
            f"VALUES ({vals})\nGO\n")
        no += 1
    print(f"  objects INSERT: {no}, dup skipped: {ndup_o}")

    # --- links ---
    links = cur.execute("SELECT * FROM links WHERE id > ? ORDER BY id", (OLD_MAX_LNK,)).fetchall()
    print(f"new links: {len(links)}")
    seen_l = set()
    nl, ndup_l = 0, 0
    parts.append("-- ==== new links ====\n")
    for d in links:
        fo, fk = norm(d["from_obj"]), norm(d["from_kind"])
        to, tk = norm(d["to_obj"]), norm(d["to_kind"])
        dep, ctx = norm(d["dep_type"]), norm(d["context"])
        key = (fo, fk, to, tk, dep, ctx)
        if key in seen_l:
            ndup_l += 1
            continue
        seen_l.add(key)
        com = d["comment"]
        vals = ",".join([
            str(d["id"]),
            "NULL" if d["from_id"] is None else str(d["from_id"]),
            esc(fo), esc(fk),
            "NULL" if d["to_id"] is None else str(d["to_id"]),
            esc(to), esc(tk), esc(dep), esc(ctx),
            esc(d["location"]),
            "NULL" if (com is None or com == "") else esc(com),
            esc(d["source"]), esc(d["confidence"]), esc(d["created_at"]),
        ])
        parts.append(
            "INSERT INTO AS_1892_DescribeAIS_Lnk "
            "(lnk_id,lnk_from_id,lnk_from_obj,lnk_from_kind,lnk_to_id,lnk_to_obj,lnk_to_kind,"
            "lnk_dep,lnk_ctx,lnk_loc,lnk_note,lnk_src,lnk_conf,lnk_created) "
            f"VALUES ({vals})\nGO\n")
        nl += 1
    print(f"  links INSERT: {nl}, dup skipped: {ndup_l}")
    con.close()

    with open(OUT_SQL, "wb") as f:
        f.write("".join(parts).encode("cp1251", errors="replace"))
    print(f"SQL записан: {OUT_SQL} ({os.path.getsize(OUT_SQL)} байт)")

    r = subprocess.run(
        ['isql', '-S', 'galaxy', '-D', 'golden', '-U', 'vchaga', '-P', pwd,
         '-w', '65535', '-i', OUT_SQL],
        capture_output=True, text=True, timeout=3600)
    out = (r.stdout or "") + "\n" + (r.stderr or "")
    errs = [l for l in out.splitlines() if l.strip().startswith("Msg ")]
    print(f"isql code: {r.returncode}, Msg-строк: {len(errs)}")
    for e in errs[:15]:
        print(f"  {e}")
    tail = "\n".join(out.splitlines()[-5:])
    print(f"--- хвост вывода ---\n{tail}")
    return 0 if (r.returncode == 0 and not errs) else 2


if __name__ == '__main__':
    sys.exit(main())
