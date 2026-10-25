#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Close-MordaWindows.py — закрытие окон МОРДА2 (GOVT-13 S11, миграция с Close-MordaWindows.ps1).

Находит процессы, чьё главное окно называется «МОРДА — Подготовка релизов»
или начинается с «Результат: », и завершает их.

Завершение процесса — НЕ синтетический ввод (мышь/клавиатура не затрагиваются).
По умолчанию режим ``--dry-run`` (только показать); для закрытия нужен ``--yes``.

Журнал — ``Prod\\logs\\do\\МОРДА2\\``. Коды: 0 успех, 1 остались окна, 2 аргументы, 4 selftest.
"""

import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import do_common as dc  # noqa: E402

DO_NAME = "МОРДА2"
VERSION = "1.1.0-py"
TARGET_TITLE = "МОРДА — Подготовка релизов"
RESULT_PREFIX = "Результат: "

EXIT_OK, EXIT_LEFT, EXIT_ARGS, EXIT_SELFTEST = 0, 1, 2, 4


def _enum_windows():
    """[(hwnd, pid, title)] видимых окон с заголовком."""
    import win32gui
    import win32process
    out = []

    def cb(hwnd, _):
        if win32gui.IsWindowVisible(hwnd):
            title = win32gui.GetWindowText(hwnd)
            if title:
                _, pid = win32process.GetWindowThreadProcessId(hwnd)
                out.append((hwnd, pid, title))
    win32gui.EnumWindows(cb, None)
    return out


def find_targets():
    me = os.getpid()
    res = []
    for hwnd, pid, title in _enum_windows():
        if pid == me:
            continue
        if title == TARGET_TITLE or title.startswith(RESULT_PREFIX):
            res.append({"hwnd": hwnd, "pid": pid, "title": title})
    res.sort(key=lambda r: r["pid"])
    return res


def kill_pid(pid):
    import win32api
    import win32con
    h = win32api.OpenProcess(win32con.PROCESS_TERMINATE, False, pid)
    if not h:
        return False
    try:
        win32api.TerminateProcess(h, 0)
        return True
    finally:
        win32api.CloseHandle(h)


def parse_cli(argv):
    a = {"yes": False, "json": False, "selftest": False, "version": False, "journal_dir": None}
    for x in argv:
        if x == "--yes":
            a["yes"] = True
        elif x == "--json":
            a["json"] = True
        elif x == "--selftest":
            a["selftest"] = True
        elif x == "--version":
            a["version"] = True
    if "--journal-dir" in argv:
        i = argv.index("--journal-dir")
        if i + 1 < len(argv):
            a["journal_dir"] = argv[i + 1]
    return a


def run_selftest(journal_dir=None):
    ok = True

    def chk(t, c):
        nonlocal ok
        print("  %s %s" % ("OK " if c else "FAIL", t))
        ok = ok and bool(c)
    try:
        import win32gui  # noqa: F401
        have = True
    except Exception:
        have = False
    chk("pywin32 доступен", have)
    j = dc.make_journal(DO_NAME, journal_dir=journal_dir, json_mode=True, version=VERSION)
    chk("журнал в logs\\do (не %TEMP%)", "logs" in str(j.dir) and os.environ.get("TEMP", "@@") not in str(j.path))
    chk("перечисление окон работает", isinstance(find_targets(), list))
    dc.record_event(DO_NAME, j, event="selftest", extra={"tool": "Close-MordaWindows"})
    chk("событие ДО записано", __import__("pathlib").Path(dc.event_path(DO_NAME)).exists())
    j.close()
    print("\nИТОГ Close-MordaWindows: " + ("OK" if ok else "ЕСТЬ ОШИБКИ"))
    return EXIT_OK if ok else EXIT_SELFTEST


def main(argv=None):
    argv = list(sys.argv[1:] if argv is None else argv)
    a = parse_cli(argv)
    if a["version"]:
        print("Close-MordaWindows %s" % VERSION)
        return EXIT_OK
    if "--help" in argv or "-h" in argv:
        print("Close-MordaWindows: --yes (закрыть) --dry-run (по умолчанию: показать) --json --selftest")
        return EXIT_OK
    if a["selftest"]:
        return run_selftest(a["journal_dir"])

    j = dc.make_journal(DO_NAME, journal_dir=a["journal_dir"], json_mode=a["json"], version=VERSION)
    dc.record_event(DO_NAME, j, event="start", extra={"tool": "Close-MordaWindows"})
    try:
        targets = find_targets()
        if not targets:
            j.info("Окон МОРДА2 не найдено.")
            print("Окон МОРДА2 не найдено.")
            return EXIT_OK
        if not a["yes"]:
            j.info("DRY-RUN: найдено %d окон (для закрытия добавьте --yes)" % len(targets))
            for t in targets:
                print("  PID %s: %s" % (t["pid"], t["title"]))
            return EXIT_OK
        j.info("Закрываю окон МОРДА2: %d" % len(targets))
        for t in targets:
            j.info("  PID %s: %s" % (t["pid"], t["title"]))
            kill_pid(t["pid"])
        import time
        time.sleep(2)
        left = find_targets()
        if left:
            j.error("Остались окна: %d" % len(left))
            for t in left:
                print("  PID %s: %s" % (t["pid"], t["title"]))
            return EXIT_LEFT
        j.info("Все окна МОРДА2 закрыты.")
        print("Все окна МОРДА2 закрыты.")
        return EXIT_OK
    finally:
        dc.record_event(DO_NAME, j, event="close", extra={"tool": "Close-MordaWindows"})
        j.close()


if __name__ == "__main__":
    sys.exit(main())
