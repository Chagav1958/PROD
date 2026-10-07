# -*- coding: utf-8 -*-
r"""Удаление записи бизнес-правила по id из knowledge.db (ais-catalog).

Использование:
    python delete_business_rule.py <id> [--db <путь>]

Перед удалением делает бэкап всей БД (backup API) в archives\KNOWLEDGE-BACKUP.
Безопасно: business_rules не индексируется FTS, удаление не затрагивает knowledge.
"""
import os
import sys
import sqlite3
import datetime

DEFAULT_DB = os.path.join(os.path.dirname(os.path.abspath(__file__)), "knowledge.db")
DST_DIR = r"C:\AIS\AI\Prod\archives\KNOWLEDGE-BACKUP"


def main():
    if len(sys.argv) < 2:
        print("Использование: python delete_business_rule.py <id> [--db <путь>]")
        return 2
    try:
        rid = int(sys.argv[1])
    except ValueError:
        print("id должен быть числом")
        return 2
    db = DEFAULT_DB
    if "--db" in sys.argv:
        db = sys.argv[sys.argv.index("--db") + 1]

    if not os.path.exists(db):
        print("НЕТ ФАЙЛА:", db)
        return 1

    os.makedirs(DST_DIR, exist_ok=True)
    stamp = datetime.datetime.now().strftime("%Y%m%d_%H%M%S")
    bak = os.path.join(DST_DIR, "knowledge_predelete_%s.db" % stamp)
    src = sqlite3.connect("file:%s?mode=ro" % db.replace("\\", "/"), uri=True)
    dst = sqlite3.connect(bak)
    src.backup(dst)
    integrity = dst.execute("PRAGMA integrity_check").fetchone()[0]
    dst.close()
    src.close()
    print("БЭКАП:", bak, "integrity=", integrity)

    conn = sqlite3.connect(db)
    row = conn.execute(
        "SELECT id, process_name, target_table, condition FROM business_rules WHERE id = ?",
        (rid,),
    ).fetchone()
    if row is None:
        print("Запись с id=%d не найдена" % rid)
        conn.close()
        return 1
    print("УДАЛЯЮ:", row[0], "|", row[1], "|", row[2], "|", row[3])
    conn.execute("DELETE FROM business_rules WHERE id = ?", (rid,))
    conn.commit()
    total = conn.execute("SELECT COUNT(*) FROM business_rules").fetchone()[0]
    ids = [r[0] for r in conn.execute("SELECT id FROM business_rules ORDER BY id").fetchall()]
    conn.close()
    print("business_rules после удаления: count=%d ids=%s" % (total, ids))
    return 0


if __name__ == "__main__":
    sys.exit(main())
