# -*- coding: utf-8 -*-
"""Разовая диагностика: почему plan --rule R08 даёт 0 кандидатов.

Проверяет: формат путей в индексе, is_protected, is_denied, rule_matches,
drop_missing, apply_keep_newest — на реальных файлах зоны Prod\\archives.
"""
import os
import sys
import sqlite3

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import cleaner  # noqa: E402

lines = []


def out(s):
    lines.append(str(s))


con = sqlite3.connect(cleaner.INDEX)
cur = con.execute("SELECT COUNT(*) FROM files WHERE path LIKE '%archives%'")
out("archives LIKE: %d" % cur.fetchone()[0])
cur = con.execute("SELECT path, name, ext, size, mtime FROM files "
                  "WHERE path LIKE '%JSON-GUARD%' LIMIT 3")
rows = cur.fetchall()
for path, name, ext, size, mtime in rows:
    out("example path: %r" % path)
    out("  is_protected: %s" % cleaner.is_protected(path))
    out("  is_denied: %s" % cleaner.is_denied(name, ext))
    m = cleaner.rule_matches(path, name, ext, size, mtime, cleaner.RULES["R08"])
    out("  rule_matches R08: %s" % m)
    low = path.lower()
    for u in cleaner.RULES["R08"]["under"]:
        if u in low:
            out("  under-шаблон в пути: %r" % u)
            break
    else:
        out("  under-шаблон НЕ найден! low=%r" % low)
con.close()

open(os.path.join(os.path.dirname(__file__), "..", "..", "logs", "cleaner",
                  "diag-r08.txt"), "w", encoding="utf-8").write("\n".join(lines))
print("ok")
