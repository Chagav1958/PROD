# -*- coding: utf-8 -*-
r"""
stage2_manifest_audit.py - аудит манифестов этапа 2 AIS-CLEANUP-1 (аналог T07).

Каждая запись прогонов этапа 2 (R03/R05/R13) проверяется ТЕМ ЖЕ
cleaner.is_protected, что применялся в apply (плюс контроль dst под Delete).
Дополнительно: ключевые exe на диске и наличие keep_bin-компонент
в манифестах (их быть не должно).

Только чтение. Вывод - UTF-8 файл в Prod\logs\cleaner\.
"""
import glob
import json
import os
import sys

BASE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, BASE)
import cleaner  # noqa: E402

KEY_EXES = [
    r"C:\AIS\AI\Prod\services\Katalog\Katalog.Cli\bin\Release\net6.0\katalog.exe",
    r"C:\AIS\AI\Prod\scripts\MoveArch\bin\Release\net6.0\MoveArch.exe",
]
KEEP_BIN_COMPS = [
    "n4.rudiment", "watchguard", "show-abbreviations",
    "show-appl2standard", "show-restoredialog", "katalog.cli", "katalog-mcp",
]


def main():
    runs = []
    for r in sorted(glob.glob(os.path.join(cleaner.DEL, "_manifest", "run-*"))):
        name = os.path.basename(r)
        if name >= "run-20261017T165817":  # первый apply этапа 2
            f = os.path.join(r, "items.jsonl")
            if os.path.exists(f):
                runs.append((name, f))

    out = ["АУДИТ МАНИФЕСТОВ ЭТАПА 2 (аналог T07, только чтение)", ""]
    total = 0
    viol = []
    by_rule = {}
    keep_bin_hits = []
    del_prefix = cleaner.DEL.lower() + os.sep
    for name, f in runs:
        n = 0
        with open(f, encoding="utf-8") as fh:
            for line in fh:
                if not line.strip():
                    continue
                rec = json.loads(line)
                n += 1
                total += 1
                rid = rec.get("rule", "?")
                by_rule[rid] = by_rule.get(rid, 0) + 1
                if not rec["dst"].lower().startswith(del_prefix):
                    viol.append((name, rec["src"], "dst вне карантина"))
                if cleaner.is_protected(rec["src"]):
                    viol.append((name, rec["src"], "is_protected нарушён"))
                low = rec["src"].lower()
                for comp in KEEP_BIN_COMPS:
                    if "\\" + comp + "\\" in low and rid == "R03":
                        keep_bin_hits.append(rec["src"])
                        break
        out.append("  %s: %d записей" % (name, n))

    out.append("")
    out.append("Всего записей: %d" % total)
    for rid in sorted(by_rule):
        out.append("  %s: %d" % (rid, by_rule[rid]))
    out.append("")
    out.append("НАРУШЕНИЙ (is_protected / dst): %d" % len(viol))
    for name, src, why in viol[:50]:
        out.append("  [%s] %s -> %s" % (name, why, src))
    out.append("")
    out.append("keep_bin-компоненты в манифестах R03: %d" % len(keep_bin_hits))
    for s in keep_bin_hits[:20]:
        out.append("  " + s)
    out.append("")
    out.append("Ключевые exe:")
    for exe in KEY_EXES:
        out.append("  %s  %s" % ("OK " if os.path.exists(exe) else "НЕТ", exe))

    # где реально лежит N4.Rudiment.exe
    nr = os.path.join(cleaner.ROOT, "Prod", "services", "N4.Rudiment")
    found = []
    if os.path.isdir(nr):
        for dp, dns, fns in os.walk(nr):
            for fn in fns:
                if fn.lower() == "n4.rudiment.exe":
                    found.append(os.path.join(dp, fn))
    out.append("N4.Rudiment.exe найден: %d" % len(found))
    for p in found:
        out.append("  " + p)

    dst = os.path.join(cleaner.LOG_DIR, "stage2-manifest-audit.txt")
    with open(dst, "w", encoding="utf-8") as f:
        f.write("\n".join(out) + "\n")
    print("written:", dst)
    return 1 if (viol or keep_bin_hits) else 0


if __name__ == "__main__":
    sys.exit(main())
