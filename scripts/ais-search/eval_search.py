# -*- coding: utf-8 -*-
"""
eval_search.py — ЦОД Ш3, фаза B: теневое сравнение трёх поисковых бэкендов.

Бэкенды:
  1) legacy KATALOG — catalog.db (doc_fts + doc_embedding vec0), адаптер legacy_katalog.py;
  2) legacy NEXT4   — next4.db (search_doc_fts + search_vec), функции next4_search.py;
  3) union          — ais-search.db (doc_index_fts + vec_index), search_backend.py.

Метрики по контрольному корпусу (eval\\queries.json): recall@10, MRR, латентность p50/p95.
Критерий (спека R6, план §9.7): recall@10 union ≥ baseline по каждой области; p95 ≤ 300 мс.

  python eval_search.py [--queries eval\\queries.json] [--limit 10]
"""
import argparse
import importlib.util
import io
import json
import os
import sqlite3
import statistics
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
TASK_DESCRIBE = None  # определяется в main

NEXT4_DB = r"C:\AIS\AI\Prod\NEXT\NEXT4\data\next4.db"
NEXT4_SEARCH = r"C:\AIS\AI\Prod\NEXT\NEXT4\Script\next4_search.py"

P95_LIMIT_MS = 300.0


def _uri(path):
    return "file:" + path.replace("\\", "/")


def _load_next4_search():
    spec = importlib.util.spec_from_file_location("next4_search", NEXT4_SEARCH)
    mod = importlib.util.module_from_spec(spec)
    sys.path.insert(0, os.path.dirname(NEXT4_SEARCH))
    spec.loader.exec_module(mod)
    return mod


def _key(h):
    return (h.get("src_db"), h.get("src_id"))


def metrics_for(top, relevant_keys, limit):
    rel = set(relevant_keys)
    got = [_key(h) for h in top[:limit]]
    hit = [k for k in got if k in rel]
    recall = (len(hit) / float(len(rel))) if rel else 0.0
    rr = 0.0
    for i, k in enumerate(got, 1):
        if k in rel:
            rr = 1.0 / i
            break
    return recall, rr


def pctl(values, p):
    if not values:
        return 0.0
    vs = sorted(values)
    k = max(0, min(len(vs) - 1, int(round((p / 100.0) * (len(vs) - 1)))))
    return vs[k]


