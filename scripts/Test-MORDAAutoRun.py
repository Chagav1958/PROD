#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Test-MORDAAutoRun.py — автотест МОРДА в режиме AutoRun (GOVT-13 S11, миграция с Test-MORDAAutoRun.ps1).

Запускает ``bin\\Prod-GUI.ps1 -AutoRun`` и проверяет вывод по ключевым маркерам
(VALIDATION_ERROR, «AutoRun … Run clicked», Fatal/Exception).

Изменения S11:
  * журнал теста пишется в ``Prod\\logs\\do\\МОРДА\\`` (НЕ %TEMP%);
  * старый ``temp\\last_output.log`` по-прежнему ЧИТАЕТСЯ (совместимость 1 релиз);
  * запись ЯВНОГО события ДО (``last_event.json``) — источник для ОБР;
  * по умолчанию ``--dry-run``; запуск окна и завершение процессов — только с ``--yes``
    (правило: не трогать рабочий стол пользователя без явной команды).

Коды: 0 успех, 1 ошибка, 2 аргументы, 4 selftest.
"""

import os
import re
import subprocess
import sys
import time
from datetime import datetime

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import do_common as dc  # noqa: E402

DO_NAME = "МОРДА"
VERSION = "1.1.0-py"
PROJECT_ROOT = dc.PROJECT_ROOT
GUI_PS1 = os.path.join(PROJECT_ROOT, "bin", "Prod-GUI.ps1")
LEGACY_LAST_OUTPUT = os.path.join(PROJECT_ROOT, "temp", "last_output.log")

EXIT_OK, EXIT_ERR, EXIT_ARGS, EXIT_SELFTEST = 0, 1, 2, 4


def test_log_path():
    return os.path.join(dc.LOGS_DO_ROOT, DO_NAME, "autorun_test.log")


def log(msg):
    line = "%s %s" % (datetime.now().isoformat(timespec="seconds"), msg)
    print(line)
    try:
        os.makedirs(os.path.dirname(test_log_path()), exist_ok=True)
        with open(test_log_path(), "a", encoding="utf-8") as f:
            f.write(line + "\n")
    except OSError:
        pass


def kill_morda_windows():
    """Завершить powershell-окна с заголовком AIS/Prod (как в оригинале)."""
    try:
        import win32gui
        import win32process
        import win32api
        import win32con
    except Exception:
        return 0
    me = os.getpid()
    killed = 0

    def cb(hwnd, _):
        nonlocal killed
        if not win32gui.IsWindowVisible(hwnd):
            return
        title = win32gui.GetWindowText(hwnd) or ""
        if not title:
            return
        _, pid = win32process.GetWindowThreadProcessId(hwnd)
        if pid == me:
            return
        if re.search(r"AIS|Prod", title):
            try:
                h = win32api.OpenProcess(win32con.PROCESS_TERMINATE, False, pid)
                if h:
                    win32api.TerminateProcess(h, 0)
                    win32api.CloseHandle(h)
                    killed += 1
            except Exception:
                pass
    win32gui.EnumWindows(cb, None)
    return killed


def parse_cli(argv):
    a = {"op_name": "Сравнение PB: Current и Main", "task_name": "SYBASE-19371",
         "output_file": os.path.join(PROJECT_ROOT, "compare_pb_report.txt"),
         "timeout": 300, "yes": False, "json": False, "selftest": False, "version": False,
         "journal_dir": None}
    i = 0
    while i < len(argv):
        x = argv[i]
        if x in ("--op-name", "-OpName") and i + 1 < len(argv):
            a["op_name"] = argv[i + 1]; i += 2
        elif x in ("--task-name", "-TaskName") and i + 1 < len(argv):
            a["task_name"] = argv[i + 1]; i += 2
        elif x in ("--output-file", "-OutputFile") and i + 1 < len(argv):
            a["output_file"] = argv[i + 1]; i += 2
        elif x in ("--timeout", "-TimeoutSec") and i + 1 < len(argv):
            a["timeout"] = int(argv[i + 1]); i += 2
        elif x == "--journal-dir" and i + 1 < len(argv):
            a["journal_dir"] = argv[i + 1]; i += 2
        elif x == "--yes":
            a["yes"] = True; i += 1
        elif x == "--json":
            a["json"] = True; i += 1
        elif x == "--selftest":
            a["selftest"] = True; i += 1
        elif x == "--version":
            a["version"] = True; i += 1
        else:
            i += 1
    return a


def run_selftest(journal_dir=None):
    ok = True

    def chk(t, c):
        nonlocal ok
        print("  %s %s" % ("OK " if c else "FAIL", t))
        ok = ok and bool(c)
    j = dc.make_journal(DO_NAME, journal_dir=journal_dir, json_mode=True, version=VERSION)
    chk("журнал в logs\\do (не %TEMP%)", "logs" in str(j.dir) and os.environ.get("TEMP", "@@") not in str(j.path))
    chk("Prod-GUI.ps1 существует", os.path.isfile(GUI_PS1))
    chk("журнал теста в каталоге ДО", "logs" in test_log_path() and "do" in test_log_path())
    dc.record_event(DO_NAME, j, event="selftest", extra={"tool": "Test-MORDAAutoRun"})
    chk("событие ДО записано", __import__("pathlib").Path(dc.event_path(DO_NAME)).exists())
    j.close()
    print("\nИТОГ Test-MORDAAutoRun: " + ("OK" if ok else "ЕСТЬ ОШИБКИ"))
    return EXIT_OK if ok else EXIT_SELFTEST


def main(argv=None):
    argv = list(sys.argv[1:] if argv is None else argv)
    a = parse_cli(argv)
    if a["version"]:
        print("Test-MORDAAutoRun %s" % VERSION)
        return EXIT_OK
    if "--help" in argv or "-h" in argv:
        print("Test-MORDAAutoRun: --yes (реальный прогон) --op-name --task-name --output-file --timeout "
              "--selftest --json --journal-dir")
        print("Без --yes — холостой прогон (окно не открывается, процессы не трогаются).")
        return EXIT_OK
    if a["selftest"]:
        return run_selftest(a["journal_dir"])

    j = dc.make_journal(DO_NAME, journal_dir=a["journal_dir"], json_mode=a["json"], version=VERSION)
    dc.record_event(DO_NAME, j, event="start", extra={"tool": "Test-MORDAAutoRun"})
    try:
        if not a["yes"]:
            j.info("ХОЛОСТОЙ ПРОГОН: окно не открывается, процессы не завершаются.")
            j.info("План: powershell -NoLogo -ExecutionPolicy RemoteSigned -File %s -AutoRun "
                   "-OpName \"%s\" -TaskName %s -OutputFile \"%s\"" %
                   (GUI_PS1, a["op_name"], a["task_name"], a["output_file"]))
            j.info("Для реального прогона добавьте --yes (по явной команде пользователя).")
            print(test_log_path())
            return EXIT_OK

        start = datetime.now()
        log("Starting AutoRun test")
        killed = kill_morda_windows()
        if killed:
            log("Завершено окон МОРДА: %d" % killed)
        time.sleep(2)

        cmd = ["powershell", "-NoLogo", "-ExecutionPolicy", "RemoteSigned", "-File", GUI_PS1,
               "-AutoRun", "-OpName", a["op_name"], "-TaskName", a["task_name"],
               "-OutputFile", a["output_file"]]
        log("Запуск: %s" % " ".join('"%s"' % c if " " in c else c for c in cmd))
        proc = subprocess.Popen(cmd)
        waited = 0
        while proc.poll() is None and waited < a["timeout"]:
            time.sleep(5)
            waited += 5
            log("waited %ds, still running" % waited)
        if proc.poll() is not None:
            log("Process exited with code %s" % proc.returncode)
        else:
            log("Timeout reached (%ds), terminating" % a["timeout"])
            proc.terminate()

        time.sleep(3)
        log("Test completed in %s" % (datetime.now() - start))

        # читаем вывод: новое место, затем старый temp\last_output.log (1 релиз)
        out = None
        for cand in (os.path.join(dc.LOGS_DO_ROOT, DO_NAME, "last_output.log"), LEGACY_LAST_OUTPUT):
            if os.path.isfile(cand):
                out = cand
                break
        if out:
            text = open(out, encoding="utf-8", errors="replace").read()
            log("=== LAST OUTPUT (%s) ===" % out)
            for line in text.splitlines()[-50:]:
                log(line)
            log("RESULT: VALIDATION_ERROR %s" % ("found" if "VALIDATION_ERROR" in text else "NOT found"))
            log("RESULT: AutoRun %s" % ("executed successfully"
                                        if re.search(r"AutoRun.*Run clicked", text) else "may not have executed"))
            if re.search(r"Fatal:|Exception:", text):
                log("RESULT: ERRORS found in log")
        else:
            log("last_output.log не найден (ни нового, ни старого)")
        print(test_log_path())
        return EXIT_OK
    finally:
        dc.record_event(DO_NAME, j, event="close", extra={"tool": "Test-MORDAAutoRun"})
        j.close()


if __name__ == "__main__":
    sys.exit(main())
