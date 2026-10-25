# -*- coding: utf-8 -*-
"""
stage2_audit.py - аудит плана этапа 2 AIS-CLEANUP-1 перед гейтом владельца.

Строит план R03/R05/R11/R13 через cleaner.py (та же логика, что в apply),
разбивает по верхним каталогам и печатает, где именно лежит каждая масса.
Дополнительно - статистика дерева C:\\AIS\\AI\\AIS (отдельное дерево со своим
.git, НЕ защищённое allowlist).

Только чтение: файловую систему не меняет, index.db открывает на чтение
(впрок WAL - возможна кратковременная блокировка writer'ом scan).
"""
import os
import sys

BASE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, BASE)
import cleaner  # noqa: E402

RULE_IDS = ["R03", "R05", "R11", "R13"]
GROUP_DEPTH = {"R03": 4, "R05": 4, "R11": 2, "R13": 2}


def group_by(rid, items, depth):
    groups = {}
    for path, size, _mt in items:
        rel = os.path.relpath(path, cleaner.ROOT)
        parts = rel.split(os.sep)
        key = os.sep.join(parts[:depth]) if len(parts) > depth else rel
        g = groups.setdefault(key, [0, 0])
        g[0] += 1
        g[1] += size
    return sorted(groups.items(), key=lambda kv: -kv[1][0])


def walk_tree_stats(root):
    """Статистика дерева (без .git): файлов, .log, объём, разбивка по верхним каталогам."""
    stats = {"files": 0, "logs": 0, "bytes": 0, "logs_bytes": 0}
    tops = {}
    for dp, dns, fns in os.walk(root, topdown=True, onerror=None):
        dns[:] = [d for d in dns if d != ".git"]
        for fn in fns:
            full = os.path.join(dp, fn)
            try:
                sz = os.path.getsize(full)
            except OSError:
                sz = 0
            stats["files"] += 1
            stats["bytes"] += sz
            is_log = os.path.splitext(fn)[1].lower() == ".log"
            if is_log:
                stats["logs"] += 1
                stats["logs_bytes"] += sz
            top = os.path.relpath(dp, root).split(os.sep)[0]
            g = tops.setdefault(top, [0, 0, 0])
            g[0] += 1
            g[2] += sz
            if is_log:
                g[1] += 1
    return stats, tops


def main():
    out = []
    w = out.append
    w("АУДИТ ПЛАНА ЭТАПА 2 (только чтение)")
    w("")

    plan, skipped = cleaner.build_plan(RULE_IDS)
    plan, gone = cleaner.drop_missing(plan)
    # Политика keep_per_dir (R05: 5 последних логов) уже применена внутри
    # build_plan -> apply_keep_per_dir, отдельный вызов не нужен.

    w("Пропущено (allowlist/deny): %d, устаревших записей индекса: %d" % (skipped, gone))
    w("")
    for rid in RULE_IDS:
        items = plan[rid]
        total = sum(s for _, s, _ in items)
        w("=" * 100)
        w("%s %s: %d элементов / %.1f МБ" % (rid, cleaner.RULES[rid]["name"],
                                             len(items), total / 1048576.0))
        depth = GROUP_DEPTH[rid]
        for key, (cnt, sz) in group_by(rid, items, depth)[:25]:
            w("  %8d %12.1f МБ  %s" % (cnt, sz / 1048576.0, key))
        if len(items) > 25:
            w("  ... и ещё групп: %d" % max(0, len(group_by(rid, items, depth)) - 25))
        w("")

    # R03: разбивка obj vs bin/dist (в bin/dist лежат рабочие .exe - гейт владельца)
    r03 = plan["R03"]
    kinds = {"obj": [0, 0], "bin": [0, 0], "dist": [0, 0], "dist_new": [0, 0]}
    for path, size, _mt in r03:
        comp = [x for x in os.path.relpath(path, cleaner.ROOT).split(os.sep)]
        k = None
        for name in ("dist_new", "dist", "bin", "obj"):
            if name in [c.lower() for c in comp]:
                k = name
                break
        if k:
            kinds[k][0] += 1
            kinds[k][1] += size
    w("=" * 100)
    w("R03 по типу каталога:")
    for k, (cnt, sz) in kinds.items():
        w("  %-9s %8d %12.1f МБ" % (k, cnt, sz / 1048576.0))
    w("")
    w("R03: группы, содержащие bin/dist (рабочие .exe), по убыванию файлов:")
    bin_groups = []
    for key, (cnt, sz) in group_by("R03", r03, 4):
        low = key.lower()
        if "\\bin" in low or "\\dist" in low:
            bin_groups.append((key, cnt, sz))
    for key, cnt, sz in bin_groups[:40]:
        w("  %8d %12.1f МБ  %s" % (cnt, sz / 1048576.0, key))
    if len(bin_groups) > 40:
        w("  ... и ещё bin/dist-групп: %d" % (len(bin_groups) - 40))
    w("")

    # R05: самые крупные логи
    w("=" * 100)
    w("R05: 20 крупнейших логов:")
    for path, size, _mt in sorted(plan["R05"], key=lambda x: -x[1])[:20]:
        w("  %12.1f МБ  %s" % (size / 1048576.0, path))
    w("")

    ais = os.path.join(cleaner.ROOT, "AIS")
    if os.path.isdir(ais):
        stats, tops = walk_tree_stats(ais)
        w("=" * 100)
        w("Дерево C:\\AIS\\AIS (БЕЗ .git, НЕ в allowlist):")
        w("  файлов %d, объём %.1f МБ, из них .log: %d / %.1f МБ"
          % (stats["files"], stats["bytes"] / 1048576.0,
             stats["logs"], stats["logs_bytes"] / 1048576.0))
        for top, (cnt, lg, sz) in sorted(tops.items(), key=lambda kv: -kv[1][0]):
            w("  %-14s файлов %7d, .log %6d, %10.1f МБ" % (top, cnt, lg, sz / 1048576.0))
        w("")

    dst = os.path.join(cleaner.LOG_DIR, "stage2-audit.txt")
    with open(dst, "w", encoding="utf-8") as f:
        f.write("\n".join(out) + "\n")
    print("written:", dst)


if __name__ == "__main__":
    main()
