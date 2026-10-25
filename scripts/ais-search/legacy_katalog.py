# -*- coding: utf-8 -*-
r"""
legacy_katalog.py — ЦОД Ш3, фаза B: read-only адаптер legacy-поиска KATALOG
(baseline «до»). Воспроизводит КАНАЛЬНЫЙ путь поиска catalog.db по коду
Katalog.Core\Db.cs (Search/FtsAttempts/QueryDocs/SearchSemantic, проверено 18.10.2026):

  - FTS-попытки в порядке: prefAnd → prefOr → exactOr → (exactAnd); первый давший
    находки используется; bm25 (меньше = лучше), фильтр is_current/is_noise/is_archived;
  - семантика: vec0 KNN (embedding MATCH, k=limit*4) + JOIN по doc с тем же фильтром;
  - гибрид у Katalog.Cli отсутствует как канал (FTS и семантика — отдельные режимы),
    поэтому baseline гибрида считается RRF по обеим выдачам (та же формула, что в
    next4_search.py) — честное сравнение «лучшего из двух legacy».

Каталог НЕ изменяется: соединение только mode=ro.
"""
import os
import re
import sqlite3
import sys

CATALOG = r"C:\AIS\AI\Prod\services\Katalog\data\catalog.db"
MODEL_DIR = r"C:\AIS\AI\Prod\services\Katalog\data\models\paraphrase-multilingual-MiniLM-L12-v2"
MODEL_ONNX = os.path.join(MODEL_DIR, "onnx", "model_int8.onnx")
MODEL_TOK = os.path.join(MODEL_DIR, "tokenizer.json")
MAX_TOKENS = 128

_EMB = {"sess": None, "tok": None}


def _uri(path):
    return "file:" + path.replace("\\", "/")


def open_db():
    con = sqlite3.connect(_uri(CATALOG) + "?mode=ro", uri=True)
    con.enable_load_extension(True)
    import sqlite_vec
    sqlite_vec.load(con)
    con.enable_load_extension(False)
    return con


# ---------------- FtsAttempts — точная копия Db.cs (1433-1465) ----------------
def fts_attempts(query):
    words = []
    cur = []
    for ch in query or "":
        if ch.isalnum():
            cur.append(ch)
        elif cur:
            words.append("".join(cur))
            cur = []
    if cur:
        words.append("".join(cur))
    words = [w for w in words if len(w) >= 2]
    if not words:
        return []

    def exact(w):
        return '"%s"' % w

    def prefixed(w):
        if len(w) < 4:
            return exact(w)
        cut = 3 if len(w) >= 6 else 1
        if len(w) - cut < 3:
            return exact(w)
        return exact(w[:len(w) - cut]) + "*"

    pref_and = " AND ".join(prefixed(w) for w in words)
    pref_or = " OR ".join(prefixed(w) for w in words)
    exact_or = " OR ".join(exact(w) for w in words)
    exact_and = " AND ".join(exact(w) for w in words)
    attempts = [pref_and, pref_or, exact_or]
    if pref_and != exact_and:
        attempts.append(exact_and)
    # DISTINCT по порядку
    out = []
    for a in attempts:
        if a not in out:
            out.append(a)
    return out


_FILTER = "d.is_current = 1 AND d.is_noise = 0 AND d.is_archived = 0"


def search_fts(con, query, limit=20):
    """QueryDocs из Db.cs: bm25, snippet, фильтр актуальности."""
    cur = con.cursor()
    for expr in fts_attempts(query):
        try:
            cur.execute("""SELECT d.id, coalesce(d.name,''), coalesce(d.title,''),
                                  coalesce(d.full_path,''), f.snip, f.sc
                             FROM (SELECT rowid AS rid,
                                          snippet(doc_fts, 2, '«', '»', '…', 16) AS snip,
                                          bm25(doc_fts) AS sc
                                     FROM doc_fts WHERE doc_fts MATCH ?) f
                             JOIN doc d ON d.id = f.rid
                            WHERE %s
                            ORDER BY f.sc LIMIT ?""" % _FILTER, (expr, limit))
            rows = cur.fetchall()
        except sqlite3.OperationalError:
            continue
        if rows:
            return [{"id": r[0], "scope": "docs", "name": r[1], "title": r[2],
                     "path": r[3], "snippet": r[4] or r[2], "score": -float(r[5])}
                    for r in rows]
    return []


