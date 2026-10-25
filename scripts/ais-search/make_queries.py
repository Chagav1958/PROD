# -*- coding: utf-8 -*-
"""
make_queries.py — ЦОД Ш3, фаза R5: контрольный корпус запросов для замера recall@10.

Эталонная истина ОБЪЕКТИВНА: запрос строится из известного имени (документа, объекта,
задачи Jira, wiki-страницы), релевантным считается сам этот документ (для candidate —
все кандидаты объекта). Подбор детерминированный (равномерная выборка по отсортированному
id), воспроизводим без случайности.

Выход: eval\\queries.json (30–50 запросов, покрытие всех 7 scope).

  python make_queries.py [--out eval\\queries.json]
"""
import argparse
import datetime
import io
import json
import os
import re
import sqlite3
import sys

CATALOG = r"C:\AIS\AI\Prod\services\Katalog\data\catalog.db"
NEXT4 = r"C:\AIS\AI\Prod\NEXT\NEXT4\data\next4.db"
HERE = os.path.dirname(os.path.abspath(__file__))

N_DOCS = 12
N_OBJECT = 12
N_CANDIDATE = 5
N_JIRA = 4
N_WIKI = 3
N_FILE = 4
N_VARIANT = 3
N_SEMANTIC = 7


def _uri(path):
    return "file:" + path.replace("\\", "/")


def _evenly(rows, n):
    """Равномерная детерминированная выборка n из rows (rows уже отсортированы)."""
    if len(rows) <= n:
        return list(rows)
    step = len(rows) / float(n)
    return [rows[int(i * step)] for i in range(n)]


def _clean_query(s):
    s = (s or "").strip()
    s = re.sub(r"\s+", " ", s)
    return s


def gen_docs(qs):
    con = sqlite3.connect(_uri(CATALOG) + "?mode=ro", uri=True)
    rows = con.execute("""SELECT id, name, title, area, doc_kind, doc_type
                            FROM doc
                           WHERE is_current=1 AND is_noise=0 AND is_archived=0
                             AND area='Current'
                             AND length(name) BETWEEN 6 AND 60
                             AND name NOT LIKE '%% %%'
                           ORDER BY id""").fetchall()
    con.close()
    picked = _evenly(rows, N_DOCS)
    for doc_id, name, title, area, kind, dtype in picked:
        base = re.sub(r"\.[A-Za-z0-9]{1,6}$", "", name or "")  # без расширения
        q = _clean_query(base if len(base) >= 4 else (name or ""))
        if not q:
            continue
        qs.append({"area": "docs", "scope": "docs", "backend": "katalog",
                   "query": q, "expect": [{"src_db": "workspace", "src_id": doc_id}],
                   "note": "%s %s/%s" % (area, kind, dtype)})


def gen_object(qs):
    con = sqlite3.connect(_uri(NEXT4) + "?mode=ro", uri=True)
    rows = con.execute("""SELECT id, obj_name FROM search_doc
                           WHERE src='obj' AND obj_name IS NOT NULL AND obj_name <> ''
                           ORDER BY id""").fetchall()
    con.close()
    picked = _evenly(rows, N_OBJECT)
    for doc_id, name in picked:
        qs.append({"area": "domain", "scope": "object", "backend": "next4",
                   "query": _clean_query(name),
                   "expect": [{"src_db": "domain", "src_id": doc_id}], "note": "obj"})


def gen_candidate(qs):
    con = sqlite3.connect(_uri(NEXT4) + "?mode=ro", uri=True)
    names = [r[0] for r in con.execute("""SELECT obj_name FROM search_doc
        WHERE src='candidate' AND obj_name IS NOT NULL AND obj_name <> ''
        GROUP BY obj_name HAVING COUNT(*) BETWEEN 1 AND 6 ORDER BY obj_name""").fetchall()]
    picked = _evenly(names, N_CANDIDATE)
    for name in picked:
        ids = [r[0] for r in con.execute(
            "SELECT id FROM search_doc WHERE src='candidate' AND obj_name=?", (name,)).fetchall()]
        qs.append({"area": "domain", "scope": "candidate", "backend": "next4",
                   "query": _clean_query(name),
                   "expect": [{"src_db": "domain", "src_id": i} for i in ids],
                   "note": "кандидаты объекта (%d)" % len(ids)})
    con.close()


def gen_jira(qs):
    con = sqlite3.connect(_uri(NEXT4) + "?mode=ro", uri=True)
    rows = con.execute("""SELECT id, title FROM search_doc
                           WHERE src='jira' AND title IS NOT NULL AND title <> ''
                           ORDER BY id""").fetchall()
    con.close()
    for doc_id, key in _evenly(rows, N_JIRA):
        qs.append({"area": "domain", "scope": "jira", "backend": "next4",
                   "query": _clean_query(key),
                   "expect": [{"src_db": "domain", "src_id": doc_id}], "note": "jira"})


