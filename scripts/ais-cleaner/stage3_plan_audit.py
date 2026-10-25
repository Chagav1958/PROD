# -*- coding: utf-8 -*-
"""Аудит плана этапа 3: разбивка R08 по зонам + рискованные пути.

Воспроизводит путь cmd_plan (build_plan -> drop_missing -> apply_keep_newest)
и группирует результат по зонам under-шаблонов R08. Показывает, что уедет
и что останется (keep-3), отдельно выделяет опасные (активные) файлы.
"""
import os
import sys
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import cleaner  # noqa: E402

RIDS = ["R08", "R06", "R07"]
UNDER = [u.lower() for u in cleaner.RULES["R08"]["under"]]

# Активные/защищённые по регламенту места внутри зон R08 (для отчёта).
RISK_PREFIXES = [
    ("prod\\archives\\av-monitor", "АКТИВНЫЙ монитор KES (pid/spawn/state/dossier)", ""),
    ("prod\\archives\\json-guard", "регламент json-guard хранит 20 копий", ""),
    ("sybooks\\safety", "рабочие файлы монитора SyBooks (py/bat/jsonl)", "\\backups\\"),
]


def zone_of(path):
    low = path.lower()
    for u in UNDER:
        i = low.find(u)
        if i >= 0:
            return path[:i + len(u)]
    return "?"


def mb(n):
    return n / 1048576.0


def main():
    plan_raw, skipped = cleaner.build_plan(RIDS)
    plan_raw, gone = cleaner.drop_missing(plan_raw)
    plan_final = cleaner.apply_keep_newest({r: list(v) for r, v in plan_raw.items()})

    lines = []
    lines.append("АУДИТ ПЛАНА ЭТАПА 3 (dry-run, до apply)")
    lines.append("Пропущено (allowlist/deny): %d; gone (нет на диске): %d" % (skipped, gone))
    lines.append("")

    # ---- R08 по зонам
    zones = {}
    for path, size, mt in plan_raw["R08"]:
        z = zones.setdefault(zone_of(path), {"raw": [], "move": []})
        z["raw"].append((path, size, mt))
    move_set = set(p for p, _s, _mt in plan_final["R08"])
    for z in zones.values():
        z["move"] = [e for e in z["raw"] if e[0] in move_set]

    tf = tb = 0
    for zone in sorted(zones):
        z = zones[zone]
        keepn = len(z["raw"]) - len(z["move"])
        lines.append("ZONE %s" % zone)
        lines.append("   кандидатов: %d; к ПЕРЕНОСУ: %d файлов / %.1f МБ; остаётся (keep-3): %d"
                     % (len(z["raw"]), len(z["move"]), mb(sum(s for _, s, _ in z["move"])), keepn))
        # риски
        lowz = zone.lower()
        for pref, why, excl in RISK_PREFIXES:
            if lowz.endswith(pref) or pref in lowz:
                risky = [e for e in z["move"]
                         if pref in e[0].lower() and excl not in e[0].lower()]
                if risky:
                    lines.append("   !! РИСК (%s): %d файлов, например:" % (why, len(risky)))
                    for p, s, mt in risky[:12]:
                        lines.append("        %s  %.1fКБ  %s" % (p, s / 1024.0,
                                     time.strftime("%Y-%m-%d", time.localtime(mt))))
                    if len(risky) > 12:
                        lines.append("        ... и ещё %d" % (len(risky) - 12))
        for p, s, mt in z["move"][:5]:
            lines.append("      - %s  %.1fКБ  %s" % (p, s / 1024.0,
                         time.strftime("%Y-%m-%d", time.localtime(mt))))
        if len(z["move"]) > 5:
            lines.append("      ... и ещё %d" % (len(z["move"]) - 5))
        tf += len(z["move"]); tb += sum(s for _, s, _ in z["move"])
        lines.append("")
    lines.append("ИТОГО R08 к переносу: %d файлов / %.1f МБ" % (tf, mb(tb)))
    lines.append("")

    # ---- R06/R07
    for rid in ("R06", "R07"):
        n = len(plan_final[rid])
        lines.append("%s: кандидатов %d" % (rid, n))
    lines.append("")

    # ---- R11 (после фикса under-бага — включится)
    p11_raw, _ = cleaner.build_plan(["R11"])
    p11_raw, _ = cleaner.drop_missing(p11_raw)
    p11 = cleaner.apply_keep_newest({"R11": p11_raw["R11"]})["R11"]
    lines.append("ПОБОЧНЫЙ ЭФФЕКТ ФИКСА: R11 (temp-runs, min_age 30) теперь матчится:")
    lines.append("   R11 к переносу: %d файлов / %.1f МБ" % (len(p11), mb(sum(s for _, s, _ in p11))))
    for p, s, mt in p11[:5]:
        lines.append("      - %s  %.1fКБ  %s" % (p, s / 1024.0,
                     time.strftime("%Y-%m-%d", time.localtime(mt))))
    if len(p11) > 5:
        lines.append("      ... и ещё %d" % (len(p11) - 5))

    out = os.path.join(cleaner.LOG_DIR, "stage3-plan-audit.txt")
    open(out, "w", encoding="utf-8").write("\n".join(lines))
    print("ok -> %s" % out)


if __name__ == "__main__":
    main()
