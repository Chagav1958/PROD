# -*- coding: utf-8 -*-
"""Автотест правил этапа 2 (AIS-CLEANUP-2): R03, R11, R13 — план, перенос, verify.

Проверяет новые пути cleaner.py в изолированной песочнице (%TEMP%\\ais-cleaner-sandbox):
рабочее дерево C:\\AIS\\AI не затрагивается. Коды возврата: 0 — успех, 1 — провал проверок.

Запуск: python test_stage2_rules.py
"""
import json
import os
import shutil
import subprocess
import sys
import tempfile
import time

SRC = os.path.join(os.path.dirname(os.path.abspath(__file__)), "cleaner.py")
SANDBOX = os.path.join(tempfile.gettempdir(), "ais-cleaner-sandbox")
ROOT = os.path.join(SANDBOX, "tree")
DEL = os.path.join(ROOT, "Delete")   # инвариант E.1-2: delete_root внутри корня
OLD = time.time() - 40 * 86400

sys.stdout.reconfigure(encoding="utf-8", errors="replace")
fails = []


def w(path, text="x", old=True):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        f.write(text)
    if old:
        os.utime(path, (OLD, OLD))


def check(name, ok, detail=""):
    print("%-46s %s %s" % (name, "OK" if ok else "ПРОВАЛ", detail))
    if not ok:
        fails.append(name)


def build_tree():
    w(os.path.join(ROOT, "proj", "app.csproj"), "<Project/>")
    w(os.path.join(ROOT, "proj", "Program.cs"), "class P{}")
    w(os.path.join(ROOT, "proj", "bin", "Debug", "app.dll"))
    w(os.path.join(ROOT, "proj", "bin", "Debug", "app.pdb"))
    w(os.path.join(ROOT, "proj", "obj", "app.obj"))
    w(os.path.join(ROOT, "proj", "bin", "Debug", "keepme.db"), "db")      # deny .db
    w(os.path.join(ROOT, "prod", "temp", "old_run", "dump.txt"))          # R11
    w(os.path.join(ROOT, "prod", "temp", "fresh", "new.txt"), old=False)  # свежий — не трогать
    os.makedirs(os.path.join(ROOT, "empty_old"), exist_ok=True)
    os.utime(os.path.join(ROOT, "empty_old"), (OLD, OLD))                 # R13


def build_config():
    cfg = {
        "version": "sandbox",
        "root": ROOT,
        "delete_root": DEL,
        "index_path": os.path.join(SANDBOX, "index.db"),
        "log_dir": os.path.join(SANDBOX, "logs"),
        "staging_dir": os.path.join(SANDBOX, "staging"),
        "classifier": os.path.join(SANDBOX, "no_classifier.json"),
        "limits": {"max_files": 200000, "max_bytes": 5368709120, "hash_max_bytes": 1048576},
        "tiers": {"T0": {"ttl_days": 7, "min_age_days": 1, "reason": "кэш"},
                  "T1": {"ttl_days": 14, "min_age_days": 7, "reason": "сборка"},
                  "T2": {"ttl_days": 30, "min_age_days": 30, "reason": "архив"},
                  "T3": {"ttl_days": 90, "min_age_days": 60, "reason": "уникальное"}},
        "segment_tiers": {"noise": "T0", "archive": "T2", "reference": "T3"},
        "keep_bin": [],
        "allowlist_exempt_components": ["chm_cache"],
        "allowlist_dirs": [],
        "deny_exts": [".db", ".exe"],
        "deny_name_globs": ["local_secrets*"],
        "rules": {
            "R03": {"name": "build-artifacts", "title": "Артефакты сборки",
                    "kind": "build-artifacts", "tier": "T1", "min_age_days": 7,
                    "always_dirs": ["obj"], "project_dirs": ["bin", "dist", "dist_new"],
                    "deny_exts": [".csproj", ".sln", ".db"], "enabled": True},
            "R11": {"name": "temp-runs", "title": "Временные прогоны",
                    "kind": "temp-runs", "tier": "T2", "min_age_days": 30,
                    "under": ["\\prod\\temp"], "deny_exts": [".db"], "enabled": True},
            "R13": {"name": "empty-dirs", "title": "Пустые каталоги",
                    "kind": "empty-dirs", "tier": "T0", "min_age_days": 7,
                    "skip_root_dirs": ["Logs", "Temp"], "not_under": [], "enabled": True},
        },
    }
    with open(os.path.join(SANDBOX, "rules.json"), "w", encoding="utf-8") as f:
        json.dump(cfg, f, ensure_ascii=False, indent=2)


