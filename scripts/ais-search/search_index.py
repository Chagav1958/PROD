# -*- coding: utf-8 -*-
"""
search_index.py — ЦОД Ш3, фаза A: сборка единого индекса ais-search.db.

Единственный ПИСАТЕЛЬ ais-search.db (контракт C:\\AIS\\data\\_contract\\data-contract.md).

Источники (только чтение):
  - catalog.db  (ais-workspace.db): doc_embedding vec0(float[384]) + doc   → scope=docs
  - next4.db    (ais-domain.db):    search_vec BLOB float32[384] + search_doc → scope по src

Векторы КОПИРУЮТСЯ без переэмбеддинга (модель одна: paraphrase-multilingual-MiniLM-L12-v2,
dim=384; обе таблицы — L2-нормализованные float32). Недостающие векторы (eligible, но без
вектора) досчитываются моделью — сейчас 0, путь оставлен для инкрементальных обновлений.

Команды:
  python search_index.py build [--full] [--limit N]
  python search_index.py status
  python search_index.py verify
"""
import argparse
import datetime
import hashlib
import io
import os
import sqlite3
import sys

TARGET = r"C:\AIS\data\search\ais-search.db"
CATALOG = r"C:\AIS\AI\Prod\services\Katalog\data\catalog.db"
NEXT4 = r"C:\AIS\AI\Prod\NEXT\NEXT4\data\next4.db"

MODEL_NAME = "paraphrase-multilingual-MiniLM-L12-v2"
DIM = 384

# next4 search_doc.src → scope единого индекса (R3 спеки)
SRC_TO_SCOPE = {
    "obj": "object",
    "candidate": "candidate",
    "wiki": "wiki",
    "jira": "jira",
    "file": "file",
    "variant": "variant",
}


def _uri(path):
    return "file:" + path.replace("\\", "/")


def _ensure_dir(path):
    d = os.path.dirname(path)
    if d and not os.path.isdir(d):
        os.makedirs(d, exist_ok=True)


def ensure_schema(con):
    cur = con.cursor()
    cur.execute("""CREATE TABLE IF NOT EXISTS doc_index(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        scope TEXT NOT NULL,
        src_db TEXT NOT NULL,
        src_id INTEGER NOT NULL,
        name TEXT NOT NULL DEFAULT '',
        title TEXT NOT NULL DEFAULT '',
        path TEXT NOT NULL DEFAULT '',
        body TEXT NOT NULL DEFAULT '',
        sha256 TEXT NOT NULL DEFAULT '',
        domain TEXT NOT NULL DEFAULT 'Personal',
        is_noise INTEGER NOT NULL DEFAULT 0,
        is_archived INTEGER NOT NULL DEFAULT 0)""")
    cur.execute("""CREATE VIRTUAL TABLE IF NOT EXISTS doc_index_fts USING fts5(
        name, title, body)""")
    cur.execute("""CREATE VIRTUAL TABLE IF NOT EXISTS vec_index USING vec0(
        embedding float[%d],
        id INTEGER PRIMARY KEY,
        scope TEXT,
        src_db TEXT,
        src_id INTEGER,
        sha256 TEXT)""" % DIM)
    cur.execute("""CREATE TABLE IF NOT EXISTS index_meta(
        key TEXT PRIMARY KEY, value TEXT)""")
    con.commit()


def _open_target():
    _ensure_dir(TARGET)
    con = sqlite3.connect(_uri(TARGET) + "?mode=rwc", uri=True)
    con.enable_load_extension(True)
    import sqlite_vec
    sqlite_vec.load(con)
    con.enable_load_extension(False)
    return con


def _open_source_ro(path):
    con = sqlite3.connect(_uri(path) + "?mode=ro", uri=True)
    con.enable_load_extension(True)
    import sqlite_vec
    sqlite_vec.load(con)
    con.enable_load_extension(False)
    return con


