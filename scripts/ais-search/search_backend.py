# -*- coding: utf-8 -*-
r"""
search_backend.py — ЦОД Ш3: единый поиск по ais-search.db (фаза B, только чтение).

Гибрид: FTS5 (bm25) + KNN (косинус, vec0) через RRF (k=60) — та же схема, что в
next4_search.py (гарантирует сопоставимость с legacy NEXT4). Фильтр по scope.

Форма результата наследует legacy: {id, scope, src_db, src_id, name, title, path, snippet, score}.

Флаг отката (R7): C:\AIS\AI\Prod\config\search_backend.json = {"backend": "legacy" | "union"};
отсутствие файла или ошибка чтения = legacy. В фазах A/B потребители НЕ переключаются —
search_auto() существует для проверки S8 (смена флага = единственное действие переключения).
"""
import io
import json
import os
import re
import sqlite3
import sys

TARGET = r"C:\AIS\data\search\ais-search.db"
CONFIG_FLAG = r"C:\AIS\AI\Prod\config\search_backend.json"
MODEL_DIR = r"C:\AIS\AI\Prod\services\Katalog\data\models\paraphrase-multilingual-MiniLM-L12-v2"
MODEL_ONNX = os.path.join(MODEL_DIR, "onnx", "model_int8.onnx")
MODEL_TOK = os.path.join(MODEL_DIR, "tokenizer.json")
DIM = 384
MAX_TOKENS = 128

_RRF_K = 60


def _uri(path):
    return "file:" + path.replace("\\", "/")


def open_db():
    con = sqlite3.connect(_uri(TARGET) + "?mode=ro", uri=True)
    con.enable_load_extension(True)
    import sqlite_vec
    sqlite_vec.load(con)
    con.enable_load_extension(False)
    return con


# ------------------------------------------------------------------ запрос
def _tokenize(query):
    return [w for w in re.findall(r"[0-9A-Za-zА-Яа-яЁё_]+", query or "") if len(w) >= 2]


def fts_attempts(query):
    """Те же варианты, что в next4_search._fts_variants (exact AND → pref AND)."""
    words = _tokenize(query)
    if not words:
        return []
    exact_and = " AND ".join('"%s"' % w for w in words)

    def pref(w):
        return (w + "*") if len(w) < 4 else (w[:-3] + "*")

    pref_and = " AND ".join(pref(w) for w in words)
    out = [exact_and]
    if pref_and != exact_and:
        out.append(pref_and)
    return out


def search_fts(con, query, limit, scope=None):
    cur = con.cursor()
    for q in fts_attempts(query):
        try:
            if scope:
                cur.execute("""SELECT f.rowid, bm25(doc_index_fts) AS sc,
                                  snippet(doc_index_fts, 2, '«', '»', '…', 16)
                             FROM doc_index_fts f
                             JOIN doc_index d ON d.id = f.rowid
                            WHERE doc_index_fts MATCH ? AND d.scope = ?
                            ORDER BY sc LIMIT ?""", (q, scope, limit))
            else:
                cur.execute("""SELECT f.rowid, bm25(doc_index_fts) AS sc,
                                  snippet(doc_index_fts, 2, '«', '»', '…', 16)
                             FROM doc_index_fts f
                            WHERE doc_index_fts MATCH ?
                            ORDER BY sc LIMIT ?""", (q, limit))
            rows = cur.fetchall()
        except sqlite3.OperationalError:
            continue
        if rows:
            return _hydrate(con, [(r[0], -r[1], r[2]) for r in rows])
    return []


def _hydrate(con, items):
    """items: [(id, score, snippet)] → полные записи."""
    out = []
    cur = con.cursor()
    for did, sc, snip in items:
        cur.execute("""SELECT scope, src_db, src_id, name, title, path,
                              substr(body,1,240) FROM doc_index WHERE id=?""", (did,))
        m = cur.fetchone()
        if not m:
            continue
        out.append({"id": did, "scope": m[0], "src_db": m[1], "src_id": m[2],
                    "name": m[3], "title": m[4], "path": m[5],
                    "snippet": snip or m[6], "score": float(sc)})
    return out


# ------------------------------------------------------------------ embeddings
_EMB = {"sess": None, "tok": None, "np": None}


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
    _EMB["np"] = np
    _EMB["tok"] = tokenizers.Tokenizer.from_file(MODEL_TOK)
    so = ort.SessionOptions()
    so.intra_op_num_threads = 2
    _EMB["sess"] = ort.InferenceSession(MODEL_ONNX, so, providers=["CPUExecutionProvider"])
    return True


def embed_text(text):
    """Один вектор запроса — тот же пайплайн, что в next4_search.embed_texts."""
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
    res = sess.run(None, feed)
    h = res[0][0]
    v = h.mean(axis=0)
    nrm = np.linalg.norm(v)
    if nrm:
        v = v / nrm
    return v.astype(np.float32)


def search_semantic(con, query, limit, scope=None):
    if not _load_embedder():
        return []
    if not _embedder_matches_index(con):
        return []
    qv = embed_text(query)
    import json
    vjson = json.dumps(qv.tolist())
    cur = con.cursor()
    k = limit * 4 if scope else limit
    try:
        if scope:
            cur.execute("""SELECT id, distance FROM vec_index
                            WHERE embedding MATCH ? AND k = ? AND scope = ?""",
                        (vjson, k, scope))
        else:
            cur.execute("""SELECT id, distance FROM vec_index
                            WHERE embedding MATCH ? AND k = ?""", (vjson, k))
        rows = cur.fetchall()
    except sqlite3.Error:
        return []
    if scope and len(rows) > limit:
        rows = rows[:limit]
    return _hydrate(con, [(r[0], 1.0 - float(r[1]), None) for r in rows])