def run(*args):
    env = dict(os.environ, PYTHONIOENCODING="utf-8")
    r = subprocess.run([sys.executable, os.path.join(SANDBOX, "cleaner.py")] + list(args),
                       capture_output=True, text=True, encoding="utf-8", errors="replace",
                       env=env)
    return r.returncode, (r.stdout or "") + (r.stderr or "")


def main():
    if os.path.isdir(SANDBOX):
        shutil.rmtree(SANDBOX, ignore_errors=True)
    os.makedirs(SANDBOX)
    build_tree()
    shutil.copy2(SRC, os.path.join(SANDBOX, "cleaner.py"))
    build_config()

    code, out = run("scan")
    check("scan: код 0", code == 0, "код %d" % code)

    code, out = run("plan", "--rule", "R03,R11,R13")
    check("plan: код 0", code == 0, "код %d" % code)
    check("plan: R03 = 3 файла (dll, pdb, obj)", "R03" in out and " 3 " in out)
    check("plan: R11 = 1 файл (dump.txt)", "R11" in out and " 1 " in out)
    check("plan: R13 = 1 каталог (empty_old)", "R13" in out and "empty_old" in out)
    check("plan: .db в bin не взят (deny)", "keepme.db" not in out)
    check("plan: свежий файл не взят", "new.txt" not in out)

    code, out = run("apply", "--rule", "R03,R11,R13", "--confirm")
    check("apply: код 0", code == 0, "код %d" % code)

    code, out = run("verify", "--run", "last", "--sample", "3")
    check("verify: код 0", code == 0, "код %d" % code)
    check("verify: потеряно 0", "потеряно 0" in out)

    q = os.path.join(DEL, "Quarantine")
    moved = []
    for dp, _dn, fns in os.walk(q):
        for fn in fns:
            moved.append(os.path.join(dp, fn))
    check("карантин: app.dll", any(p.endswith("app.dll") for p in moved))
    check("карантин: app.obj", any(p.endswith("app.obj") for p in moved))
    check("карантин: dump.txt", any(p.endswith("dump.txt") for p in moved))
    check("карантин: пустой каталог empty_old",
          os.path.isdir(os.path.join(q, time.strftime("%Y-%m-%d"), "R13", "empty_old")))
    check("карантин: keepme.db НЕ перенесён", not any(p.endswith("keepme.db") for p in moved))

    check("дерево: app.csproj на месте",
          os.path.isfile(os.path.join(ROOT, "proj", "app.csproj")))
    check("дерево: Program.cs на месте",
          os.path.isfile(os.path.join(ROOT, "proj", "Program.cs")))
    check("дерево: свежий new.txt на месте",
          os.path.isfile(os.path.join(ROOT, "prod", "temp", "fresh", "new.txt")))
    check("дерево: empty_old перенесён (нет в дереве)",
          not os.path.isdir(os.path.join(ROOT, "empty_old")))

    print("")
    if fails:
        print("ИТОГ: ПРОВАЛ (%d проверок): %s" % (len(fails), ", ".join(fails)))
        return 1
    print("ИТОГ: все проверки пройдены")
    return 0


if __name__ == "__main__":
    sys.exit(main())