def gen_wiki(qs):
    con = sqlite3.connect(_uri(NEXT4) + "?mode=ro", uri=True)
    rows = con.execute("""SELECT id, obj_name FROM search_doc
                           WHERE src='wiki' AND obj_name IS NOT NULL AND obj_name <> ''
                           ORDER BY id""").fetchall()
    con.close()
    for doc_id, name in _evenly(rows, N_WIKI):
        qs.append({"area": "domain", "scope": "wiki", "backend": "next4",
                   "query": _clean_query(name),
                   "expect": [{"src_db": "domain", "src_id": doc_id}], "note": "wiki"})


def gen_file(qs):
    con = sqlite3.connect(_uri(NEXT4) + "?mode=ro", uri=True)
    rows = con.execute("""SELECT id, obj_name FROM search_doc
                           WHERE src='file' AND obj_name IS NOT NULL
                           ORDER BY id""").fetchall()
    con.close()
    for doc_id, name in _evenly(rows, N_FILE):
        base = re.sub(r"\.[A-Za-z0-9]{1,6}$", "", name or "")
        qs.append({"area": "domain", "scope": "file", "backend": "next4",
                   "query": _clean_query(base if len(base) >= 4 else name),
                   "expect": [{"src_db": "domain", "src_id": doc_id}], "note": "file"})


def gen_variant(qs):
    con = sqlite3.connect(_uri(NEXT4) + "?mode=ro", uri=True)
    rows = con.execute("""SELECT id, obj_name FROM search_doc
                           WHERE src='variant' AND obj_name IS NOT NULL AND obj_name <> ''
                           ORDER BY id""").fetchall()
    con.close()
    for doc_id, name in _evenly(rows, N_VARIANT):
        qs.append({"area": "domain", "scope": "variant", "backend": "next4",
                   "query": _clean_query(name),
                   "expect": [{"src_db": "domain", "src_id": doc_id}], "note": "variant"})


def gen_semantic(qs):
    """Естественно-языковые запросы: фраза из описания объекта → релевантен сам объект."""
    con = sqlite3.connect(_uri(NEXT4) + "?mode=ro", uri=True)
    rows = con.execute("""SELECT s.id, s.obj_name, o.obj_describe
                            FROM search_doc s
                            JOIN AS_1892_DescribeAIS_Obj o ON o.obj_name = s.obj_name
                           WHERE s.src='obj' AND o.obj_describe IS NOT NULL
                             AND length(o.obj_describe) BETWEEN 60 AND 400
                           ORDER BY s.id""").fetchall()
    con.close()
    picked = _evenly(rows, N_SEMANTIC)
    for doc_id, name, desc in picked:
        m = re.match(r"([^\.!?]{20,90})", desc or "")
        if not m:
            continue
        phrase = m.group(1)
        phrase = re.sub(r"\s+", " ", phrase).strip()
        phrase = re.sub(r"[А-Яа-яЁё]", lambda mm: mm.group(0).lower(), phrase[:1]) + phrase[1:]
        qs.append({"area": "domain", "scope": "object", "backend": "next4",
                   "query": phrase,
                   "expect": [{"src_db": "domain", "src_id": doc_id}],
                   "note": "семантический (из описания %s)" % name})


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", default=os.path.join(HERE, "eval", "queries.json"))
    args = ap.parse_args()
    try:
        sys.stdout.reconfigure(encoding="utf-8")
    except Exception:
        pass

    qs = []
    gen_docs(qs)
    gen_object(qs)
    gen_candidate(qs)
    gen_jira(qs)
    gen_wiki(qs)
    gen_file(qs)
    gen_variant(qs)
    gen_semantic(qs)
    for i, q in enumerate(qs, 1):
        q["id"] = "q%03d" % i

    doc = {"generated_at": datetime.datetime.now().strftime("%Y-%m-%d %H:%M:%S"),
           "tool": "make_queries.py (ЦОД Ш3)",
           "count": len(qs),
           "queries": qs}
    out_dir = os.path.dirname(os.path.abspath(args.out))
    if not os.path.isdir(out_dir):
        os.makedirs(out_dir, exist_ok=True)
    with io.open(args.out, "w", encoding="utf-8") as f:
        json.dump(doc, f, ensure_ascii=False, indent=1)

    by_scope = {}
    for q in qs:
        by_scope[q["scope"]] = by_scope.get(q["scope"], 0) + 1
    print("Запросов: %d -> %s" % (len(qs), os.path.abspath(args.out)))
    print("По scope: %s" % ", ".join("%s=%d" % kv for kv in sorted(by_scope.items())))
    for q in qs[:6]:
        print("  пример %s [%s/%s]: %r" % (q["id"], q["area"], q["scope"], q["query"]))


if __name__ == "__main__":
    main()
