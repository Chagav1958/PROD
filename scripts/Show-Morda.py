#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Show-Morda.py — мост журналов/запуска для окон МОРДА/МОРДА2 (GOVT-13 S11).

Окна перенесены на Python/tkinter: `Prod-GUI.pyw` — МОРДА, `Prod-GUI_STANDART2.pyw` —
МОРДА2. Лаунчер ПРЕДПОЧИТАЕТ .pyw (журнал и так в `Prod\\logs\\do\\<имя>\\`),
старый .ps1 — только фолбэк (если восстановлен из карантина).

Правила проекта: окно = рабочий стол пользователя, поэтому запуск ТОЛЬКО с `--yes`;
по умолчанию — холостой прогон. PowerShell-фолбэк вызывается строго
`powershell -NoLogo -File` (без -NoProfile и без -ExecutionPolicy Bypass).

Коды: 0 успех, 1 ошибка, 2 аргументы, 4 selftest.
"""

import os
import subprocess
import sys
import time
from pathlib import Path

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import do_common as dc  # noqa: E402

VERSION = "2.0.0-py"
BIN = os.path.join(dc.PROJECT_ROOT, "bin")
GUI_ST2 = os.path.join(BIN, "Prod-GUI_STANDART2.pyw")
GUI_ST1 = os.path.join(BIN, "Prod-GUI.pyw")

EXIT_OK, EXIT_ERR, EXIT_ARGS, EXIT_SELFTEST = 0, 1, 2, 4


def resolve_gui(path):
    """Предпочесть .pyw; если нет — старый .ps1 (фолбэк из карантина)."""
    if os.path.isfile(path):
        return path
    if path.lower().endswith(".pyw"):
        ps1 = path[:-4] + ".ps1"
        if os.path.isfile(ps1):
            return ps1
    return path


def infer_do_name(gui):
    g = (gui or "").lower()
    if "standart2" in g or "standart2" in g.replace("_", "-"):
        return "МОРДА2"
    if "prod-gui" in g:
        return "МОРДА"
    return "МОРДА2"


def parse_cli(argv):
    a = {"do_name": None, "gui": None, "yes": False, "json": False,
         "selftest": False, "version": False, "journal_dir": None, "rest": []}
    i = 0
    while i < len(argv):
        x = argv[i]
        if x == "--yes":
            a["yes"] = True; i += 1
        elif x == "--json":
            a["json"] = True; i += 1
        elif x == "--selftest":
            a["selftest"] = True; i += 1
        elif x == "--version":
            a["version"] = True; i += 1
        elif x == "--do-name" and i + 1 < len(argv):
            a["do_name"] = argv[i + 1]; i += 2
        elif x == "--gui" and i + 1 < len(argv):
            a["gui"] = argv[i + 1]; i += 2
        elif x == "--journal-dir" and i + 1 < len(argv):
            a["journal_dir"] = argv[i + 1]; i += 2
        elif x == "--":
            a["rest"] = argv[i + 1:]; break
        else:
            i += 1
    if not a["gui"]:
        a["gui"] = GUI_ST2
    a["gui"] = resolve_gui(a["gui"])
    if not a["do_name"]:
        a["do_name"] = infer_do_name(a["gui"])
    return a


def run_selftest(a):
    ok = True

    def chk(t, c):
        nonlocal ok
        print("  %s %s" % ("OK " if c else "FAIL", t))
        ok = ok and bool(c)

    chk("окно МОРДА2 (.pyw) существует", os.path.isfile(GUI_ST2))
    chk("окно МОРДА (.pyw) существует", os.path.isfile(GUI_ST1))
    chk("имя ДО выводится из пути (ST2)", infer_do_name(GUI_ST2) == "МОРДА2")
    chk("имя ДО выводится из пути (ST1)", infer_do_name(GUI_ST1) == "МОРДА")
    chk("имя ДО выводится из пути (ps1-фолбэк)",
        infer_do_name("Prod-GUI.ps1") == "МОРДА")
    d = Path(a["journal_dir"]) if a["journal_dir"] else dc.journal_dir_for(a["do_name"])
    chk("каталог ДО вне %TEMP%", os.environ.get("TEMP", "@@") not in str(d))
    print("\nИТОГ Show-Morda: " + ("OK" if ok else "ЕСТЬ ОШИБКИ"))
    return EXIT_OK if ok else EXIT_SELFTEST


def launch(a):
    jdir = Path(a["journal_dir"]) if a["journal_dir"] else dc.journal_dir_for(a["do_name"])
    jdir.mkdir(parents=True, exist_ok=True)
    if not os.path.isfile(a["gui"]):
        print("НЕ НАЙДЕНО окно: %s" % a["gui"])
        return EXIT_ERR

    env = os.environ.copy()
    env["TEMP"] = str(jdir)
    env["TMP"] = str(jdir)
    if a["gui"].lower().endswith(".pyw"):
        # Python-окно: журнал и так в каталоге ДО (do_common), подмена TEMP не нужна
        pyw = os.path.join(dc.PROJECT_ROOT, "scripts", "ais_objects_mcp",
                           ".venv", "Scripts", "pythonw.exe")
        exe = pyw if os.path.isfile(pyw) else "pythonw"
        cmd = [exe, a["gui"]] + a["rest"]
    else:
        # фолбэк: старый PowerShell-эталон, строго по правилам проекта
        cmd = ["powershell", "-NoLogo", "-File", a["gui"]] + a["rest"]
    try:
        proc = subprocess.Popen(cmd, env=env)
    except Exception as e:
        # откат: запуск без подмены TEMP (журнал останется в %TEMP%, ОБР найдёт через --legacy)
        try:
            proc = subprocess.Popen(cmd)
        except Exception as e2:
            print("НЕ УДАЛОСЬ запустить окно: %s" % e2)
            return EXIT_ERR
        print("ВНИМАНИЕ: подмена TEMP не удалась (%s) — журнал будет в %%TEMP%% (--legacy)" % e)

    # событие ДО сразу (явный каталог), затем уточняем точный путь журнала
    ev = dc.record_event(a["do_name"], None, event="start",
                         extra={"tool": "Show-Morda", "gui": a["gui"], "pid": proc.pid,
                                "journal_dir": str(jdir)})
    j = None
    deadline = time.time() + 10
    while time.time() < deadline:
        j = dc.newest_journal_in(jdir)
        if j:
            break
        time.sleep(0.5)
    if j:
        ev["journal"] = str(j)
        dc._atomic_write_json(dc.event_path(a["do_name"]), ev)
    print("Окно запущено (PID %s); журнал: %s" % (proc.pid, j or jdir))
    return EXIT_OK


def main(argv=None):
    argv = list(sys.argv[1:] if argv is None else argv)
    a = parse_cli(argv)
    if a["version"]:
        print("Show-Morda %s" % VERSION)
        return EXIT_OK
    if "--help" in argv or "-h" in argv:
        print("Show-Morda (запуск окон МОРДА/МОРДА2): --yes (запустить окно) "
              "--do-name <имя> --gui <Prod-GUI*.pyw> --journal-dir <кат> --selftest "
              "[-- <аргументы окна>]")
        print("По умолчанию — холостой прогон (окно не открывается).")
        return EXIT_OK
    if a["selftest"]:
        return run_selftest(a)

    if not a["yes"]:
        exe = ("pythonw" if a["gui"].lower().endswith(".pyw")
               else "powershell -NoLogo -File")
        print("ХОЛОСТОЙ ПРОГОН: окно не открывается.")
        print("План: TEMP -> %s ; запуск %s %s %s"
              % (a["journal_dir"] or dc.journal_dir_for(a["do_name"]),
                 exe, a["gui"], " ".join(a["rest"])))
        print("Для запуска добавьте --yes (по явной команде пользователя).")
        return EXIT_OK
    return launch(a)


if __name__ == "__main__":
    sys.exit(main())