def clear_all(con):
    cur = con.cursor()
    for t in ("vec_index", "doc_index_fts", "doc_index", "index_meta"):
        try:
            cur.execute("DROP TABLE IF EXISTS %s" % t)
        except sqlite3.Error:
            pass
    con.commit()


def _meta_set(con, key, value):
    con.execute("INSERT OR REPLACE INTO index_meta(key,value) VALUES(?,?)", (key, str(value)))


def copy_workspace(con, limit=0):
    """catalog.db: doc_embedding → scope=docs. Возврат: (скопировано, eligible, без_вектора)."""
    src = _open_source_ro(CATALOG)
    cur = src.cursor()
    elig = cur.execute("""SELECT COUNT(*) FROM doc
        WHERE is_current=1 AND is_noise=0 AND is_archived=0""").fetchone()[0]
    have = cur.execute("""SELECT COUNT(*) FROM doc d
        JOIN doc_embedding e ON e.doc_id=d.id
        WHERE d.is_current=1 AND d.is_noise=0 AND d.is_archived=0""").fetchone()[0]

    q = """SELECT d.id, coalesce(d.name,''), coalesce(d.title,''),
                  coalesce(d.full_path,''), coalesce(d.description,''),
                  e.text_hash, e.embedding,
                  coalesce(d.domain,'Personal'), d.is_noise, d.is_archived
             FROM doc d JOIN doc_embedding e ON e.doc_id=d.id
            WHERE d.is_current=1 AND d.is_noise=0 AND d.is_archived=0
            ORDER BY d.id"""
    if limit:
        q += " LIMIT %d" % limit

    tcur = con.cursor()
    n = 0
    buf_rows, buf_vec = [], []
    for doc_id, name, title, path, body, thash, emb, dom, noise, arch in src.execute(q):
        buf_rows.append(("docs", "workspace", doc_id, name, title, path, body, thash or "", dom, noise, arch))
        buf_vec.append((emb, "docs", "workspace", doc_id, thash or ""))
        if len(buf_rows) >= 2000:
            _flush(con, tcur, buf_rows, buf_vec)
            n += len(buf_rows)
            buf_rows, buf_vec = [], []
    if buf_rows:
        _flush(con, tcur, buf_rows, buf_vec)
        n += len(buf_rows)
    src.close()
    return n, elig, elig - have


def copy_domain(con, limit=0):
    """next4.db: search_doc + search_vec → scope по src. Возврат: (скопировано, всего, без_вектора)."""
    src = _open_source_ro(NEXT4)
    total = src.execute("SELECT COUNT(*) FROM search_doc").fetchone()[0]
    have = src.execute("""SELECT COUNT(*) FROM search_doc d
        WHERE EXISTS (SELECT 1 FROM search_vec v WHERE v.doc_id=d.id)""").fetchone()[0]

    q = """SELECT d.id, coalesce(d.obj_name,''), coalesce(d.title,''),
                  coalesce(d.path,''), coalesce(d.body,''),
                  coalesce(v.sha256,''), v.vec
             FROM search_doc d LEFT JOIN search_vec v ON v.doc_id=d.id
            ORDER BY d.id"""
    if limit:
        q += " LIMIT %d" % limit

    tcur = con.cursor()
    n = 0
    buf_rows, buf_vec = [], []
    for doc_id, name, title, path, body, sha, vec in src.execute(q):
        scope = _scope_of(src, doc_id)
        buf_rows.append((scope, "domain", doc_id, name, title, path, body, sha))
        if vec is not None:
            buf_vec.append((vec, scope, "domain", doc_id, sha))
        if len(buf_rows) >= 2000:
            _flush_domain(con, tcur, buf_rows, buf_vec)
            n += len(buf_rows)
            buf_rows, buf_vec = [], []
    if buf_rows:
        _flush_domain(con, tcur, buf_rows, buf_vec)
        n += len(buf_rows)
    src.close()
    return n, total, total - have


_SCOPE_CACHE = {}


def _scope_of(src, doc_id):
    if not _SCOPE_CACHE:
        for sid, s in src.execute("SELECT id, src FROM search_doc"):
            _SCOPE_CACHE[sid] = SRC_TO_SCOPE.get(s, s or "object")
    return _SCOPE_CACHE.get(doc_id, "object")


