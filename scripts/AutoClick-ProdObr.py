#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""AutoClick-ProdObr.py — UI-тест кнопки ПРОДОБР (GOVT-13 S11, миграция с AutoClick-ProdObr.ps1).

Запускает ДО «ПРОДОБР», ждёт окно, нажимает «Запустить обработку», ждёт завершения
(прогресс = 100 или кнопка снова активна), читает «Готово», закрывает окно.

ВАЖНО (правила проекта — не перехватывать управление пользователя):
  * нажатие выполняется через UI Automation InvokePattern (``invoke``) — БЕЗ перемещения
    курсора и без SendInput/mouse_event;
  * без флага ``--yes`` выполняется ХОЛОСТОЙ прогон (dry-run): окно НЕ открывается,
    кликов НЕТ; печатается план;
  * запускать только по явной команде пользователя.

Журнал — ``Prod\\logs\\do\\PRODOBR\\`` (не %TEMP%). Коды: 0 успех, 1 ошибка, 2 аргументы, 4 selftest.
"""

import os
import sys
import time
from datetime import datetime
from pathlib import Path

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import do_common as dc  # noqa: E402

DO_NAME = "PRODOBR"
VERSION = "1.1.0-py"
PROJECT_ROOT = dc.PROJECT_ROOT
GUI_SCRIPT = os.path.join(PROJECT_ROOT, "scripts", "Show-ProdObr-GUI.py")
PYTHON = sys.executable

EXIT_OK, EXIT_ERR, EXIT_ARGS, EXIT_SELFTEST = 0, 1, 2, 4


def parse_cli(argv):
    a = {"yes": False, "timeout": 60, "journal_dir": None, "json": False,
         "selftest": False, "version": False, "gui": GUI_SCRIPT}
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
        elif x == "--timeout" and i + 1 < len(argv):
            a["timeout"] = int(argv[i + 1]); i += 2
        elif x == "--journal-dir" and i + 1 < len(argv):
            a["journal_dir"] = argv[i + 1]; i += 2
        elif x == "--gui" and i + 1 < len(argv):
            a["gui"] = argv[i + 1]; i += 2
        else:
            i += 1
    return a


def run_click_test(journal, timeout, gui_script):
    """Реальный UI-тест. Возвращает 0/1."""
    try:
        from pywinauto import Application
        from pywinauto.findwindows import ElementNotFoundError
    except Exception as e:
        journal.error("pywinauto недоступен: %s" % e)
        return EXIT_ERR

    journal.info("[1] Запуск ДО: %s" % gui_script)
    app = Application(backend="uia").start('"%s" "%s"' % (PYTHON, gui_script), timeout=timeout)

    journal.info("[2] Ожидание окна 'ПРОДОБР'")
    deadline = time.time() + timeout
    dlg = None
    while time.time() < deadline:
        try:
            dlg = app.window(title="ПРОДОБР")
            if dlg.exists(timeout=1):
                break
        except ElementNotFoundError:
            pass
        time.sleep(0.5)
    if dlg is None or not dlg.exists(timeout=1):
        journal.error("окно не найдено (таймаут)")
        return EXIT_ERR
    journal.info("окно найдено")

    journal.info("[3] Кнопка 'Запустить обработку'")
    btn = dlg.child_window(title="Запустить обработку", control_type="Button")
    if not btn.exists(timeout=10):
        journal.error("кнопка не найдена")
        return EXIT_ERR
    btn.invoke()  # InvokePattern: без перемещения курсора
    journal.click("Запустить обработку")

    journal.info("[4] Ожидание завершения")
    deadline = time.time() + timeout
    done = False
    while time.time() < deadline and not done:
        time.sleep(1)
        try:
            for pb in dlg.descendants(control_type="ProgressBar"):
                try:
                    if int(pb.get_value() or 0) >= 100:
                        done = True
                except Exception:
                    pass
            if not done:
                run = dlg.child_window(title="Запустить обработку", control_type="Button")
                if run.exists(timeout=0.2) and run.is_enabled():
                    done = True
        except Exception:
            pass
    journal.info("[5] Завершение: %s" % ("да" if done else "нет (таймаут)"))

    phase = ""
    try:
        for t in dlg.descendants(control_type="Text"):
            try:
                n = t.window_text() or ""
                if "Готово" in n:
                    phase = n
                    break
            except Exception:
                pass
    except Exception:
        pass
    journal.info("Фаза: %s" % (phase or "—"))

    journal.info("[6] Закрытие окна")
    try:
        close = dlg.child_window(title="Закрыть", control_type="Button")
        if close.exists(timeout=3):
            close.invoke()
        else:
            app.kill()
    except Exception:
        try:
            app.kill()
        except Exception:
            pass

    ok = done and ("Готово" in phase)
    journal.info("РЕЗУЛЬТАТ: %s" % ("PASSED" if ok else "WARN (завершение не подтверждено)"))
    return EXIT_OK if ok else EXIT_ERR


def run_selftest(journal_dir=None):
    ok = True

    def chk(title, cond):
        nonlocal ok
        print("  %s %s" % ("OK " if cond else "FAIL", title))
        ok = ok and bool(cond)

    try:
        import pywinauto  # noqa: F401
        have = True
    except Exception:
        have = False
    chk("pywinauto доступен (для реального прогона)", have)
    chk("скрипт ДО существует", os.path.isfile(GUI_SCRIPT))
    j = dc.make_journal(DO_NAME, journal_dir=journal_dir, json_mode=True, version=VERSION)
    chk("журнал в logs\\do", "logs" in str(j.dir) and os.environ.get("TEMP", "@@") not in str(j.path))
    dc.record_event(DO_NAME, j, event="selftest", extra={"tool": "AutoClick"})
    chk("событие ДО записано", __import__("pathlib").Path(dc.event_path(DO_NAME)).exists())
    j.close()
    print("\nИТОГ AutoClick: " + ("OK — все проверки пройдены" if ok else "ЕСТЬ ОШИБКИ"))
    return EXIT_OK if ok else EXIT_SELFTEST


def main(argv=None):
    argv = list(sys.argv[1:] if argv is None else argv)
    a = parse_cli(argv)
    if a["version"]:
        print("AutoClick-ProdObr %s" % VERSION)
        return EXIT_OK
    if "--help" in argv or "-h" in argv:
        print("AutoClick-ProdObr: --yes (выполнить клик) --timeout <сек> --selftest --json --journal-dir <кат>")
        print("Без --yes — холостой прогон (окно не открывается, кликов нет).")
        return EXIT_OK
    if a["selftest"]:
        return run_selftest(a["journal_dir"])

    j = dc.make_journal(DO_NAME, journal_dir=a["journal_dir"], json_mode=a["json"], version=VERSION)
    dc.record_event(DO_NAME, j, event="start", extra={"tool": "AutoClick"})
    try:
        if not a["yes"]:
            j.info("ХОЛОСТОЙ ПРОГОН (dry-run): окно не открывается, кликов нет.")
            j.info("План: запустить %s -> окно 'ПРОДОБР' -> InvokePattern 'Запустить обработку' -> ждать 100%% -> 'Закрыть'." % GUI_SCRIPT)
            j.info("Для реального прогона добавьте --yes (по явной команде пользователя).")
            rc = EXIT_OK
        else:
            rc = run_click_test(j, a["timeout"], a["gui"])
    finally:
        dc.record_event(DO_NAME, j, event="close", extra={"tool": "AutoClick"})
        j.close()
    return rc


if __name__ == "__main__":
    sys.exit(main())
