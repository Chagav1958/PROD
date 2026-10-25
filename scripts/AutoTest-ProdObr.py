#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""AutoTest-ProdObr.py — полный цикл ПРОДОБР (Python, без GUI) — GOVT-13 S11.

Миграция: журнал и отчёт перенесены из ``%TEMP%`` в ``Prod\\logs\\do\\PRODOBR\\``;
при старте/завершении пишется ЯВНОЕ событие ДО (``last_event.json``) — источник для ОБР.
Логика поиска задачи и пакетной обработки библиотек сохранена.
"""

import datetime
import os
import re
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import do_common as dc  # noqa: E402

DO_NAME = "PRODOBR"
PROJ_ROOT = dc.PROJECT_ROOT
TASKS_ROOT = os.path.join(PROJ_ROOT, "tasks")
ANALYZE = os.path.join(PROJ_ROOT, "scripts", "analyze_batch.py")
PYTHON = os.path.join(PROJ_ROOT, "scripts", "ais_objects_mcp", ".venv", "Scripts", "python.exe")

# Журнал и отчёт — в каталог ДО (НЕ %TEMP%)
JOURNAL_DIR = os.path.join(dc.LOGS_DO_ROOT, DO_NAME)
os.makedirs(JOURNAL_DIR, exist_ok=True)
JOURNAL = os.path.join(JOURNAL_DIR, "prodobr_journal_%s.log"
                       % datetime.datetime.now().strftime("%Y%m%d_%H%M%S"))

errors, passed, failed = [], [], []


def log(level, msg):
    line = "[%s] [%s] %s" % (datetime.datetime.now().strftime("%H:%M:%S.%f")[:12], level, msg)
    print(line)
    try:
        with open(JOURNAL, "a", encoding="utf-8") as f:
            f.write(line + "\n")
    except OSError:
        pass


def main():
    log("INFO", "=== PRODOBR AUTOTEST v2 (Python, journal=logs\\do\\PRODOBR) ===")

    # --- Найти задачу ---
    task = None
    pending = os.path.join(PROJ_ROOT, "rules", "pending-tasks.md")
    if os.path.isfile(pending):
        with open(pending, encoding="utf-8") as f:
            m = re.search(r'###\s+(\S+?)\s+[—–-].*?Статус:\*\*\s*\[[~x]\]', f.read(), re.DOTALL)
        if m:
            task = {"name": m.group(1), "folder": os.path.join(TASKS_ROOT, m.group(1))}
    if not task and os.path.isdir(TASKS_ROOT):
        for d in os.listdir(TASKS_ROOT):
            plan = os.path.join(TASKS_ROOT, d, "ПЛАН_РЕАЛИЗАЦИИ.txt")
            if os.path.isfile(plan):
                with open(plan, encoding="utf-8") as f:
                    if "[~]" in f.read():
                        task = {"name": d, "folder": os.path.join(TASKS_ROOT, d)}
                        break
    if not task:
        log("ERROR", "NO_TASK")
        return 1
    log("INFO", "Task: %s" % task["name"])

    # --- Определить необработанные библиотеки ---
    sys.path.insert(0, os.path.join(PROJ_ROOT, "scripts", "ais_objects_mcp"))
    from server import get_db
    db = get_db()

    all_libs = [r[0] for r in db.execute(
        "SELECT DISTINCT lib FROM objects WHERE kind='PB' AND src='current' AND lib != '' ORDER BY lib"
    ).fetchall()]

    pending_libs = []
    for lib in all_libs:
        total = db.execute("SELECT count(*) FROM objects WHERE kind='PB' AND src='current' AND lib=?", (lib,)).fetchone()[0]
        done = db.execute(
            "SELECT count(DISTINCT o.id) FROM objects o JOIN object_analyses a ON a.object_id=o.id "
            "WHERE o.kind='PB' AND o.src='current' AND o.lib=? AND a.tags LIKE '%auto_analysis%'", (lib,)).fetchone()[0]
        if done < total:
            pending_libs.append((lib, total, done))
        else:
            passed.append((lib, "%s/%s" % (done, total)))

    log("INFO", "Pending PB libs: %d of %d" % (len(pending_libs), len(all_libs)))

    for cat in ["Procedure", "Functions", "Triggers", "Views", "Tables", "PK", "FK", "Grants", "Indexes"]:
        total = db.execute("SELECT count(*) FROM objects WHERE kind='SQL' AND src='current' AND lib=?", (cat,)).fetchone()[0]
        done = db.execute(
            "SELECT count(DISTINCT o.id) FROM objects o JOIN object_analyses a ON a.object_id=o.id "
            "WHERE o.kind='SQL' AND o.src='current' AND o.lib=? AND a.tags LIKE '%auto_analysis%'", (cat,)).fetchone()[0]
        if done < total:
            pending_libs.append(("SQL:%s" % cat, total, done))
        else:
            passed.append(("SQL:%s" % cat, "%s/%s" % (done, total)))

    db.close()

    if not pending_libs:
        log("INFO", "=== ALL DONE! Nothing to process ===")
        return 0

    # --- Обработать библиотеки в цикле ---
    max_iterations = 20
    iteration = 0
    while pending_libs and iteration < max_iterations:
        iteration += 1
        log("INFO", "=== Iteration %d/%d: %d libs pending ===" % (iteration, max_iterations, len(pending_libs)))
        next_batch = []
        for lib_name, total, done in pending_libs:
            remaining = total - done
            if remaining <= 0:
                passed.append((lib_name, "%s/%s" % (done, total)))
                continue
            log("INFO", "--- %s: %d/%d remaining ---" % (lib_name, remaining, total))
            if lib_name.startswith("SQL:"):
                kind = "SQL"
                cat = lib_name.split(":")[1]
                cmd = [PYTHON, ANALYZE, "--kind", "SQL", "--lib", cat, "--limit", "100"]
            else:
                kind = "PB"
                cmd = [PYTHON, ANALYZE, "--kind", "PB", "--lib", lib_name,
                       "--limit", str(min(remaining, 100)), "--offset", str(done)]
            log("INFO", "  CMD: %s" % " ".join(cmd))
            try:
                res = subprocess.run(cmd, capture_output=True, text=True, timeout=600)
                for line in res.stdout.split("\n"):
                    if "Processed:" in line:
                        log("INFO", "  %s" % line.strip())
                db2 = get_db()
                new_done = db2.execute(
                    "SELECT count(DISTINCT o.id) FROM objects o JOIN object_analyses a ON a.object_id=o.id "
                    "WHERE o.kind=? AND o.src='current' AND o.lib=? AND a.tags LIKE '%auto_analysis%'",
                    (kind, lib_name if kind == "PB" else cat)).fetchone()[0]
                db2.close()
                if res.returncode == 0:
                    delta = new_done - done
                    log("INFO", "  OK: %s -> %d/%d (+%d)" % (lib_name, new_done, total, delta))
                    if new_done < total:
                        next_batch.append((lib_name, total, new_done))
                    else:
                        passed.append((lib_name, "%d/%d" % (new_done, total)))
                else:
                    log("ERROR", "  FAIL: %s exit=%s" % (lib_name, res.returncode))
                    failed.append(lib_name)
                    for line in res.stderr.split("\n")[:3]:
                        if line.strip():
                            log("ERROR", "    %s" % line.strip())
            except subprocess.TimeoutExpired:
                log("ERROR", "  TIMEOUT: %s" % lib_name)
                failed.append(lib_name)
            except Exception as e:
                log("ERROR", "  EXCEPTION: %s -> %s" % (lib_name, e))
                failed.append(lib_name)
        pending_libs = next_batch

    # --- Итог ---
    log("INFO", "=" * 50)
    log("INFO", "PASSED:  %d" % len(passed))
    log("INFO", "FAILED:  %d" % len(failed))
    for p in passed:
        log("INFO", "  [OK] %s: %s" % (p[0], p[1]))
    for f in failed:
        log("ERROR", "  [FAIL] %s" % f)

    report_path = os.path.join(JOURNAL_DIR, "prodobr_autotest_report_%s.txt"
                               % datetime.datetime.now().strftime("%Y%m%d_%H%M%S"))
    with open(report_path, "w", encoding="utf-8") as rf:
        rf.write("PRODOBR AUTOTEST v2 REPORT\n%s\nDate: %s\nTask: %s\nPassed: %d\nFailed: %d\nJournal: %s\n"
                 % ("=" * 50, datetime.datetime.now(), task["name"], len(passed), len(failed), JOURNAL))
        rf.write("\nPASSED:\n")
        for p in passed:
            rf.write("  [OK] %s: %s\n" % (p[0], p[1]))
        rf.write("\nFAILED:\n")
        for f in failed:
            rf.write("  [FAIL] %s\n" % f)

    log("INFO", "Report: %s" % report_path)
    print("\nReport: %s" % report_path)
    return 1 if failed else 0


if __name__ == "__main__":
    j = dc.make_journal(DO_NAME, journal_dir=JOURNAL_DIR, json_mode=("--json" in sys.argv))
    dc.record_event(DO_NAME, j, event="start", extra={"tool": "AutoTest-ProdObr"})
    try:
        rc = main()
    finally:
        dc.record_event(DO_NAME, j, event="close", extra={"tool": "AutoTest-ProdObr", "rc": rc})
        j.close()
    sys.exit(rc)