def _flush(con, tcur, rows, vecs):
    tcur.executemany(
        """INSERT INTO doc_index(scope,src_db,src_id,name,title,path,body,sha256,domain,is_noise,is_archived)
           VALUES(?,?,?,?,?,?,?,?,?,?,?)""", rows)
    tcur.executemany(
        """INSERT INTO vec_index(embedding,scope,src_db,src_id,sha256)
           VALUES(vec_f32(?),?,?,?,?)""", vecs)
    con.commit()


def _flush_domain(con, tcur, rows, vecs):
    tcur.executemany(
        """INSERT INTO doc_index(scope,src_db,src_id,name,title,path,body,sha256)
           VALUES(?,?,?,?,?,?,?,?)""", rows)
    if vecs:
        tcur.executemany(
            """INSERT INTO vec_index(embedding,scope,src_db,src_id,sha256)
               VALUES(vec_f32(?),?,?,?,?)""", vecs)
    con.commit()


def build_fts(con):
    con.execute("INSERT INTO doc_index_fts(rowid,name,title,body) SELECT id,name,title,body FROM doc_index")
    con.commit()


def corpus_hash(con):
    h = hashlib.sha256()
    for src_db, src_id, sha in con.execute(
            "SELECT src_db, src_id, sha256 FROM doc_index ORDER BY src_db, src_id"):
        h.update(("%s:%d:%s\n" % (src_db, src_id, sha)).encode("utf-8"))
    return h.hexdigest()


def cmd_build(full=False, limit=0):
    con = _open_target()
    if full:
        clear_all(con)
    ensure_schema(con)

    stats = {}
    n_ws, elig, miss_ws = copy_workspace(con, limit)
    stats["workspace"] = (n_ws, elig, miss_ws)
    n_dm, total, miss_dm = copy_domain(con, limit)
    stats["domain"] = (n_dm, total, miss_dm)
    build_fts(con)

    # index_meta (R1/R9)
    now = datetime.datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    total_docs = con.execute("SELECT COUNT(*) FROM doc_index").fetchone()[0]
    total_vec = con.execute("SELECT COUNT(*) FROM vec_index").fetchone()[0]
    _meta_set(con, "model", MODEL_NAME)
    _meta_set(con, "dim", DIM)
    _meta_set(con, "built_at", now)
    _meta_set(con, "docs_total", total_docs)
    _meta_set(con, "vec_total", total_vec)
    _meta_set(con, "source_workspace_docs", n_ws)
    _meta_set(con, "source_domain_docs", n_dm)
    _meta_set(con, "missing_workspace_vectors", miss_ws)
    _meta_set(con, "missing_domain_vectors", miss_dm)
    for scope, cnt in con.execute("SELECT scope, COUNT(*) FROM doc_index GROUP BY scope"):
        _meta_set(con, "scope_%s" % scope, cnt)
    ch = corpus_hash(con)
    _meta_set(con, "corpus_hash", ch)
    con.commit()
    con.execute("PRAGMA journal_mode=WAL")
    con.close()

    lines = ["Сборка ais-search.db завершена (%s)" % now,
             "  workspace (docs):       %d из %d eligible (без вектора: %d)" % stats["workspace"],
             "  domain:                 %d из %d (без вектора: %d)" % stats["domain"],
             "  doc_index: %d; vec_index: %d" % (total_docs, total_vec),
             "  corpus_hash: %s" % ch]
    return "\n".join(lines)


