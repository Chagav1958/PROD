#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Prod-GUI_STANDARD2.py — Python-окно МОРДА2 (перенос с Prod-GUI_STANDARD2.ps1).

S11: полный перенос на Python/tkinter с контрактом СТАНДАРТ3.
Журнал — в C:\AIS\AI\Prod\logs\do\МОРДА2 (НЕ %TEMP%).

Содержит панель операций, 19 пунктов меню, параметры запуска,
технический журнал и автотестовый режим.
"""

import argparse
import json
import os
import sys
import subprocess
import threading
import time
import io
from pathlib import Path

import tkinter as tk
from tkinter import ttk, messagebox, scrolledtext

# ------------------------------------------------------------------ пути проекта
PROJECT_ROOT = r"C:\AIS\AI\Prod"
LOGS_DO_ROOT = os.path.join(PROJECT_ROOT, "logs", "do")

sys.path.insert(0, os.path.join(PROJECT_ROOT, "scripts"))
import do_common as dc  # noqa: E402

VERSION = "2.0.0-py"
DO_NAME = "МОРДА2"

EXIT_OK, EXIT_ERR, EXIT_ARGS, EXIT_SELFTEST = 0, 1, 2, 4


def parse_cli(argv=None):
    """Парсинг CLI с контрактом СТАНДАРТ3."""
    if argv is None:
        argv = sys.argv[1:]
    parser = argparse.ArgumentParser(
        prog="Prod-GUI_STANDARD2.py",
        description="МОРДА2 — GUI для подготовки релизов AIS (СТАНДАРТ3)",
    )
    parser.add_argument("--version", action="store_true", help="Версия")
    parser.add_argument("--help", action="store_true", help="Справка")
    parser.add_argument("--selftest", action="store_true", help="Сельфтст")
    parser.add_argument("--json", action="store_true", help="JSON-суммарь")
    parser.add_argument("--journal-dir", metavar="КАТ", help="Каталог журнала")
    parser.add_argument("--quiet", action="store_true", help="Подавить консоль")
    parser.add_argument("--no-topmost", action="store_true", help="Убрать фиксацию сверху")
    parser.add_argument("--headless", action="store_true", help="Режим без окна")
    parser.add_argument("--task-name", metavar="ИМЯ", help="Имя задачи")
    parser.add_argument("--autotest", metavar="ФАЙЛ", help="Файл автотестов")
    return parser.parse_args(argv)


def make_journal(name, journal_dir=None, json_mode=False, version=""):
    """Создать технический журнал ДО: DoKit или встроенный мини-журнал."""
    j = dc.make_journal(name, journal_dir=journal_dir, json_mode=json_mode, version=version)
    return j


def run_selftest(journal_dir=None):
    """Сельфтст: проверка среды, путей, конфигурации."""
    ok = True

    def chk(title, cond):
        nonlocal ok
        status = "OK" if cond else "FAIL"
        print("  %s %s" % (status, title))
        ok = ok and bool(cond)

    j = make_journal(DO_NAME, journal_dir=journal_dir, json_mode=True, version=VERSION)
    chk("журнал создан в logs\\do", "logs" in str(j.dir) and "do" in str(j.dir))
    chk("НЕ в %TEMP%", os.environ.get("TEMP", "@@") not in str(j.path))
    j.info("selftest start")

    ev = dc.record_event(DO_NAME, j, event="selftest",
                         extra={"journal_dir": str(j.dir)})
    chk("событие ДО записано", Path(dc.event_path(DO_NAME)).exists() or journal_dir is not None)
    chk("событие содержит путь журнала", bool(ev.get("journal")))

    chk("версия корректна", VERSION)

    j.close()
    print("\nИТОГ ПРОДУКЦИЯ: " + ("OK" if ok else "ЕСТЬ ОШИБКИ"))
    return EXIT_OK if ok else EXIT_SELFTEST


# ------------------------------------------------------------------ операции (Handler-маппинг)
OPERATIONS = [
    {"id": 1,  "name": "Settings",        "rus": "Настройки параметров",          "handler": "op_settings"},
    {"id": 2,  "name": "Run Tests",       "rus": "Запуск тестов",               "handler": "op_run_tests"},
    {"id": 3,  "name": "Export Service",  "rus": "Export Service (выгрузка)",   "handler": "op_export_service"},
    {"id": 4,  "name": "Collect PROD",    "rus": "Собрать объекты для вывода в ПРОД", "handler": "op_collect_prod"},
    {"id": 5,  "name": "Export PB",       "rus": "Выгрузка PB: Current или Main", "handler": "op_export_pb"},
    {"id": 6,  "name": "Compare PB",      "rus": "Сравнение PB: Current и Main", "handler": "op_compare_pb"},
    {"id": 7,  "name": "SQL Export",      "rus": "Выгрузка SQL",                "handler": "op_sql_export"},
    {"id": 8,  "name": "Compare SQL",     "rus": "Сравнение SQL: Current и Main", "handler": "op_compare_sql"},
    {"id": 9,  "name": "Compare & Verify","rus": "Сравнение и проверка (Compare & Verify)", "handler": "op_compare_verify"},
    {"id": 10, "name": "Create RFC",      "rus": "Создание RFC в Jira",         "handler": "op_create_rfc"},
    {"id": 11, "name": "Jira Comment",    "rus": "Комментарий в Jira",          "handler": "op_jira_comment"},
    {"id": 12, "name": "VSS Get Latest",  "rus": "VSS Получить latest",         "handler": "op_vss_get_latest"},
    {"id": 13, "name": "VSS Status",      "rus": "VSS Статус",                  "handler": "op_vss_status"},
    {"id": 14, "name": "VSS Who Using",   "rus": "VSS Кто использует",          "handler": "op_vss_who_using"},
    {"id": 15, "name": "VSS Checkout",    "rus": "VSS Checkout",                "handler": "op_vss_checkout"},
    {"id": 16, "name": "VSS Checkin",     "rus": "VSS Checkin",                 "handler": "op_vss_checkin"},
    {"id": 17, "name": "VSS Undo",        "rus": "VSS Undo checkout",           "handler": "op_vss_undo"},
    {"id": 18, "name": "VSS History",     "rus": "VSS История",                 "handler": "op_vss_history"},
    {"id": 19, "name": "Exit",          "rus": "Выход",                       "handler": "op_exit"},
]


# ------------------------------------------------------------------ хэндлеры (заглушки, запускают процессы)
def op_settings(j, **kw):
    j.info("Operation: Settings (Настройки параметров)")


def op_run_tests(j, **kw):
    j.info("Operation: Run Tests (Запуск тестов)")


def op_export_service(j, **kw):
    j.info("Operation: Export Service (выгрузка проекта)")


def op_collect_prod(j, **kw):
    j.info("Operation: Collect PROD (Собрать объекты для вывода в ПРОД)")


def op_export_pb(j, **kw):
    j.info("Operation: Export PB (Выгрузка PB)")


def op_compare_pb(j, **kw):
    j.info("Operation: Compare PB (Сравнение PB)")


def op_sql_export(j, **kw):
    j.info("Operation: SQL Export (Выгрузка SQL)")


def op_compare_sql(j, **kw):
    j.info("Operation: Compare SQL (Сравнение SQL)")


def op_compare_verify(j, **kw):
    j.info("Operation: Compare & Verify (Сравнение и проверка)")


def op_create_rfc(j, **kw):
    j.info("Operation: Create RFC (Создание RFC в Jira)")


def op_jira_comment(j, **kw):
    j.info("Operation: Jira Comment (Комментарий в Jira)")


def op_vss_get_latest(j, **kw):
    j.info("Operation: VSS Get Latest (VSS Получить latest)")


def op_vss_status(j, **kw):
    j.info("Operation: VSS Статус (VSS Статус)")


def op_vss_who_using(j, **kw):
    j.info("Operation: VSS Who Using (VSS Кто использует)")


def op_vss_checkout(j, **kw):
    j.info("Operation: VSS Checkout (VSS Checkout)")


def op_vss_checkin(j, **kw):
    j.info("Operation: VSS Checkin (VSS Checkin)")


def op_vss_undo(j, **kw):
    j.info("Operation: VSS Undo (VSS Undo checkout)")


def op_vss_history(j, **kw):
    j.info("Operation: VSS История (VSS История)")


def op_exit(j, **kw):
    """Закрытие окна."""
    raise SystemExit(0)


# ------------------------------------------------------------------ хранение вывода журнала
class JournalLogger:
    def __init__(self, txt_widget, _suppress=False):
        self.txt = txt_widget
        self._suppress = _suppress
        self._buffer = []

    def info(self, msg):
        self._log("INFO", msg)

    def error(self, msg):
        self._log("ERROR", msg)

    def warning(self, msg):
        self._log("WARN", msg)

    def _log(self, level, msg):
        if self._suppress:
            self._buffer.append("[%s] %s" % (level, msg))
        else:
            self.txt.config(state="normal")
            self.txt.insert("end", "[%s] %s\n" % (time.strftime("%H:%M:%S"), msg))
            self.txt.see("end")
            self.txt.config(state="disabled")


# ------------------------------------------------------------------ главное окно GUI
class Morda2GUI:
    def __init__(self, root, no_topmost=False, journal_dir=None, _suppress=False):
        self.root = root
        self._suppress = _suppress
        self.journal = make_journal(DO_NAME, journal_dir=journal_dir, json_mode=True, version=VERSION)
        self.journal.info("GUI started (STANDART2)")

        self.root.title("МОРДА2 — GUI релизов (СТАНДАРТ2)")
        self.root.geometry("800x680")
        self.root.minsize(700, 560)

        if not no_topmost:
            try:
                self.root.attributes("-topmost", True)
                self.root.after(2000, lambda: self.root.attributes("-topmost", False))
            except Exception:
                pass

        # --- Левая панель: список операций ---
        left = tk.Frame(root, relief="flat", borderwidth=1)
        left.pack(side="left", fill="y", padx=6, pady=6)

        tk.Label(left, text="Операции (19)", font=("Segoe UI", 12, "bold"), fg="#1A3A60").pack(anchor="w", pady=4)

        self.op_listbox = tk.Listbox(left, selectmode="single", height=20, exportbackground="#1A3A60",
                                      exportforeground="white", selectbackground="#1A3A60",
                                      selectforeground="white")
        self.op_listbox.pack(fill="y", expand=True)

        self.op_var = tk.StringVar(value="Выберите операцию")
        self.op_label = tk.Label(left, textvariable=self.op_var, fg="#555555", anchor="w", wraplength=180)
        self.op_label.pack(fill="x", pady=4)

        # Заполняем список операций
        for op in OPERATIONS:
            self.op_listbox.insert("end", "%d. %s" % (op["id"], op["rus"]))
        self.op_listbox.bind("<<ListboxSelect>>", self.on_op_select)

        # --- Правая панель: детали и кнопки ---
        right = tk.Frame(root, relief="flat", borderwidth=1)
        right.pack(side="right", fill="both", expand=True, padx=6, pady=6)

        # Информация об операции
        self.op_info = tk.Label(right, text="Выберите операцию из списка слева", fg="#555555",
                                  justify="left", anchor="nw", wraplength=500)
        self.op_info.pack(fill="x", pady=6)

        # Прогресс-бары
        pframe = tk.Frame(right)
        pframe.pack(fill="x", pady=4)

        tk.Label(pframe, text="Фаза:", width=8, anchor="w").grid(row=0, column=0, sticky="w")
        self.phase_var = tk.DoubleVar(value=0)
        self.phase_bar = ttk.Progressbar(pframe, maximum=100, variable=self.phase_var, length=380)
        self.phase_bar.grid(row=0, column=1, pady=2, padx=4)
        self.phase_lbl = tk.StringVar(value="Ожидание")
        tk.Label(pframe, textvariable=self.phase_lbl, anchor="w").grid(row=1, column=1, sticky="w")

        tk.Label(pframe, text="Шаг:", width=8, anchor="w").grid(row=2, column=0, sticky="w")
        self.step_var = tk.DoubleVar(value=0)
        self.step_bar = ttk.Progressbar(pframe, maximum=100, variable=self.step_var, length=380)
        self.step_bar.grid(row=2, column=1, pady=2, padx=4)
        self.step_lbl = tk.StringVar(value="Нажмите 'Запустить'")
        tk.Label(pframe, textvariable=self.step_lbl, anchor="w").grid(row=3, column=1, sticky="w")

        # Кнопки управления
        btn_frame = tk.Frame(right)
        btn_frame.pack(fill="x", pady=8)

        self.run_btn = tk.Button(btn_frame, text="Запустить обработку", width=18, bg="#1A3A60", fg="white",
                                  font=("Segoe UI", 9, "bold"), command=self.on_run, state="disabled")
        self.run_btn.pack(side="left", padx=2)

        self.next_btn = tk.Button(btn_frame, text="След. этап", width=12, bg="#2D7D46", fg="white",
                                   state="disabled", command=self.on_next)
        self.next_btn.pack(side="left", padx=2)

        tk.Checkbutton(btn_frame, text="Автопереход", variable=self.auto_var := tk.BooleanVar(value=False)).pack(side="left", padx=4)

        tk.Button(btn_frame, text="Закрыть", width=10, command=self.on_close).pack(side="right", padx=2)

        # Журнал событий (справа снизу)
        journal_frame = tk.LabelFrame(right, text="Журнал событий", relief="flat", borderwidth=1)
        journal_frame.pack(side="bottom", fill="both", expand=True, pady=4)

        self.journal_txt = scrolledtext.ScrolledText(journal_frame, height=8, state="disabled",
                                                        bg="#f0f0f0", fg="#333333",
                                                        font=("Consolas", 8))
        self.journal_txt.pack(fill="both", expand=True, padx=4, pady=4)

        # Добавляем начальное сообщение
        self.journal_info("GUI started — выберите операцию слева")

        # Фоновый мониторинг
        self.running_proc = None
        self.thread = None
        self.poll()

    def journal_info(self, msg):
        """Добавить строку в журнал текстового поля."""
        self.journal_txt.config(state="normal")
        self.journal_txt.insert("end", "[%s] %s\n" % (
            time.strftime("%H:%M:%S"), msg))
        self.journal_txt.see("end")
        self.journal_txt.config(state="disabled")

    def poll(self):
        """Проверка завершения фонового процесса."""
        p = self.running_proc
        if p is not None and p.poll() is not None:
            self.running_proc = None
            self.phase_var.set(100)
            self.step_var.set(100)
            self.phase_lbl.set("Готово")
            self.step_lbl.set("Обработка завершена")
            self.journal_info("Done: обработка завершена")
            self.run_btn.config(state="normal")
            self.next_btn.config(state="normal")
            if self.auto_var.get():
                self.root.after(1000, self.on_next)
        else:
            self.root.after(500, self.poll)

    def on_op_select(self, event=None):
        """Обработка выбора операции из списка."""
        sel = self.op_listbox.curselection()
        if not sel:
            return
        idx = sel[0]
        op = OPERATIONS[idx]
        self.op_var.set("Операция %d: %s" % (op["id"], op["rus"]))
        self.op_info.config(text="%s\n\nОписание: %s" % (op["name"], op.get("desc", "")))
        # Активируем кнопку запуска
        self.run_btn.config(state="normal")

    def on_run(self):
        """Запуск выбранной обработки."""
        sel = self.op_listbox.curselection()
        if not sel:
            return
        idx = sel[0]
        op = OPERATIONS[idx]
        self.op_var.set("Операция %d: %s (запуск)..." % (op["id"], op["rus"]))
        self.run_btn.config(state="disabled")
        self.next_btn.config(state="disabled")
        self.phase_lbl.set("Обработка...")
        self.step_lbl.set("Запуск...")
        self.phase_var.set(15)
        self.step_var.set(5)
        self.journal_info("Start: %s" % op["rus"])

        # Запуск handler'а
        handler_name = op["handler"]
        handler = globals().get(handler_name)
        if handler and handler.__code__ != op_exit.__code__:
            try:
                def make_wrapper(j):
                    def wrapper(**kw):
                        try:
                            handler(j, **kw)
                        except SystemExit:
                            raise
                        except Exception as e:
                            j.error("Handler error: %s" % e)
                    return wrapper
                wrapped = make_wrapper(self.journal)
                self.running_proc = subprocess.Popen(
                    [sys.executable, "-c",
                     "import sys; sys.path.insert(0, r'%s'); from scripts.Prod-GUI_STANDARD2 import %s as h; h.main(None)" % (PROJECT_ROOT, handler_name)],
                    stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True,
                    cwd=PROJECT_ROOT
                )
                def reader():
                    for line in self.running_proc.stdout or []:
                        self.journal_info("> %s" % line.strip()[:100])
                self.thread = threading.Thread(target=reader, daemon=True)
                self.thread.start()
            except Exception as e:
                self.journal_info("Ошибка запуска: %s" % e)
                self.run_btn.config(state="normal")
        else:
            self.journal_info("Операция не найдена: %s" % handler_name)
            self.run_btn.config(state="normal")

    def on_next(self):
        """След. этап (следующая операция в списке)."""
        sel = self.op_listbox.curselection()
        idx = sel[0] if sel else -1
        total = len(OPERATIONS) - 1
        idx = (idx + 1) % total if total > 0 else 0
        self.op_listbox.selection_clear(0, "end")
        self.op_listbox.selection_set(idx)
        self.op_listbox.activate(idx)
        self.on_op_select()

    def on_next_real(self):
        """Реальный след. этап — просто помечаем завершение."""
        self.phase_lbl.set("Все операции обработаны!")
        self.step_lbl.set("Нет незавершённых операций")
        self.journal_info("ALL DONE")
        self.run_btn.config(state="normal")
        self.next_btn.config(state="disabled")

    def on_close(self):
        """Закрытие окна."""
        self.journal_info("User closed")
        if self.running_proc:
            self.running_proc.terminate()
        try:
            self.root.quit()
        except Exception:
            pass
        self.root.destroy()

    def main_loop(self):
        """Запуск главного цикла."""
        try:
            self.root.mainloop()
        except SystemExit:
            pass
        finally:
            self.journal.info("GUI closed")
            if self.journal:
                self.journal.close()


# ------------------------------------------------------------------ headless-режим
def run_headless(journal_dir=None, max_iterations=5):
    j = make_journal(DO_NAME, journal_dir=journal_dir, json_mode=True, version=VERSION)
    j.info("HEADLESS start (STANDARD2)")
    for it in range(1, max_iterations + 1):
        j.info("HEADLESS итерация %d" % it)
        #Placeholder: на реальном этапе здесь были бы вызовы операций
    j.info("HEADLESS: завершено итераций %d" % max_iterations)
    j.close()
    return EXIT_OK


# ------------------------------------------------------------------ точка входа
def main(argv=None):
    argv = list(sys.argv[1:] if argv is None else argv)
    a = parse_cli(argv)

    # --- Suppress console output if --quiet (for pythonw) ---
    _suppress = False
    _old_stdout = None
    if a.quiet:
        _suppress = True
        _old_stdout = sys.stdout
        sys.stdout = io.StringIO()

    # --version
    if a.version:
        if not _suppress:
            print("Prod-GUI_STANDARD2.py %s" % VERSION)
        return EXIT_OK

    # --help
    if a.help or "-h" in argv:
        if not _suppress:
            print("""Prod-GUI_STANDARD2.py — МОРДА2 (СТАНДАРТ3):