def compute_verdict(areas, overall, p95_limit=P95_LIMIT_MS):
    """S6/S7: recall union < baseline по любой области ИЛИ p95 > лимита → FAIL.
    Вынесено из main, чтобы негативные сценарии проверялись тестом, а не чтением кода."""
    fails = []
    for a, m in areas.items():
        if m["recall_union"] + 1e-9 < m["recall_base"]:
            fails.append("область %s: recall union %.3f < baseline %.3f"
                         % (a, m["recall_union"], m["recall_base"]))
    if overall["p95_union_ms"] > p95_limit:
        fails.append("p95 union %.0f мс > %.0f мс" % (overall["p95_union_ms"], p95_limit))
    return fails, ("FAIL" if fails else "PASS")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--queries", default=os.path.join(HERE, "eval", "queries.json"))
    ap.add_argument("--limit", type=int, default=10)
    ap.add_argument("--out", default=None)
    args = ap.parse_args()
    try:
        sys.stdout.reconfigure(encoding="utf-8")
    except Exception:
        pass

    sys.path.insert(0, HERE)
    import legacy_katalog
    import search_backend
    n4 = _load_next4_search()

    with io.open(args.queries, "r", encoding="utf-8") as f:
        corpus = json.load(f)
    queries = corpus["queries"]

    # --- предзагрузка моделей и соединений (прогрев, вне замера) ---
    lk_con = legacy_katalog.open_db()
    union_con = search_backend.open_db()
    n4_con = sqlite3.connect(_uri(NEXT4_DB) + "?mode=ro", uri=True)
    legacy_katalog.search_fts(lk_con, "прогрев", 5)
    legacy_katalog.search_semantic(lk_con, "прогрев", 5)
    n4.search_fts(n4_con, "прогрев", 5)
    n4.search_semantic(n4_con, "прогрев", 5)
    search_backend.search_fts(union_con, "прогрев", 5)
    search_backend.search_semantic(union_con, "прогрев", 5)

    def run_katalog(q):
        hits = legacy_katalog.search(q, limit=args.limit, mode="hybrid", con=lk_con)
        # ключи Katalog: catalog.db = workspace, id = doc.id — приводим к union-виду
        for h in hits:
            h["src_db"] = "workspace"
            h["src_id"] = h["id"]
        return hits

    def run_next4(q):
        f = n4.search_fts(n4_con, q, args.limit * 2)
        s = n4.search_semantic(n4_con, q, args.limit * 2)
        # ключи next4: src_db=domain, src_id=search_doc.id — приводим к union-виду
        for h in f + s:
            h["src_db"] = "domain"
            h["src_id"] = h["id"]
        return n4.rrf(f, s)[:args.limit]

    def run_union(q, scope):
        return search_backend.search(q, scope=scope, limit=args.limit,
                                     mode="hybrid", con=union_con)

    rows = []
    for q in queries:
        text, area, scope = q["query"], q["area"], q["scope"]
        rel = [(e["src_db"], e["src_id"]) for e in q["expect"]]
        rec = {"id": q["id"], "area": area, "scope": scope, "query": text}

        # legacy baseline по области
        if area == "docs":
            t0 = time.perf_counter()
            base = run_katalog(text)
            rec["t_base_ms"] = (time.perf_counter() - t0) * 1000
            base_kind = "katalog"
            t0 = time.perf_counter()
            uni = run_union(text, scope)
            rec["t_union_ms"] = (time.perf_counter() - t0) * 1000
            rec["base_keys"] = [_key(h) for h in base]
            rec["union_keys"] = [_key(h) for h in uni]
        else:
            t0 = time.perf_counter()
            base = run_next4(text)
            rec["t_base_ms"] = (time.perf_counter() - t0) * 1000
            base_kind = "next4"
            t0 = time.perf_counter()
            uni = run_union(text, scope)
            rec["t_union_ms"] = (time.perf_counter() - t0) * 1000
            rec["base_keys"] = [_key(h) for h in base]
            rec["union_keys"] = [_key(h) for h in uni]

        rec["backend"] = base_kind
        rb, rrb = metrics_for([{"src_db": k[0], "src_id": k[1]} for k in rec["base_keys"]],
                              rel, args.limit)
        ru, rru = metrics_for([{"src_db": k[0], "src_id": k[1]} for k in rec["union_keys"]],
                              rel, args.limit)
        rec["recall_base"], rec["mrr_base"] = rb, rrb
        rec["recall_union"], rec["mrr_union"] = ru, rru
        rows.append(rec)

    lk_con.close()
    union_con.close()
    n4_con.close()

    # --- агрегаты ---
    def agg(sel):
        rs = [r["recall_base"] for r in rows if sel(r)]
        ru = [r["recall_union"] for r in rows if sel(r)]
        ms = [r["mrr_base"] for r in rows if sel(r)]
        mu = [r["mrr_union"] for r in rows if sel(r)]
        tb = [r["t_base_ms"] for r in rows if sel(r)]
        tu = [r["t_union_ms"] for r in rows if sel(r)]
        if not rs:
            return None
        return {"n": len(rs),
                "recall_base": statistics.mean(rs), "recall_union": statistics.mean(ru),
                "mrr_base": statistics.mean(ms), "mrr_union": statistics.mean(mu),
                "p50_base_ms": pctl(tb, 50), "p95_base_ms": pctl(tb, 95),
                "p50_union_ms": pctl(tu, 50), "p95_union_ms": pctl(tu, 95)}

    areas = {}
    for a in sorted({r["area"] for r in rows}):
        areas[a] = agg(lambda r, a=a: r["area"] == a)
    scopes = {}
    for s in sorted({r["scope"] for r in rows}):
        scopes[s] = agg(lambda r, s=s: r["scope"] == s)
    overall = agg(lambda r: True)

    # --- вердикт ---
    fails, _ = compute_verdict(areas, overall)

    regress = [r for r in rows if r["recall_union"] + 1e-9 < r["recall_base"]]
    improvements = [r for r in rows if r["recall_union"] > r["recall_base"] + 1e-9]

    report = {"generated_at": time.strftime("%Y-%m-%d %H:%M:%S"),
              "queries": len(rows), "limit": args.limit,
              "areas": areas, "scopes": scopes, "overall": overall,
              "verdict": "FAIL" if fails else "PASS", "fails": fails,
              "regression_queries": [r["id"] for r in regress],
              "improved_queries": [r["id"] for r in improvements],
              "rows": rows}

    out_json = args.out or os.path.join(HERE, "eval", "report.json")
    out_dir = os.path.dirname(os.path.abspath(out_json))
    if not os.path.isdir(out_dir):
        os.makedirs(out_dir, exist_ok=True)
    with io.open(out_json, "w", encoding="utf-8") as f:
        json.dump(report, f, ensure_ascii=False, indent=1)

    # --- человекочитаемый отчёт ---
    L = []
    L.append("# ЦОД Ш3 — фаза B: теневое сравнение поисковых индексов")
    L.append("")
    L.append("Дата: %s. Запросов: %d. top-%d. Контрольный корпус: `%s`"
             % (report["generated_at"], len(rows), args.limit, os.path.abspath(args.queries)))
    L.append("")
    L.append("## Итог: **%s**" % report["verdict"])
    if fails:
        for x in fails:
            L.append("- %s" % x)
    else:
        L.append("- recall@10 union не ниже baseline ни по одной области; p95 в норме."
                 if overall["p95_union_ms"] <= P95_LIMIT_MS else "")
    L.append("")
    L.append("## По областям (критерий R6)")
    L.append("")
    L.append("| Область | N | recall@10 baseline | recall@10 union | MRR baseline | MRR union | p50 base, мс | p95 base, мс | p50 union, мс | p95 union, мс |")
    L.append("|---|---|---|---|---|---|---|---|---|---|")
    for a, m in areas.items():
        L.append("| %s | %d | %.3f | **%.3f** | %.3f | %.3f | %.0f | %.0f | %.0f | %.0f |"
                 % (a, m["n"], m["recall_base"], m["recall_union"],
                    m["mrr_base"], m["mrr_union"],
                    m["p50_base_ms"], m["p95_base_ms"],
                    m["p50_union_ms"], m["p95_union_ms"]))
    L.append("")
    L.append("## По scope (union)")
    L.append("")
    L.append("| Scope | N | recall@10 baseline | recall@10 union | MRR union | p95 union, мс |")
    L.append("|---|---|---|---|---|---|")
    for s, m in scopes.items():
        L.append("| %s | %d | %.3f | %.3f | %.3f | %.0f |"
                 % (s, m["n"], m["recall_base"], m["recall_union"], m["mrr_union"], m["p95_union_ms"]))
    L.append("")
    m = overall
    L.append("## Всего")
    L.append("")
    L.append("recall@10: baseline %.3f → union **%.3f**; MRR: %.3f → %.3f; "
             "p95: baseline %.0f мс → union %.0f мс (лимит %.0f мс)"
             % (m["recall_base"], m["recall_union"], m["mrr_base"], m["mrr_union"],
                m["p95_base_ms"], m["p95_union_ms"], P95_LIMIT_MS))
    L.append("")
    if regress:
        L.append("## Регрессии (union пропустил то, что нашёл baseline) — %d" % len(regress))
        L.append("")
        L.append("| ID | Область/scope | Запрос | recall base | recall union |")
        L.append("|---|---|---|---|---|")
        for r in regress[:30]:
            L.append("| %s | %s/%s | %s | %.2f | %.2f |"
                     % (r["id"], r["area"], r["scope"], r["query"][:60],
                        r["recall_base"], r["recall_union"]))
        L.append("")
    if improvements:
        L.append("## Улучшения union (нашёл сверх baseline) — %d" % len(improvements))
        L.append("")
        for r in improvements[:15]:
            L.append("- %s [%s/%s] %s: %.2f → %.2f"
                     % (r["id"], r["area"], r["scope"], r["query"][:60],
                        r["recall_base"], r["recall_union"]))
    L.append("")
    L.append("Полный JSON: `%s`" % os.path.abspath(out_json))

    md_path = os.path.join(out_dir, "отчёт_фаза_B.md")
    with io.open(md_path, "w", encoding="utf-8") as f:
        f.write("\n".join(L) + "\n")
    print("\n".join(L[:40]))
    print("\nOK -> %s" % os.path.abspath(md_path))
    sys.exit(0 if not fails else 2)


if __name__ == "__main__":
    main()