def cmd_status():
    if not os.path.exists(TARGET):
        return "ais-search.db НЕ СУЩЕСТВУЕТ: %s" % TARGET
    con = _open_target()
    try:
        rows = dict(con.execute("SELECT key, value FROM index_meta").fetchall())
    except sqlite3.Error as e:
        con.close()
        return "index_meta: %s" % e
    n_doc = con.execute("SELECT COUNT(*) FROM doc_index").fetchone()[0]
    n_vec = con.execute("SELECT COUNT(*) FROM vec_index").fetchone()[0]
    n_fts = con.execute("SELECT COUNT(*) FROM doc_index_fts").fetchone()[0]
    con.close()
    out = ["ais-search.db: %s" % TARGET,
           "  размер: %.1f МБ" % (os.path.getsize(TARGET) / 1048576),
           "  doc_index=%d vec_index=%d fts=%d" % (n_doc, n_vec, n_fts)]
    for k in sorted(rows):
        out.append("  meta %s = %s" % (k, rows[k]))
    return "\n".join(out)


def cmd_verify():
    """Повторное открытие + контрольные KNN-запросы (в т.ч. фильтр scope)."""
    if not os.path.exists(TARGET):
        return "FAIL: ais-search.db отсутствует"
    con = _open_target()
    meta = dict(con.execute("SELECT key, value FROM index_meta").fetchall())
    n_doc = con.execute("SELECT COUNT(*) FROM doc_index").fetchone()[0]
    n_vec = con.execute("SELECT COUNT(*) FROM vec_index").fetchone()[0]
    ch = corpus_hash(con)
    out = []
    ok = True
    exp_doc = int(meta.get("docs_total", -1))
    exp_vec = int(meta.get("vec_total", -1))
    if n_doc != exp_doc or n_vec != exp_vec:
        ok = False
        out.append("FAIL: счётчики разошлись с meta (doc %d/%d, vec %d/%d)"
                   % (n_doc, exp_doc, n_vec, exp_vec))
    else:
        out.append("OK: счётчики совпадают с meta (%d/%d)" % (n_doc, n_vec))
    if ch != meta.get("corpus_hash"):
        ok = False
        out.append("FAIL: corpus_hash изменился: %s != %s" % (ch, meta.get("corpus_hash")))
    else:
        out.append("OK: corpus_hash воспроизводится (%s...)" % ch[:16])

    # контрольный KNN + фильтр scope
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    from search_backend import search  # noqa: E402
    hits = search("w_sprw_all", scope="object", limit=5, mode="fts")
    found = any(h["name"] == "w_sprw_all" for h in hits)
    out.append("%s: FTS scope=object «w_sprw_all» → %d хитов, точное имя %s"
               % ("OK" if found else "WARN", len(hits), "найдено" if found else "не в топе"))
    hits2 = search("w_sprw_all", scope="object", limit=5, mode="hybrid")
    found2 = any(h["name"] == "w_sprw_all" for h in hits2)
    out.append("%s: hybrid scope=object → %d хитов, точное имя %s"
               % ("OK" if found2 else "WARN", len(hits2), "найдено" if found2 else "не в топе"))
    con.close()
    return ("\n".join(out) + ("\nVERIFY: PASS" if ok else "\nVERIFY: FAIL"))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("command", choices=["build", "status", "verify"])
    ap.add_argument("--full", action="store_true", help="полная пересборка с очисткой")
    ap.add_argument("--limit", type=int, default=0, help="ограничить число строк на источник (тест)")
    args = ap.parse_args()
    try:
        sys.stdout.reconfigure(encoding="utf-8")
    except Exception:
        pass
    if args.command == "build":
        txt = cmd_build(full=args.full, limit=args.limit)
    elif args.command == "status":
        txt = cmd_status()
    else:
        txt = cmd_verify()
    print(txt)
    out = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..",
                       "Prod", "tasks", _task_dir(), "Describe", "search_index_%s.txt" % args.command)
    # отчёт пишем в папку задачи, если она найдена
    try:
        with io.open(os.path.abspath(out), "w", encoding="utf-8") as f:
            f.write(txt + "\n")
    except OSError:
        pass


def _task_dir():
    tasks = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "tasks")
    cands = [d for d in os.listdir(tasks) if d.startswith("COD-SH3_")] if os.path.isdir(tasks) else []
    return sorted(cands)[-1] if cands else ""


if __name__ == "__main__":
    main()
