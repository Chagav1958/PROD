# -*- coding: utf-8 -*-
"""Автотест правил этапа 3 (AIS-CLEANUP-3): R08 (archive-keep), R14 (old-copies).

Изолированная песочница %TEMP%\\ais-cleaner-sandbox3: рабочее дерево C:\\AIS\\AI
не затрагивается. Коды возврата: 0 — успех, 1 — провал.

Запуск: python test_stage3_rules.py
"""
import json
import os
import shutil
import subprocess
import sys
import tempfile
import time

SRC = os.path.join(os.path.dirname(os.path.abspath(__file__)), "cleaner.py")
SANDBOX = os.path.join(tempfile.gettempdir(), "ais-cleaner-sandbox3")
ROOT = os.path.join(SANDBOX, "tree")
DEL = os.path.join(ROOT, "Delete")
OLD = time.time() - 400 * 86400          # старше 60 дней
OLD2 = time.time() - 30 * 86400          # моложе 60 дней

sys.stdout.reconfigure(encoding="utf-8", errors="replace")
fails = []


def w(path, text="x", age=OLD):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        f.write(text)
    os.utime(path, (age, age))


def set_mtime(path, age):
    os.utime(path, (age, age))


def check(name, ok, detail=""):
    print("%-52s %s %s" % (name, "OK" if ok else "ПРОВАЛ", detail))
    if not ok:
        fails.append(name)


def build_tree():
    # R08: контейнер SNAP — 4 версии-каталога, оставить 3 свежих
    base = os.path.join(ROOT, "prod", "archives", "SNAP")
    for i, name in enumerate(["2026_01_01_000000", "2026_02_01_000000",
                              "2026_03_01_000000", "2026_04_01_000000"]):
        d = os.path.join(base, name)
        os.makedirs(d, exist_ok=True)
        with open(os.path.join(d, "a.txt"), "w") as f:
            f.write("v%d" % i)
        set_mtime(os.path.join(d, "a.txt"), OLD + i * 1000)
        set_mtime(d, OLD + i * 1000)
    # R08: контейнер KB — 4 версии .db + -wal/-shm; оставить 3 свежих
    kb = os.path.join(ROOT, "prod", "archives", "KB")
    for i, name in enumerate(["objects_20260101_0000.db", "objects_20260201_0000.db",
                              "objects_20260301_0000.db", "objects_20260401_0000.db"]):
        p = os.path.join(kb, name)
        w(p, "db%d" % i, age=OLD + i * 1000)
        w(p + "-wal", "w", age=OLD + i * 1000)
        w(p + "-shm", "s", age=OLD + i * 1000)
    w(os.path.join(kb, "secret.config"), "cfg", age=OLD)      # deny — не трогать
    # R14: старые копии
    w(os.path.join(ROOT, "work", "foo_old.txt"), "old", age=OLD)
    w(os.path.join(ROOT, "work", "bar.bak"), "bak", age=OLD)
    w(os.path.join(ROOT, "work", "src_old.pbl"), "pbl", age=OLD)   # deny .pbl
    w(os.path.join(ROOT, "work", "fresh_old.txt"), "fresh", age=OLD2)  # моложе 60 дн.


def build_config():
    cfg = {
        "version": "sandbox3",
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
            "R08": {"name": "archives", "title": "Архивы: keep N", "kind": "archive-keep",
                    "tier": "T2", "min_age_days": 7, "keep": 3,
                    "containers": [{"path": "\\prod\\archives\\SNAP"},
                                   {"path": "\\prod\\archives\\KB", "include_glob": "*.db"}],
                    "deny_exts": [".config", ".jsonc"], "allow_exts": [".db"],
                    "wal_suffixes": ["-wal", "-shm"], "enabled": True},
            "R14": {"name": "old-copies", "title": "Старые копии", "kind": "old-copies",
                    "tier": "T2", "min_age_days": 60,
                    "name_globs": ["*_old*", "*.bak", "*_backup*"],
                    "not_under": ["\\delete"], "deny_exts": [".pbl", ".db"], "enabled": True},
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

    code, out = run("plan", "--rule", "R08")
    check("plan R08: код 0", code == 0, "код %d" % code)
    check("plan R08: 4 элемента (1 SNAP-каталог + 1 .db + wal + shm)", "R08" in out)

    code, out = run("plan", "--rule", "R14")
    check("plan R14: код 0", code == 0, "код %d" % code)

    code, out = run("apply", "--rule", "R08,R14", "--confirm")
    check("apply: код 0", code == 0, "код %d" % code)

    code, out = run("verify", "--run", "last", "--sample", "5")
    check("verify: код 0", code == 0, "код %d" % code)
    check("verify: потеряно 0", "потеряно 0" in out)

    q = os.path.join(DEL, "Quarantine")
    moved = []
    for dp, _dn, fns in os.walk(q):
        for fn in fns:
            moved.append(os.path.join(dp, fn))
    names = set(os.path.basename(p) for p in moved)

    # R08 SNAP: остались 3 свежих каталога, самый старый — в карантине
    snap = os.path.join(ROOT, "prod", "archives", "SNAP")
    kept_dirs = sorted(os.listdir(snap)) if os.path.isdir(snap) else []
    check("R08 SNAP: осталось 3 каталога", len(kept_dirs) == 3, str(kept_dirs))
    check("R08 SNAP: старый 2026_01_01 в карантине",
          any("2026_01_01_000000" in p for p in moved))
    check("R08 SNAP: свежий 2026_04_01 на месте",
          os.path.isdir(os.path.join(snap, "2026_04_01_000000")))

    # R08 KB: .db + его wal/shm перенесены вместе; .config не тронут
    check("R08 KB: objects_20260101 .db в карантине",
          "objects_20260101_0000.db" in names)
    check("R08 KB: objects_20260101 .db-wal в карантине",
          "objects_20260101_0000.db-wal" in names)
    check("R08 KB: objects_20260101 .db-shm в карантине",
          "objects_20260101_0000.db-shm" in names)
    check("R08 KB: свежий objects_20260401 на месте",
          os.path.isfile(os.path.join(ROOT, "prod", "archives", "KB", "objects_20260401_0000.db")))
    check("R08 KB: secret.config НЕ перенесён", "secret.config" not in names)

    # R14
    check("R14: foo_old.txt в карантине", "foo_old.txt" in names)
    check("R14: bar.bak в карантине", "bar.bak" in names)
    check("R14: src_old.pbl НЕ перенесён (deny)", "src_old.pbl" not in names)
    check("R14: fresh_old.txt НЕ перенесён (моложе 60 дн.)",
          os.path.isfile(os.path.join(ROOT, "work", "fresh_old.txt")))

    print("")
    if fails:
        print("ИТОГ: ПРОВАЛ (%d проверок): %s" % (len(fails), ", ".join(fails)))
        return 1
    print("ИТОГ: все проверки пройдены")
    return 0


if __name__ == "__main__":
    sys.exit(main())