def _embedder_matches_index(con):
    """Сверяем имя модели индекса с загружаемой — векторы другого пространства недопустимы."""
    try:
        row = con.execute("SELECT value FROM index_meta WHERE key='model'").fetchone()
    except sqlite3.Error:
        return True
    return (row is None) or (row[0] == os.path.basename(MODEL_DIR))


# ------------------------------------------------------------------ RRF + публичный API
def _norm(s):
    return re.sub(r"\s+", " ", (s or "").strip()).lower()


def exact_name_boost(hits, query):
    """S4: запрос, совпадающий с именем документа (полным или без расширения),
    поднимается на вершину FTS-канала до RRF. Срабатывает только при строгом
    равенстве — случайный запрос буст не получает."""
    q = _norm(query)
    if not q or not hits:
        return hits
    for i, h in enumerate(hits):
        nm = _norm(h.get("name"))
        if not nm:
            continue
        base = nm.rsplit(".", 1)[0] if "." in nm else nm
        if nm == q or base == q:
            if i:
                hits = [hits[i]] + hits[:i] + hits[i + 1:]
            break
    return hits


def rrf(fts_hits, sem_hits, k=_RRF_K):
    score, meta = {}, {}
    for rank, h in enumerate(fts_hits):
        score[h["id"]] = score.get(h["id"], 0) + 1.0 / (k + rank + 1)
        meta[h["id"]] = h
    for rank, h in enumerate(sem_hits):
        score[h["id"]] = score.get(h["id"], 0) + 1.0 / (k + rank + 1)
        meta.setdefault(h["id"], h)
    ordered = sorted(score.items(), key=lambda kv: -kv[1])
    return [dict(meta[i], score=s) for i, s in ordered]


def search(query, scope=None, limit=20, mode="hybrid", con=None):
    """Публичный поиск. mode: hybrid | fts | semantic. scope: None = все области."""
    # Нормализуем scope: 'all' -> None (нет фильтра)
    if scope == "all":
        scope = None
    own = con is None
    if own:
        con = open_db()
    try:
        if mode == "fts":
            return search_fts(con, query, limit, scope)
        if mode == "semantic":
            return search_semantic(con, query, limit, scope)
        f = exact_name_boost(search_fts(con, query, limit * 2, scope), query)
        s = search_semantic(con, query, limit * 2, scope)
        return rrf(f, s)[:limit]
    finally:
        if own:
            con.close()


def stats():
    con = open_db()
    try:
        meta = dict(con.execute("SELECT key, value FROM index_meta").fetchall())
        n_doc = con.execute("SELECT COUNT(*) FROM doc_index").fetchone()[0]
        n_vec = con.execute("SELECT COUNT(*) FROM vec_index").fetchone()[0]
        return {"meta": meta, "doc_index": n_doc, "vec_index": n_vec}
    finally:
        con.close()


# ------------------------------------------------------------------ R7: флаг отката
def current_backend():
    """Читает флаг search_backend.json. Нет файла / битый JSON / иное значение = legacy."""
    try:
        with io.open(CONFIG_FLAG, "r", encoding="utf-8") as f:
            val = (json.load(f).get("backend") or "").strip().lower()
        return "union" if val == "union" else "legacy"
    except Exception:
        return "legacy"


def search_auto(query, scope=None, limit=20, mode="hybrid"):
    """Маршрутизация по флагу R7: legacy → catalog.db (docs) / next4.db (domain); union → ais-search.db.
    Смена флага в search_backend.json — единственное действие переключения (без пересборки)."""
    if current_backend() == "union":
        return search(query, scope=scope, limit=limit, mode=mode)
    if scope == "docs":
        import legacy_katalog as lk
        con = lk.open_db()
        try:
            hits = lk.search(query, limit=limit, mode=mode, con=con)
        finally:
            con.close()
        for h in hits:  # единая форма результата (R4): Katalog = workspace
            h.setdefault("src_db", "workspace")
            h.setdefault("src_id", h.get("id"))
        return hits
    import importlib.util
    n4_path = r"C:\AIS\AI\Prod\NEXT\NEXT4\Script\next4_search.py"
    if "next4_search" not in sys.modules:
        spec = importlib.util.spec_from_file_location("next4_search", n4_path)
        mod = importlib.util.module_from_spec(spec)
        sys.path.insert(0, os.path.dirname(n4_path))
        spec.loader.exec_module(mod)
        sys.modules["next4_search"] = mod
    n4 = sys.modules["next4_search"]
    con = sqlite3.connect(_uri(r"C:\AIS\AI\Prod\NEXT\NEXT4\data\next4.db") + "?mode=ro", uri=True)
    try:
        f = n4.search_fts(con, query, limit * 2)
        s = n4.search_semantic(con, query, limit * 2)
        for h in f + s:
            h["src_db"] = "domain"
            h["src_id"] = h["id"]
        return n4.rrf(f, s)[:limit]
    finally:
        con.close()


if __name__ == "__main__":
    try:
        sys.stdout.reconfigure(encoding="utf-8")
    except Exception:
        pass
    if len(sys.argv) > 1 and sys.argv[1] == "--backend":
        # S8: показать текущий режим и что произойдёт при запросе
        print("флаг: %s" % CONFIG_FLAG)
        print("backend = %s" % current_backend())
        sys.exit(0)
    q = " ".join(sys.argv[1:]) or "w_sprw_all"
    for h in search(q, limit=10):
        print("%2d. [%s/%s:%s] %s  score=%.4f" % (
            0, h["scope"], h["src_db"], h["src_id"], h["name"] or h["title"], h["score"]))
        print("    %s" % (h["snippet"] or "")[:160])