def _load_embedder():
    if _EMB["sess"] is not None:
        return True
    try:
        import numpy as np
        import onnxruntime as ort
        import tokenizers
    except Exception:
        return False
    if not (os.path.exists(MODEL_ONNX) and os.path.exists(MODEL_TOK)):
        return False
    _EMB["tok"] = tokenizers.Tokenizer.from_file(MODEL_TOK)
    so = ort.SessionOptions()
    so.intra_op_num_threads = 2
    _EMB["sess"] = ort.InferenceSession(MODEL_ONNX, so, providers=["CPUExecutionProvider"])
    return True


def embed_text(text):
    import numpy as np
    tok = _EMB["tok"]
    sess = _EMB["sess"]
    names = {i.name for i in sess.get_inputs()}
    enc = tok.encode(text or " ")
    ids = enc.ids[:MAX_TOKENS] or [0]
    arr = np.array([ids], dtype=np.int64)
    feed = {"input_ids": arr, "attention_mask": np.ones_like(arr)}
    if "token_type_ids" in names:
        feed["token_type_ids"] = np.zeros_like(arr)
    h = sess.run(None, feed)[0][0]
    v = h.mean(axis=0)
    nrm = np.linalg.norm(v)
    if nrm:
        v = v / nrm
    return v.astype(np.float32)


def search_semantic(con, query, limit=20):
    """SearchSemantic из Db.cs: KNN k=limit*4 + JOIN doc с фильтром."""
    import json
    if not _load_embedder():
        return []
    qv = embed_text(query)
    vjson = json.dumps(qv.tolist())
    k = limit * 4
    cur = con.cursor()
    try:
        cur.execute("""SELECT d.id, coalesce(d.name,''), coalesce(d.title,''),
                              coalesce(d.full_path,''), coalesce(d.description,''), f.dist
                         FROM (SELECT doc_id AS rid, distance AS dist
                                 FROM doc_embedding
                                WHERE embedding MATCH ? AND k = ?) f
                         JOIN doc d ON d.id = f.rid
                        WHERE %s
                        ORDER BY f.dist LIMIT ?""" % _FILTER, (vjson, k))
        rows = cur.fetchall()
    except sqlite3.Error:
        return []
    out = []
    for r in rows[:limit]:
        title = r[2] or r[1]
        out.append({"id": r[0], "scope": "docs", "name": r[1], "title": title,
                    "path": r[3], "snippet": (r[4] or "")[:200], "score": 1.0 - float(r[5])})
    return out


def rrf(fts_hits, sem_hits, k=60):
    score, meta = {}, {}
    for rank, h in enumerate(fts_hits):
        score[h["id"]] = score.get(h["id"], 0) + 1.0 / (k + rank + 1)
        meta[h["id"]] = h
    for rank, h in enumerate(sem_hits):
        score[h["id"]] = score.get(h["id"], 0) + 1.0 / (k + rank + 1)
        meta.setdefault(h["id"], h)
    ordered = sorted(score.items(), key=lambda kv: -kv[1])
    return [dict(meta[i], score=s) for i, s in ordered]


def search(query, limit=20, mode="hybrid", con=None):
    own = con is None
    if own:
        con = open_db()
    try:
        if mode == "fts":
            return search_fts(con, query, limit)
        if mode == "semantic":
            return search_semantic(con, query, limit)
        f = search_fts(con, query, limit * 2)
        s = search_semantic(con, query, limit * 2)
        return rrf(f, s)[:limit]
    finally:
        if own:
            con.close()


if __name__ == "__main__":
    try:
        sys.stdout.reconfigure(encoding="utf-8")
    except Exception:
        pass
    q = " ".join(sys.argv[1:]) or "data-center-plan"
    for i, h in enumerate(search(q, limit=10), 1):
        print("%2d. [%s] %s  score=%.4f" % (i, h["scope"], h["name"] or h["title"], h["score"]))
        print("    %s" % (h["snippet"] or "")[:160])