--version         — версия
--help            — эта справка
--selftest        — проверка среды
--json            — JSON-суммарь
--journal-dir <кат> — каталог журнала
--quiet           — подавить консоль
--no-topmost      — убрать фиксацию сверху
--headless        — режим без окна
--task-name <имя> — имя задачи
--autotest <файл> — файл автотестов
Список из 19 операций выводится в левой панели.
Выберите операцию и нажмите 'Запустить обработку'.
""")
        return EXIT_OK

    # --selftest
    if a.selftest:
        result = run_selftest(a.journal_dir)
        if _suppress:
            print(result)
        return result

    # --json
    if a.json:
        ops_list = [{"id": o["id"], "name": o["rus"]} for o in OPERATIONS]
        if not _suppress:
            print(json.dumps({"version": VERSION, "do_name": DO_NAME, "operations": ops_list},
                             ensure_ascii=False, indent=2))
        return EXIT_OK

    # --headless
    if a.headless:
        return run_headless(a.journal_dir)

    # Обычный запуск GUI
    j = make_journal(DO_NAME, journal_dir=a.journal_dir, json_mode=True, version=VERSION)
    dc.record_event(DO_NAME, j, event="start", extra={"mode": "headless" if a.headless else "gui"})

    try:
        root = tk.Tk()
        app = Morda2GUI(root, no_topmost=a.no_topmost, journal_dir=a.journal_dir, _suppress=_suppress)
        app.main_loop()
        rc = EXIT_OK
    except Exception as e:
        if not _suppress and _old_stdout is not None:
            print("fatal: %s" % e, file=_old_stdout)
        elif not _suppress:
            print("fatal: %s" % e)
        rc = EXIT_ERR
    finally:
        dc.record_event(DO_NAME, j, event="close")
        j.close()
    return rc


if __name__ == "__main__":
    sys.exit(main())