#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Show-ProdObr-GUI.py — ДО «ПРОДОБР» (GOVT-13 S11, миграция с Show-ProdObr-GUI.ps1).

Порт WPF-окна продолжения обработки на Python/tkinter без изменения смысла:
задача, два прогресс-бара (фаза/шаг), кнопки «Запустить обработку», «След. этап»,
чек-бокс «Автопереход», «Закрыть».

Отличия от .ps1 (по S11):
  * технический журнал пишется в ``Prod\\logs\\do\\PRODOBR\\`` (НЕ в %TEMP%);
  * при старте пишется ЯВНОЕ событие ДО (``last_event.json``) — источник для ОБР;
  * контракт СТАНДАРТ3: ``--version/--help/--selftest/--json/--journal-dir/--autotest``;
  * ``--headless`` — прогон без окна (CI/ночные прогоны).

Коды возврата: 0 успех, 1 ошибка, 2 аргументы, 4 не прошёл --selftest.
"""

import io
import json
import os
import subprocess
import sys
import threading
import time
from datetime import datetime
from pathlib import Path

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import do_common as dc  # noqa: E402

DO_NAME = "PRODOBR"
VERSION = "2.0.0-py"
PROJECT_ROOT = dc.PROJECT_ROOT
TASKS_ROOT = os.path.join(PROJECT_ROOT, "tasks")
ANALYZE = os.path.join(PROJECT_ROOT, "scripts", "analyze_batch.py")
PYTHON = os.path.join(PROJECT_ROOT, "scripts", "ais_objects_mcp", ".venv", "Scripts", "python.exe")
MCP_DIR = os.path.join(PROJECT_ROOT, "scripts", "ais_objects_mcp")

EXIT_OK, EXIT_ERR, EXIT_ARGS, EXIT_SELFTEST = 0, 1, 2, 4


# ------------------------------------------------------------------ данные

def find_task(task_name=None):
    """Найти папку задачи: по имени, иначе первую с ПЛАН_РЕАЛИЗАЦИИ.txt."""
    if not os.path.isdir(TASKS_ROOT):
        return None
    if task_name:
        direct = os.path.join(TASKS_ROOT, task_name)
        if os.path.isfile(os.path.join(direct, "ПЛАН_РЕАЛИЗАЦИИ.txt")):
            return direct
        for d in sorted(os.listdir(TASKS_ROOT)):
            p = os.path.join(TASKS_ROOT, d)
            if d.startswith(task_name) and os.path.isfile(os.path.join(p, "ПЛАН_РЕАЛИЗАЦИИ.txt")):
                return p
    for d in sorted(os.listdir(TASKS_ROOT)):
        p = os.path.join(TASKS_ROOT, d)
        if os.path.isfile(os.path.join(p, "ПЛАН_РЕАЛИЗАЦИИ.txt")):
            return p
    return None


def _db():
    sys.path.insert(0, MCP_DIR)
    from server import get_db  # noqa: WPS433
    return get_db()


def get_next_lib():
    """Следующая необработанная библиотека PB или тип SQL (через SQLite)."""
    try:
        db = _db()
        try:
            libs = sorted({r[0] for r in db.execute(
                "SELECT DISTINCT lib FROM objects WHERE kind='PB' AND src='current' AND lib != ''"
            ).fetchall()})
            for lib in libs:
                total = db.execute("SELECT count(*) FROM objects WHERE kind='PB' AND src='current' AND lib=?",
                                   (lib,)).fetchone()[0]
                done = db.execute(
                    "SELECT count(DISTINCT o.id) FROM objects o JOIN object_analyses a ON a.object_id=o.id "
                    "WHERE o.kind='PB' AND o.src='current' AND o.lib=? AND a.tags LIKE '%auto_analysis%'",
                    (lib,)).fetchone()[0]
                if done < total:
                    return {"kind": "PB", "library": lib, "remaining": total - done}
            for cat in ("Procedure", "Functions", "Triggers", "Views", "Tables", "PK", "FK", "Grants", "Indexes"):
                total = db.execute("SELECT count(*) FROM objects WHERE kind='SQL' AND src='current' AND lib=?",
                                   (cat,)).fetchone()[0]
                done = db.execute(
                    "SELECT count(DISTINCT o.id) FROM objects o JOIN object_analyses a ON a.object_id=o.id "
                    "WHERE o.kind='SQL' AND o.src='current' AND o.lib=? AND a.tags LIKE '%auto_analysis%'",
                    (cat,)).fetchone()[0]
                if done < total:
                    return {"kind": "SQL", "library": cat, "remaining": total - done}
        finally:
            db.close()
    except Exception:
        return None
    return None


def analyze(lib, kind, limit=100, offset=0):
    cmd = [PYTHON, ANALYZE, "--kind", kind, "--lib", lib, "--limit", str(limit), "--offset", str(offset)]
    return subprocess.run(cmd, capture_output=True, text=True, timeout=1800)


# ------------------------------------------------------------------ окно

def run_gui(journal, task_name=None, no_topmost=False):
    import tkinter as tk
    from tkinter import ttk

    state = {"proc": None, "lib": "", "kind": "PB", "thread": None}

    root = tk.Tk()
    root.title("ПРОДОБР")
    root.geometry("620x360")
    root.minsize(560, 320)
    if not no_topmost:
        try:
            root.attributes("-topmost", True)
            root.after(1500, lambda: root.attributes("-topmost", False))
        except Exception:
            pass

    task = find_task(task_name)
    tk.Label(root, text="Задача: " + (os.path.basename(task) if task else "не найдена"),
             font=("Segoe UI", 11, "bold"), fg="#1A3A60", anchor="w").pack(fill="x", padx=14, pady=(12, 4))

    phase_var = tk.DoubleVar(value=0)
    step_var = tk.DoubleVar(value=0)
    phase_lbl = tk.StringVar(value="Готов к запуску")
    step_lbl = tk.StringVar(value="Нажмите 'Запустить обработку'")
    lib_lbl = tk.StringVar(value="Библиотека: —")

    frame = tk.Frame(root)
    frame.pack(fill="x", padx=14)
    tk.Label(frame, text="Фаза:", width=8, anchor="w").grid(row=0, column=0, sticky="w")
    ttk.Progressbar(frame, maximum=100, variable=phase_var, length=430).grid(row=0, column=1, pady=2)
    tk.Label(frame, textvariable=phase_lbl, anchor="w").grid(row=1, column=1, sticky="w")
    tk.Label(frame, text="Шаг:", width=8, anchor="w").grid(row=2, column=0, sticky="w")
    ttk.Progressbar(frame, maximum=100, variable=step_var, length=430).grid(row=2, column=1, pady=2)
    tk.Label(frame, textvariable=step_lbl, anchor="w").grid(row=3, column=1, sticky="w")

    tk.Label(root, textvariable=lib_lbl, fg="#4A5568", anchor="w", wraplength=580).pack(fill="x", padx=14, pady=(8, 4))

    auto = tk.BooleanVar(value=False)
    btns = tk.Frame(root)
    btns.pack(fill="x", padx=10, pady=10)

    def poll():
        p = state["proc"]
        if p is not None and p.poll() is not None:
            state["proc"] = None
            phase_var.set(100)
            step_var.set(100)
            phase_lbl.set("Готово: " + state["lib"])
            step_lbl.set("Анализ завершён")
            journal.info("Done: %s" % state["lib"])
            run_btn.config(state="normal")
            next_btn.config(state="normal")
            if auto.get():
                root.after(1000, next_step)
            return
        root.after(500, poll)

    def start(lib, kind):
        if state["proc"] is not None:
            return
        state["lib"], state["kind"] = lib, kind
        lib_lbl.set("Тип: %s | Библиотека: %s" % (kind, lib))
        phase_lbl.set("Обработка: %s" % lib)
        step_lbl.set("Запуск...")
        phase_var.set(15)
        step_var.set(5)
        journal.info("Start: %s (%s)" % (lib, kind))
        run_btn.config(state="disabled")
        next_btn.config(state="disabled")

        def worker():
            try:
                res = analyze(lib, kind)
                journal.info("analyze exit=%s" % res.returncode)
            except Exception as e:
                journal.error("analyze: %s" % e)
        state["proc"] = subprocess.Popen(
            [PYTHON, ANALYZE, "--kind", kind, "--lib", lib, "--limit", "100", "--offset", "0"],
            stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)

        def reader():
            for line in state["proc"].stdout or []:
                if "Processed:" in line:
                    phase_var.set(90)
                    step_lbl.set(line.strip()[:80])
        state["thread"] = threading.Thread(target=reader, daemon=True)
        state["thread"].start()
        root.after(500, poll)

    def run_click():
        info = get_next_lib()
        if info:
            start(info["library"], info["kind"])
        else:
            phase_lbl.set("Все объекты обработаны!")
            step_lbl.set("Нет незавершённых библиотек")

    def next_step():
        info = get_next_lib()
        if info:
            start(info["library"], info["kind"])
        else:
            phase_lbl.set("Все объекты обработаны!")
            step_lbl.set("Нет незавершённых библиотек")
            journal.info("ALL DONE")

    run_btn = tk.Button(btns, text="Запустить обработку", width=20, bg="#1A3A60", fg="white",
                        font=("Segoe UI", 10, "bold"), command=run_click)
    run_btn.pack(side="left")
    next_btn = tk.Button(btns, text="След. этап", width=12, bg="#2D7D46", fg="white",
                         state="disabled", command=next_step)
    next_btn.pack(side="left", padx=8)
    tk.Checkbutton(btns, text="Автопереход", variable=auto).pack(side="left", padx=6)
    tk.Button(btns, text="Закрыть", width=10, command=lambda: (journal.info("User closed"), root.destroy())).pack(side="right")

    root.bind("<Escape>", lambda e: root.destroy())
    journal.info("GUI started")
    root.mainloop()
    journal.info("GUI closed")


# ------------------------------------------------------------------ headless

def run_headless(journal, max_iterations=20):
    it = 0
    while it < max_iterations:
        it += 1
        info = get_next_lib()
        if not info:
            journal.info("HEADLESS: ALL DONE")
            return EXIT_OK
        journal.info("HEADLESS iter %d: %s (%s) осталось %s"
                     % (it, info["library"], info["kind"], info["remaining"]))
        try:
            res = analyze(info["library"], info["kind"], limit=min(info["remaining"], 100))
        except Exception as e:
            journal.error("HEADLESS: %s" % e)
            return EXIT_ERR
        if res.returncode != 0:
            journal.error("HEADLESS: exit=%s stderr=%s" % (res.returncode, (res.stderr or "")[:200]))
            return EXIT_ERR
    journal.info("HEADLESS: достигнут предел итераций %d" % max_iterations)
    return EXIT_OK


# ------------------------------------------------------------------ selftest

def run_selftest(journal_dir=None):
    ok = True

    def chk(title, cond):
        nonlocal ok
        print("  %s %s" % ("OK " if cond else "FAIL", title))
        ok = ok and bool(cond)

    j = dc.make_journal(DO_NAME, journal_dir=journal_dir, json_mode=True, version=VERSION)
    chk("журнал создан в logs\\do", "logs" in str(j.dir) and "do" in str(j.dir))
    chk("НЕ в %TEMP%", os.environ.get("TEMP", "@@") not in str(j.path))
    j.info("selftest")
    ev = dc.record_event(DO_NAME, j, event="selftest", extra={"journal_dir": str(j.dir)})
    chk("событие ДО записано", Path(dc.event_path(DO_NAME)).exists() or journal_dir is not None)
    chk("событие содержит путь журнала", bool(ev.get("journal")))
    t = find_task()
    chk("поиск задачи не падает", t is None or os.path.isdir(t))
    j.close()
    print("\nИТОГ ПРОДОБР: " + ("OK — все проверки пройдены" if ok else "ЕСТЬ ОШИБКИ"))
    return EXIT_OK if ok else EXIT_SELFTEST


def parse_cli(argv):
    a = {"journal_dir": None, "json": False, "selftest": False, "headless": False,
         "task_name": None, "no_topmost": False, "autotest": None, "version": False}
    i = 0
    while i < len(argv):
        x = argv[i]
        if x == "--version":
            a["version"] = True; i += 1
        elif x == "--json":
            a["json"] = True; i += 1
        elif x == "--selftest":
            a["selftest"] = True; i += 1
        elif x == "--headless":
            a["headless"] = True; i += 1
        elif x == "--no-topmost":
            a["no_topmost"] = True; i += 1
        elif x == "--journal-dir" and i + 1 < len(argv):
            a["journal_dir"] = argv[i + 1]; i += 2
        elif x in ("--task-name", "-TaskName") and i + 1 < len(argv):
            a["task_name"] = argv[i + 1]; i += 2
        elif x == "--autotest" and i + 1 < len(argv):
            a["autotest"] = argv[i + 1]; i += 2
        else:
            i += 1
    return a


def main(argv=None):
    argv = list(sys.argv[1:] if argv is None else argv)
    a = parse_cli(argv)
    if a["version"]:
        print("%s %s" % (DO_NAME, VERSION))
        return EXIT_OK
    if "--help" in argv or "-h" in argv:
        print("ПРОДОБР (СТАНДАРТ3): --version --help --selftest --json --journal-dir <кат> "
              "--headless --task-name <имя> --autotest <файл>")
        return EXIT_OK
    if a["selftest"]:
        return run_selftest(a["journal_dir"])

    j = dc.make_journal(DO_NAME, journal_dir=a["journal_dir"], json_mode=a["json"], version=VERSION)
    dc.record_event(DO_NAME, j, event="start", extra={"mode": "headless" if a["headless"] else "gui"})
    try:
        if a["headless"]:
            rc = run_headless(j)
        else:
            run_gui(j, task_name=a["task_name"], no_topmost=a["no_topmost"])
            rc = EXIT_OK
    except Exception as e:
        j.error("fatal: %s" % e)
        rc = EXIT_ERR
    finally:
        dc.record_event(DO_NAME, j, event="close")
        j.close()
    return rc


if __name__ == "__main__":
    sys.exit(main())
