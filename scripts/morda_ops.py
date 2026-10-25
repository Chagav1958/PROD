#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""morda_ops.py — операции окон МОРДА и МОРДА2 (порт Prod-GUI*.ps1 на Python).

GOVT-13 (юнит morda_full): 18 операций общих для ПРОД-GUI и МОРДА2.

Правила маршрутизации:
  * существующие .ps1 вызываются ТОЛЬКО как `powershell -NoLogo -File`
    (без -NoProfile и без -ExecutionPolicy Bypass — правила проекта);
  * чистый Python: Collect PROD (MD5-сравнение PB_Current vs Ready),
    VSS-операции (ss.exe), Настройки параметров;
  * SqlExport.exe / SQL_exp_single.bat — штатные бинарники выгрузки SQL;
  * секреты в журнал не попадают: run-лог маскируется mask_secrets,
    значения паролей регистрируются через add_secret.

Маркеры (совместимость с .ps1):
  * прогресс: ###PHASE###<фаза>|<процент> и ###STEP###<шаг>|<всего>###;
  * данные:   ###VSS_STATUS###, ###PROD_OBJ###, ###PB_MISMATCH###,
              ###PROD_NONE###, ###SQL_TASK_NONE###, ###VSS_HISTORY_END###.
"""

import hashlib
import io
import json
import os
import re
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import do_common as dc          # noqa: E402
import morda_common as mc       # noqa: E402

C_BORDER = mc.C_BORDER         # цвет рамки полей (стиль СТАНДАРТ2)
SCRIPTS = os.path.join(dc.PROJECT_ROOT, "scripts")
BIN = os.path.join(dc.PROJECT_ROOT, "bin")
SS_EXE_DEFAULT = r"C:\Program Files (x86)\Microsoft Visual SourceSafe\ss.exe"

# Названия типов SQL для прогресса/отчёта (порт Invoke-OpSqlExport)
_SQL_TYPE_NAMES = {
    "Procedures": "Процедуры", "Functions": "Функции", "Triggers": "Тригеры",
    "Tables": "Таблицы", "Views": "Представления", "Indexes": "Индексы",
    "PrimaryKeys": "Первичные ключи", "ForeignKeys": "Внешние ключи",
    "Grants": "Гранты",
}
_SQL_ALL_TYPES = ["Procedures", "Functions", "Triggers", "Tables", "Views",
                  "Indexes", "PrimaryKeys", "ForeignKeys", "Grants"]


# ==================================================================== операции

def _f(name, label, default="", hint="", items=None, required=False):
    return {"Name": name, "Label": label, "Default": default, "Hint": hint,
            "Items": items, "Required": required}


def _cb(name, label):
    return {"Name": name, "Label": label}


OPERATIONS = [
    {"Name": "Settings", "RusName": "Настройки параметров",
     "Description": "Просмотр и редактирование путей, логинов и параметров проекта",
     "NeedsPassword": False,
     "Fields": [_f("paths.release_root", "Корень релизов (release_root)", ""),
                _f("paths.pb_current_export", "Выгрузка PB Current", ""),
                _f("paths.pb_main_export", "Выгрузка PB Main", ""),
                _f("paths.bd_current_export", "Выгрузка SQL Current (dev_golden)", ""),
                _f("paths.bd_main_export", "Выгрузка SQL Main (galaxy)", ""),
                _f("export_service.dest_path", "Путь выгрузки Export Service", ""),
                _f("collect_prod.dest_path", "Путь сбора объектов для PROD", ""),
                _f("vss.db_path", "Путь к БД VSS (srcsafe.ini)", ""),
                _f("vss.user", "Пользователь VSS", ""),
                _f("vss.project", "Объект VSS по умолчанию", ""),
                _f("jira.jira_email", "E-mail Jira", ""),
                _f("pwd_sybase", "Пароль синхбазы (пусто — не менять)", ""),
                _f("pwd_vss", "Пароль VSS (пусто — не менять)", "")],
     "Checkboxes": [], "Handler": "Invoke-OpSettings"},
    {"Name": "Run Tests", "RusName": "Запуск тестов",
     "Description": "Автотестирование проекта: парсер PS, кодировка BOM, операции, пути",
     "NeedsPassword": False,
     "Fields": [],
     "Checkboxes": [_cb("QuickMode", "Быстрый режим")],
     "Handler": "Invoke-OpRunTests"},
    {"Name": "Export Service", "RusName": "Export Service (выгрузка проекта)",
     "Description": "Выгрузка проекта: bin, scripts, config, docs, rules",
     "NeedsPassword": False,
     "Fields": [_f("DestPath", "Путь выгрузки", "",
                   "Путь к папке выгрузки (пусто - из Настроек)")],
     "Checkboxes": [], "Handler": "Invoke-OpExportService"},
    {"Name": "Collect PROD Objects",
     "RusName": "Собрать объекты для вывода в ПРОД",
     "Description": "Копирование объектов PB и SQL в папку PROD задачи и сравнение с Ready",
     "NeedsPassword": False,
     "Fields": [_f("TaskName", "Task Name (Jira)", "", "Имя задачи Jira", required=True),
                _f("CollectPath", "Путь для сбора объектов", "",
                   "Путь к папке сбора (пусто - из Настроек)")],
     "Checkboxes": [], "Handler": "Invoke-OpCollectProd"},
    {"Name": "Export PB", "RusName": "Выгрузка PB: Current или Main",
     "Description": "Выгрузка объектов PowerBuilder из PBL через pbldump",
     "NeedsPassword": False,
     "Fields": [_f("Source", "Источник", "Current",
                   "Current (C:\\Work\\gold) или Main (C:\\SRC125\\gold)",
                   items=["Current", "Main"]),
                _f("TaskName", "Task Name (Jira)", "", "Пусто - все объекты")],
     "Checkboxes": [], "Handler": "Invoke-OpExportPb"},
    {"Name": "Compare PB", "RusName": "Сравнение PB: Current и Main",
     "Description": "Сравнение PowerBuilder-объектов Current и Main (MD5)",
     "NeedsPassword": False,
     "Fields": [_f("TaskName", "Task Name (Jira)", "", "Пусто - все объекты"),
                _f("OutputFile", "Файл отчёта",
                   os.path.join(dc.PROJECT_ROOT, "compare_pb_report.txt"), "Output file")],
     "Checkboxes": [], "Handler": "Invoke-OpComparePb"},
    {"Name": "SQL Export", "RusName": "Выгрузка SQL",
     "Description": "Экспорт объектов БД. Задача - только из Ready_/Git_",
     "NeedsPassword": True,
     "Fields": [_f("Source", "Источник", "Current", "Current / Main",
                   items=["Current", "Main"]),
                _f("Server", "Сервер", "dev_golden", "galaxy / dev_golden"),
                _f("Db", "База данных", "golden", "Имя БД"),
                _f("ObjectType", "Тип объекта", "", "Пусто - все",
                   items=["", "Procedure", "Functions", "Triggers", "Tables",
                          "Views", "Indexes", "PK", "FK", "Grants"]),
                _f("TaskName", "Имя задачи (Jira)", "", "Пусто - все типы")],
     "Checkboxes": [], "Handler": "Invoke-OpSqlExport"},
    {"Name": "Compare SQL", "RusName": "Сравнение SQL: Current и Main",
     "Description": "Сравнение SQL-объектов задачи между БД Current и Main",
     "NeedsPassword": True,
     "Fields": [_f("TaskName", "Task Name (Jira)", "", "Пусто - все объекты")],
     "Checkboxes": [], "Handler": "Invoke-OpCompareSql"},
    {"Name": "Compare & Verify", "RusName": "Сравнение и проверка (Compare & Verify)",
     "Description": "Сравнение выгрузок SQL, отчёт готовности и RFC в Jira",
     "NeedsPassword": True,
     "Fields": [_f("TaskName", "Task Name (Jira)", "", "", required=True)],
     "Checkboxes": [_cb("ShowDiff", "Показать различия"),
                    _cb("CreateRFC", "Создать RFC в Jira")],
     "Handler": "Invoke-OpCompareVerify"},
    {"Name": "Create RFC", "RusName": "Создание RFC в Jira",
     "Description": "Создание задачи RFC в Jira",
     "NeedsPassword": True,
     "Fields": [_f("TaskName", "Task Name (Jira)", "", "", required=True)],
     "Checkboxes": [], "Handler": "Invoke-OpCreateRfc"},
    {"Name": "Jira Release Comment",
     "RusName": "Комментарий в Jira: таблица объектов PB и SQL",
     "Description": "Сканирует Ready_*, собирает объекты, добавляет комментарий в Jira",
     "NeedsPassword": True,
     "Fields": [_f("TaskName", "Task Name (Jira)", "", "", required=True),
                _f("ProjectName", "Проект PowerBuilder", "AIS", "")],
     "Checkboxes": [], "Handler": "Invoke-OpJiraComment"},
    {"Name": "VSS: Get Latest", "RusName": "VSS: Получить последнюю версию",
     "Description": "Обновление объектов VSS (задача / PBT / один объект)",
     "NeedsPassword": False,
     "Fields": [_f("VssPath", "Путь к БД VSS", "", "VSS DB path"),
                _f("VssUser", "Пользователь VSS", "", "VSS Username"),
                _f("TaskName", "Task Name (Jira)", "", "Если указать - объекты задачи"),
                _f("Project", "Объект VSS", "", "VSS path: $/SRC125/App.pbl"),
                _f("PbtFile", "PBT-файл", "", "PBT - обновит все PBL")],
     "Checkboxes": [_cb("Recursive", "Рекурсивно"), _cb("Affected", "Затронутые")],
     "Handler": "Invoke-OpVssGetLatest"},
    {"Name": "VSS: Check Status", "RusName": "VSS: Проверить статус",
     "Description": "Проверка статуса объектов VSS с таблицей результатов",
     "NeedsPassword": False,
     "Fields": [_f("VssPath", "Путь к БД VSS", "", "VSS DB Path"),
                _f("VssUser", "Пользователь VSS", "", "VSS Username"),
                _f("Project", "Объект VSS", "", "VSS path"),
                _f("TaskName", "Имя задачи (Jira)", "",
                   "Для проверки объектов из Ready_*")],
     "Checkboxes": [_cb("Recursive", "Рекурсивно"), _cb("Affected", "Затронутые")],
     "Handler": "Invoke-OpVssCheckStatus"},
    {"Name": "VSS: Who Is Using", "RusName": "VSS: Кто использует",
     "Description": "Просмотр кто извлёк объект из VSS",
     "NeedsPassword": False,
     "Fields": [_f("VssPath", "Путь к БД VSS", "", "VSS DB Path"),
                _f("VssUser", "Пользователь VSS", "", "VSS Username"),
                _f("Project", "Объект VSS", "", "VSS path"),
                _f("TaskName", "Имя задачи (Jira)", "",
                   "Для объектов из Ready_/Test_/Git_")],
     "Checkboxes": [_cb("Recursive", "Рекурсивно"), _cb("Affected", "Затронутые")],
     "Handler": "Invoke-OpVssWhoIsUsing"},
    {"Name": "VSS: Checkout", "RusName": "VSS: Checkout (Извлечь)",
     "Description": "Извлечение объектов из VSS для редактирования",
     "NeedsPassword": False,
     "Fields": [_f("VssPath", "Путь к БД VSS", "", "VSS DB Path"),
                _f("VssUser", "Пользователь VSS", "", "VSS Username"),
                _f("Project", "Объект VSS", "", "VSS path"),
                _f("TaskName", "Task Name (Jira)", "",
                   "Если указать - все объекты задачи"),
                _f("Comment", "Комментарий", "Checked out via AIS Release GUI",
                   "Checkout Comment")],
     "Checkboxes": [_cb("Recursive", "Рекурсивно"), _cb("Affected", "Затронутые")],
     "Handler": "Invoke-OpVssCheckout"},
    {"Name": "VSS: Checkin", "RusName": "VSS: Checkin (Сохранить)",
     "Description": "Сохранение изменённых объектов в VSS",
     "NeedsPassword": False,
     "Fields": [_f("VssPath", "Путь к БД VSS", "", "VSS DB Path"),
                _f("VssUser", "Пользователь VSS", "", "VSS Username"),
                _f("Project", "Объект VSS", "", "VSS path"),
                _f("TaskName", "Task Name (Jira)", "",
                   "Если указать - все объекты задачи"),
                _f("Comment", "Комментарий", "Checked in via AIS Release GUI",
                   "Checkin Comment")],
     "Checkboxes": [_cb("Recursive", "Рекурсивно"), _cb("Affected", "Затронутые")],
     "Handler": "Invoke-OpVssCheckin"},
    {"Name": "VSS: Undo Check Out", "RusName": "VSS: Undo Check Out",
     "Description": "Отмена извлечения объектов в VSS",
     "NeedsPassword": False,
     "Fields": [_f("VssPath", "Путь к БД VSS", "", "VSS DB Path"),
                _f("VssUser", "Пользователь VSS", "", "VSS Username"),
                _f("Project", "Объект VSS", "", "VSS path"),
                _f("TaskName", "Task Name (Jira)", "",
                   "Если указать - все объекты задачи"),
                _f("Comment", "Комментарий", "Undo via AIS Release GUI",
                   "Комментарий")],
     "Checkboxes": [_cb("Recursive", "Рекурсивно"), _cb("Affected", "Затронутые")],
     "Handler": "Invoke-OpVssUndo"},
    {"Name": "VSS: Object History", "RusName": "VSS: История объекта",
     "Description": "Показать все версии объекта в VSS (сравнение и поиск текста)",
     "NeedsPassword": False,
     "Fields": [_f("VssPath", "Путь к БД VSS", "", ""),
                _f("VssUser", "Пользователь VSS", "", ""),
                _f("TaskName", "Task Name (Jira)", "", "Необязательно"),
                _f("Project", "Объект VSS", "", "Имя объекта (w_...)")],
     "Checkboxes": [_cb("Affected", "Затронутые")],
     "Handler": "Invoke-OpVssHistory"},
]


# ==================================================================== процессы

def _decode(raw):
    """Байты вывода процесса -> строка (powershell пишет UTF-8 либо OEM)."""
    for enc in ("utf-8", "cp866", "cp1251"):
        try:
            return raw.decode(enc)
        except UnicodeDecodeError:
            continue
    return raw.decode("utf-8", errors="replace")


def _run_stream(cmd, emit, journal, env=None, log=None, label=""):
    """Запустить процесс, построчно ретранслировать вывод в окно. Возвращает код."""
    journal.info("run: %s" % (log or mc.mask_secrets(" ".join(str(c) for c in cmd))))
    p = subprocess.Popen([str(c) for c in cmd], stdin=subprocess.DEVNULL,
                         stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                         env=env)
    try:
        for raw in p.stdout:
            line = _decode(raw).rstrip("\r\n")
            if line:
                emit("line", line)
    finally:
        try:
            p.stdout.close()
        except Exception:
            pass
    rc = p.wait()
    journal.info("exit=%s %s" % (rc, label or os.path.basename(str(cmd[0]))))
    return rc


def run_ps(script, args, emit, journal, log=None):
    """powershell -NoLogo -File <script> <args> (без -NoProfile/-Bypass)."""
    path = script if os.path.isabs(str(script)) else os.path.join(SCRIPTS, str(script))
    if not os.path.exists(path):
        raise RuntimeError("скрипт не найден: %s" % path)
    cmd = ["powershell", "-NoLogo", "-File", path] + [str(a) for a in args]
    return _run_stream(cmd, emit, journal, log=log,
                       label=os.path.basename(path))


# ==================================================================== задачи

def find_task_dir(task_name):
    """Папка задачи в release_root: сначала самый длинный префикс, потом точное."""
    cfg = mc.load_config()
    root = (cfg.get("paths") or {}).get("release_root", "")
    if not root or not os.path.isdir(root):
        raise RuntimeError("release_root не найден: %s" % root)
    cands = sorted([d for d in Path(root).iterdir()
                    if d.is_dir() and d.name.startswith(task_name)],
                   key=lambda d: d.name, reverse=True)
    if cands:
        return str(cands[0])
    exact = os.path.join(root, task_name)
    if os.path.isdir(exact):
        return exact
    raise RuntimeError("Папка задачи не найдена: %s" % exact)


def _task_dirs(task_path, prefixes):
    dirs = [d for d in Path(task_path).iterdir()
            if d.is_dir() and any(d.name.startswith(p) for p in prefixes)
            and d.name not in ("Ready_", "Test_", "Git_")]
    return sorted(dirs, key=lambda d: d.name, reverse=True)


def _first_file(root, pattern):
    """Первый файл по маске (рекурсивно), как Get-ChildItem -Recurse -Filter."""
    if not root or not os.path.isdir(root):
        return None
    rx = re.compile("^%s$" % re.escape(pattern).replace(r"\*", ".*").replace(r"\?", "."))
    hit = None
    for dirpath, _dirnames, filenames in os.walk(root):
        for fn in filenames:
            if rx.match(fn):
                return os.path.join(dirpath, fn)
        if hit:
            break
    return hit


# ==================================================== Collect PROD (Python)

def _pb_library(cfg, obj_name):
    """Библиотека PB: каталог найденного <имя>.sr* в Current/Main выгрузках."""
    paths = cfg.get("paths") or {}
    for root in (paths.get("pb_current_export"), paths.get("pb_main_export")):
        f = _first_file(root, "%s.sr*" % obj_name)
        if f:
            return os.path.basename(os.path.dirname(f))
    return "UNKNOWN"


def _md5(path):
    h = hashlib.md5()
    with io.open(path, "rb") as fh:
        for chunk in iter(lambda: fh.read(1 << 16), b""):
            h.update(chunk)
    return h.hexdigest().upper()


def _op_collect_prod(params, emit, journal):
    """Порт Collect PROD из Prod-GUI.ps1 (MD5-сравнение + маркеры)."""
    cfg = mc.load_config()
    paths = cfg.get("paths") or {}
    pb_current = paths.get("pb_current_export", "")
    bd_current = paths.get("bd_current_export", "")
    task = (params.get("TaskName") or "").strip()
    if not task:
        raise RuntimeError("Не указан Task Name")
    task_path = find_task_dir(task)
    emit("line", "Задача: %s" % task_path)

    ready_dirs = _task_dirs(task_path, ("Ready_",))
    if not ready_dirs:
        raise RuntimeError("Папки Ready_* не найдены в %s" % task_path)
    emit("line", "Последняя Ready: %s" % ready_dirs[0].name)

    pb_latest, sql_latest = {}, {}
    for rd in ready_dirs:
        for f in rd.rglob("*"):
            if not f.is_file():
                continue
            base = f.stem
            ext = f.suffix.lower()
            if ext.startswith(".sr"):
                pb_latest.setdefault(base, {"BaseName": base, "FileName": f.name,
                                            "ReadyDir": rd.name, "FullPath": str(f)})
            elif ext == ".sql":
                sql_latest.setdefault(base, {"BaseName": base, "FileName": f.name,
                                             "ReadyDir": rd.name, "FullPath": str(f)})
    emit("line", "Найдено: PB=%d, SQL=%d" % (len(pb_latest), len(sql_latest)))

    prod_path = os.path.join(task_path, "PROD")
    if not os.path.isdir(prod_path):
        os.makedirs(prod_path)
    emit("line", "Папка PROD: %s" % prod_path)

    pb_errors, pb_mismatch = [], []

    # --- копирование PB (MD5 PB_Current vs свежайший Ready) ---
    pb_prod_dir = os.path.join(prod_path, "PB")
    if pb_latest and not os.path.isdir(pb_prod_dir):
        os.makedirs(pb_prod_dir)
    for key in sorted(pb_latest):
        lib = _pb_library(cfg, key)
        src = _first_file(pb_current, "%s.sr*" % key)
        if not src:
            pb_errors.append(key)
            emit("line", "ОШИБКА: %s не найден в PB_Current" % key)
            continue
        ready_file = pb_latest[key]["FullPath"]
        if _md5(src) == _md5(ready_file):
            lib_dir = os.path.join(pb_prod_dir, lib)
            if not os.path.isdir(lib_dir):
                os.makedirs(lib_dir)
            shutil_copy = os.path.join(lib_dir, os.path.basename(src))
            _copy(src, shutil_copy)
            emit("line", "PB: %s -> PROD\\PB\\%s\\%s"
                 % (key, lib, os.path.basename(src)))
        else:
            pb_mismatch.append(key)
            emit("line", "PB: %s НЕ совпадает с последним Ready (%s) — в ПРОД НЕ выложен"
                 % (key, pb_latest[key]["ReadyDir"]))
            emit("line", "###PB_MISMATCH###%s|PB_Current=%s|Ready=%s"
                 % (key, src, ready_file))

    # --- копирование SQL ---
    sql_errors = []
    sql_prod_dir = os.path.join(prod_path, "SQL")
    if sql_latest and not os.path.isdir(sql_prod_dir):
        os.makedirs(sql_prod_dir)
    for key in sorted(sql_latest):
        src = _first_file(bd_current, "%s.sql" % key)
        if not src:
            sql_errors.append(key)
            emit("line", "ОШИБКА: %s не найден в BD Current" % key)
            continue
        _copy(src, os.path.join(sql_prod_dir, os.path.basename(src)))
        emit("line", "SQL: %s -> PROD\\SQL\\%s" % (key, os.path.basename(src)))

    # --- VSS-статус для PB-объектов ---
    vss_map, vss_attempted = {}, False
    vss = cfg.get("vss") or {}
    try:
        if vss.get("ss_exe") and os.path.exists(vss["ss_exe"]) and vss.get("db_path"):
            vss_attempted = True
            vss_pass = params.get("VssPass") or mc.get_vss_password()
            env = _vss_env(vss.get("db_path"))
            emit("line", "  VSS: проверка %d объектов..." % len(pb_latest))
            for key in sorted(pb_latest):
                lib = _pb_library(cfg, key)
                fn = os.path.basename(pb_latest[key]["FullPath"])
                vss_path = "$/SRC125/gold/%s/%s" % (lib, fn)
                emit("line", "  VSS: %s" % vss_path)
                out = _ss_run(cfg, ["Status", vss_path], vss.get("user", ""),
                              vss_pass, env=env)
                if re.search(r"No checked|не найдены|не извлеч", out):
                    vss_map[fn] = "Свободен"
                elif re.search(r"\s(\w+)\s+(Exc|Out)\s", out):
                    vss_map[fn] = "Занят: %s" % re.search(
                        r"\s(\w+)\s+(Exc|Out)\s", out).group(1)
                else:
                    vss_map[fn] = "Свободен"
    except Exception as e:
        emit("line", "  VSS: ошибка (%s)" % e)

    # --- сверка PROD vs Ready и маркеры ---
    emit("line", "")
    emit("line", "=== Результаты сборки PROD ===")
    results = []
    for key in sorted(pb_latest):
        lib = _pb_library(cfg, key)
        prod_file = _first_file(os.path.join(pb_prod_dir, lib), "%s.sr*" % key)
        ready_file = pb_latest[key]["FullPath"]
        fn = pb_latest[key]["FileName"]
        if vss_attempted:
            vss_status = vss_map.get(fn, "VSS недоступен")
        else:
            vss_status = "VSS не проверен"
        if not prod_file:
            results.append((key, "PB", "Нет в PROD", "ОШИБКА: не скопирован", vss_status))
            emit("line", "  PB %s : Нет в PROD  VSS: %s" % (key, vss_status))
            continue
        prod_dir = os.path.dirname(prod_file)
        if not os.path.exists(ready_file):
            results.append((key, "PB", "Нет в Ready", prod_dir, vss_status))
            emit("line", "  PB %s : Нет в Ready (уже скопирован)  VSS: %s"
                 % (key, vss_status))
            continue
        same = _md5(prod_file) == _md5(ready_file)
        status = "Совпадает с Ready" if same else "НЕ СОВПАДАЕТ"
        results.append((key, "PB", status, prod_dir, vss_status))
        emit("line", "  PB %s : %s  VSS: %s  %s"
             % (key, status, vss_status, prod_dir))
    for key in sorted(sql_latest):
        prod_file = _first_file(sql_prod_dir, "%s.sql" % key)
        ready_file = sql_latest[key]["FullPath"]
        if not prod_file:
            results.append((key, "SQL", "Нет в PROD", "ОШИБКА: не скопирован", "-"))
            emit("line", "  SQL %s : Нет в PROD" % key)
            continue
        prod_dir = os.path.dirname(prod_file)
        if not os.path.exists(ready_file):
            results.append((key, "SQL", "Нет в Ready", prod_dir, "-"))
            emit("line", "  SQL %s : Нет в Ready (уже скопирован)" % key)
            continue
        same = _md5(prod_file) == _md5(ready_file)
        status = "Совпадает с Ready" if same else "НЕ СОВПАДАЕТ"
        results.append((key, "SQL", status, prod_dir, "-"))
        emit("line", "  SQL %s : %s  %s" % (key, status, prod_dir))

    total = len(pb_latest) + len(sql_latest)
    errors = len(pb_errors) + len(sql_errors)
    emit("line", "")
    emit("line", "=== ИТОГО ===")
    emit("line", "Всего объектов: %d" % total)
    if errors:
        emit("line", "Ошибок копирования: %d" % errors)
    if pb_mismatch:
        emit("line", "Расхождение PB_Current и последнего Ready (НЕ выложено в ПРОД): "
                     "%d -> %s" % (len(pb_mismatch), ", ".join(pb_mismatch)))

    if total == 0:
        emit("line", "###PROD_NONE###Нет объектов для вывода")
    else:
        for obj, typ, status, path, vss_status in results:
            emit("line", "###PROD_OBJ###%s|%s|%s|%s|%s"
                 % (obj, typ, status, path, vss_status))


def _copy(src, dst):
    with io.open(src, "rb") as fi, io.open(dst, "wb") as fo:
        while True:
            chunk = fi.read(1 << 16)
            if not chunk:
                break
            fo.write(chunk)


# ==================================================================== SQL

def _op_sql_export(params, emit, journal):
    cfg = mc.load_config()
    server = params.get("Server") or "dev_golden"
    db = params.get("Db") or "golden"
    task = (params.get("TaskName") or "").strip()
    object_type = (params.get("ObjectType") or "").strip()
    password = params.get("Password") or ""
    journal.info("Invoke-OpSqlExport: server=%s db=%s task=%s objectType=%s pwd=***"
                 % (server, db, task, object_type))
    srv = "galaxy" if "galaxy" in server else "dev_golden"
    paths = cfg.get("paths") or {}
    if not task:
        _sql_export_all(cfg, srv, db, password, object_type, emit, journal, params)
        return
    _sql_export_task(cfg, srv, db, password, object_type, task, emit, journal)


def _sql_export_all(cfg, srv, db, password, object_type, emit, journal, params):
    """Выгрузка всех типов через SqlExport.exe (порт ветки без задачи)."""
    paths = cfg.get("paths") or {}
    exe = os.path.join(BIN, "SqlExport.exe")
    if not os.path.exists(exe):
        raise RuntimeError("не найден %s" % exe)
    export_path = paths.get("bd_main_export" if srv == "galaxy" else "bd_current_export")
    if not export_path:
        raise RuntimeError("не задан путь выгрузки БД в config.paths")
    cmd = [exe, srv, db, password, export_path] + ([object_type] if object_type else [])
    log = 'SqlExport.exe %s %s pwd=*** %s%s' % (
        srv, db, export_path, (" " + object_type) if object_type else "")
    journal.info("run: %s" % log)

    known = [object_type] if object_type else list(_SQL_ALL_TYPES)
    phase_stats, current_phase, phase_count = {}, "", 0
    p = subprocess.Popen([str(c) for c in cmd], stdin=subprocess.DEVNULL,
                         stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    try:
        for raw in p.stdout:
            line = _decode(raw).rstrip("\r\n")
            if not line:
                continue
            m = re.search(r"###STEP###(\d+)\|(\d+)", line)
            if line.startswith("###STEP###") and m:
                phase_count = int(m.group(1))
                continue  # шаг не дублируем в вывод, его парсит окно из строки фазы
            emit("line", line)
            m = re.search(r"###PHASE###(.+?)\|(\d+)", line)
            if m:
                if current_phase and phase_count > 0:
                    phase_stats[current_phase] = phase_count
                current_phase, phase_count = m.group(1), 0
    finally:
        try:
            p.stdout.close()
        except Exception:
            pass
    rc = p.wait()
    if current_phase and phase_count > 0:
        phase_stats[current_phase] = phase_count
    journal.info("SqlExport exit=%s" % rc)

    files = sum(len(f) for _r, _d, f in os.walk(export_path))
    emit("line", "Выгружено:")
    for key in sorted(phase_stats):
        emit("line", "  %s: %d" % (key, phase_stats[key]))
    emit("line", "")
    emit("line", "Всего файлов: %d" % files)


_SQL_PATTERNS = [
    (re.compile(r"CREATE\s+PROC(?:EDURE)?\b"), "Procedure"),
    (re.compile(r"CREATE\s+FUNCTION\b"), "Function"),
    (re.compile(r"CREATE\s+TRIGGER\b"), "Trigger"),
    (re.compile(r"CREATE\s+TABLE\b"), "Table"),
    (re.compile(r"CREATE\s+VIEW\b"), "View"),
]


def _sql_export_task(cfg, srv, db, password, object_type, task, emit, journal):
    """Выборочный экспорт SQL задачи через SQL_exp_single.bat (порт ветки задачи)."""
    task_path = find_task_dir(task)
    paths = cfg.get("paths") or {}
    task_objects = {}
    for prefix in ("Ready_*", "Git_*"):
        for folder in sorted(Path(task_path).glob(prefix)):
            if not folder.is_dir() or folder.name in ("Ready_", "Git_"):
                continue
            for sql_file in folder.rglob("*.sql"):
                if not sql_file.is_file():
                    continue
                try:
                    with io.open(str(sql_file), encoding="utf-8", errors="replace") as fh:
                        text = "".join([next(fh, "") for _ in range(20)])
                except Exception:
                    continue
                target_type, obj_name = None, None
                for rx, bat_type in _SQL_PATTERNS:
                    m = rx.search(text)
                    if m:
                        target_type = bat_type
                        rest = text[m.end():].strip()
                        nm = re.match(r"^(?:\w+\.)?(\w+)", rest)
                        if nm:
                            obj_name = nm.group(1)
                        break
                if not target_type:
                    continue
                if not obj_name:
                    obj_name = sql_file.stem
                if object_type and object_type != target_type:
                    continue
                task_objects.setdefault(obj_name, {"Type": target_type,
                                                   "File": str(sql_file)})

    if not task_objects:
        emit("line", "###SQL_TASK_NONE###Нет SQL-объектов для задачи %s" % task)
        return

    bat = os.path.join(BIN, "SQL_exp_single.bat")
    if not os.path.exists(bat):
        raise RuntimeError("не найден %s" % bat)
    basedir = paths.get("bd_main_export" if srv == "galaxy" else "bd_current_export")
    emit("line", "=== Выборочный экспорт SQL: %s ===" % task)

    by_type = {}
    for name, info in task_objects.items():
        by_type.setdefault(info["Type"], []).append(name)
    total_types = len(by_type)
    total = len(task_objects)
    exported, failed, obj_idx = 0, 0, 0
    type_idx = 0
    for tp in _SQL_ALL_TYPES:
        if tp not in by_type:
            continue
        type_idx += 1
        type_name = _SQL_TYPE_NAMES.get(tp, tp)
        emit("line", "###PHASE###Тип: %s|%d" % (type_name, round(100.0 * type_idx / total_types)))
        for name in sorted(by_type[tp]):
            obj_idx += 1
            emit("line", "###STEP###%d из %d — %s|%d"
                 % (obj_idx, total, name, round(100.0 * obj_idx / total)))
            cmd = ["cmd", "/c", bat, task_objects[name]["Type"], name,
                   srv, db, password]
            log = "SQL_exp_single.bat %s %s %s %s pwd=***" % (
                task_objects[name]["Type"], name, srv, db)
            _run_stream(cmd, emit, journal, log=log)
            out_file = os.path.join(basedir or "", tp, "%s.sql" % name)
            if os.path.exists(out_file):
                exported += 1
                emit("line", "  OK: %s" % name)
            else:
                failed += 1
                emit("line", "  ОШИБКА: %s" % name)
    emit("line", "Успешно: %d, Ошибок: %d, Всего: %d" % (exported, failed, total))


# ==================================================================== VSS

def _vss_env(vss_db_path):
    env = dict(os.environ)
    db = vss_db_path or ""
    if db.lower().endswith("srcsafe.ini"):
        db = os.path.dirname(db)
    if db:
        env["SSDIR"] = db
    return env


def _ss_args(cfg, command, project, user="", password="", comment="", recursive=False):
    vss = cfg.get("vss") or {}
    ss_exe = vss.get("ss_exe") or SS_EXE_DEFAULT
    if not os.path.exists(ss_exe):
        raise RuntimeError("VSS не найден по пути: %s" % ss_exe)
    args = [ss_exe, command, project, "-I-Y"]
    if user:
        args.append("-Y%s,%s" % (user, password))
    if comment:
        args.append("-C%s" % comment)
    if recursive:
        args.append("-R")
    return args


def _ss_run(cfg, command_args, user, password, env=None, comment="", recursive=False):
    """Один вызов ss.exe, возвращает объединённый текстовый вывод."""
    ss_exe = (cfg.get("vss") or {}).get("ss_exe") or SS_EXE_DEFAULT
    args = [ss_exe] + list(command_args) + ["-I-Y"]
    if user:
        args.append("-Y%s,%s" % (user, password))
    if comment:
        args.append("-C%s" % comment)
    if recursive:
        args.append("-R")
    p = subprocess.Popen([str(a) for a in args], stdin=subprocess.DEVNULL,
                         stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                         env=env)
    out = []
    for raw in p.stdout:
        out.append(_decode(raw))
    p.stdout.close()
    p.wait()
    return "".join(out)


def get_task_vss_objects(task, affected=False):
    """Объекты задачи для VSS-операций (порт Get-TaskVssObjects)."""
    cfg = mc.load_config()
    paths = cfg.get("paths") or {}
    task_path = find_task_dir(task)
    if affected:
        folders = _task_dirs(task_path, ("Ready_", "Test_", "Git_"))
    else:
        folders = []
        for prefix in ("Test_", "Git_"):
            got = _task_dirs(task_path, (prefix,))
            if got:
                folders.append(got[0])
    objects = {}
    for d in folders:
        source = ("R" if d.name.startswith("Ready_")
                  else "T" if d.name.startswith("Test_") else "G")
        for f in d.rglob("*.sr*"):
            if f.is_file():
                objects.setdefault(f.stem, {"Name": f.name, "Source": source})
    result = []
    for base_name in sorted(objects):
        info = objects[base_name]
        file_name, source = info["Name"], info["Source"]
        s_pattern = file_name if "." in file_name else "%s.*" % base_name
        vss_path = ""
        for root in (paths.get("pb_main_export"), paths.get("pb_current_export")):
            if not root or not os.path.isdir(root):
                continue
            found = _first_file(root, s_pattern)
            if found and os.path.splitext(os.path.basename(found))[0] == base_name:
                vss_path = "$/SRC125/gold/%s/%s" % (
                    os.path.basename(os.path.dirname(found)), os.path.basename(found))
                break
            if vss_path:
                break
        result.append({"Base": base_name, "FileName": file_name,
                       "Source": source, "VssPath": vss_path})
    return result


def _vss_setup(params):
    """cfg + env + пользователь/пароль VSS для одной операции."""
    cfg = mc.load_config()
    vss = cfg.get("vss") or {}
    db_path = params.get("VssPath") or vss.get("db_path") or ""
    user = params.get("VssUser") or vss.get("user") or ""
    password = params.get("VssPass") or mc.get_vss_password()
    if password:
        mc.add_secret(password)
    return cfg, _vss_env(db_path), user, password


def _vss_get_latest_line(line):
    m = re.match(r"^You have the latest version of (.+)$", line)
    if m:
        return "Последняя версия уже загружена: %s" % m.group(1)
    m = re.match(r"^Getting (.+)$", line)
    if m:
        return "Загрузка: %s" % m.group(1)
    m = re.match(r"^You now have (.+)$", line)
    if m:
        return "Загружено: %s" % m.group(1)
    m = re.match(r"^(.*)already have(.*)$", line)
    if m:
        return "%sуже есть%s" % (m.group(1), m.group(2))
    return line


def _op_vss_get_latest(params, emit, journal):
    cfg, env, user, pwd = _vss_setup(params)
    task = (params.get("TaskName") or "").strip()
    recursive = bool(params.get("Recursive"))
    project = (params.get("Project") or "").strip()
    pbt = (params.get("PbtFile") or "").strip()
    if task:
        objs = get_task_vss_objects(task, affected=bool(params.get("Affected")))
        if not objs:
            emit("line", "ОШИБКА: Объекты задачи не найдены")
            return
        updated = 0
        for o in sorted(objs, key=lambda x: x["Base"]):
            if not o["VssPath"]:
                emit("line", "  ? %s - библиотека не определена" % o["Base"])
                continue
            out = _ss_run(cfg, ["Get", o["VssPath"]], user, pwd, env=env)
            for line in out.splitlines():
                emit("line", _vss_get_latest_line(line))
            updated += 1
        emit("line", "Обновлено: %d" % updated)
        return
    if pbt and os.path.exists(pbt):
        paths = cfg.get("paths") or {}
        local_root = paths.get("pb_main_source") or r"C:\SRC125\gold"
        vss_root = ((cfg.get("vss") or {}).get("project")) or "$/"
        with io.open(pbt, encoding="utf-8", errors="replace") as fh:
            for raw in fh:
                m = re.match(r"^Library:\s+(.+\.pbl)\s*$", raw.strip())
                if not m:
                    continue
                local_path = m.group(1).strip()
                vss_path = local_path.replace(local_root, vss_root).replace("\\", "/")
                out = _ss_run(cfg, ["Get", vss_path], user, pwd, env=env)
                for line in out.splitlines():
                    emit("line", _vss_get_latest_line(line))
        return
    if not project:
        raise RuntimeError("не указан объект VSS (Project)")
    out = _ss_run(cfg, ["Get", project], user, pwd, env=env, recursive=recursive)
    for line in out.splitlines():
        emit("line", _vss_get_latest_line(line))


def _op_vss_check_status(params, emit, journal):
    cfg, env, user, pwd = _vss_setup(params)
    task = (params.get("TaskName") or "").strip()
    recursive = bool(params.get("Recursive"))
    if task:
        objs = get_task_vss_objects(task, affected=bool(params.get("Affected")))
        if not objs:
            emit("line", "ОШИБКА: Объекты задачи не найдены")
            return
        for o in objs:
            base, source, vss_path = o["Base"], o["Source"], o["VssPath"]
            if not vss_path:
                emit("line", "###VSS_STATUS### %s||NF||%s" % (base, source))
                continue
            out = _ss_run(cfg, ["Status", vss_path], user, pwd, env=env)
            if re.search(r"No checked|не найдены|не извлеч", out):
                emit("line", "###VSS_STATUS### %s|%s|F||%s" % (base, vss_path, source))
            elif re.search(r"\s(\w+)\s+(Exc|Out)\s", out):
                who = re.search(r"\s(\w+)\s+(Exc|Out)\s", out).group(1)
                emit("line", "###VSS_STATUS### %s|%s|B|%s|%s"
                     % (base, vss_path, who, source))
            else:
                emit("line", "###VSS_STATUS### %s|%s|F||%s" % (base, vss_path, source))
        return
    project = (params.get("Project") or "").strip() or "$/"
    emit("line", "--- Проверка статуса: %s ---" % project)
    out = _ss_run(cfg, ["Status", project], user, pwd, env=env, recursive=recursive)
    checked = 0
    for line in out.splitlines():
        if line.strip() == "No checked out files found.":
            emit("line", "Статус: извлечённые файлы не найдены (все Checked In)")
        else:
            emit("line", line)
            if re.search(r"\s+(Exc|Out)\s+", line):
                checked += 1
    if checked > 0:
        emit("line", "Статус: найдено %d извлечённых файлов" % checked)
    emit("line", "--- Проверка завершена ---")


def _op_vss_who(params, emit, journal):
    cfg, env, user, pwd = _vss_setup(params)
    task = (params.get("TaskName") or "").strip()
    recursive = bool(params.get("Recursive"))
    if task:
        objs = get_task_vss_objects(task, affected=bool(params.get("Affected")))
        if not objs:
            emit("line", "ОШИБКА: Объекты задачи не найдены")
            return
        for o in objs:
            base, vss_path = o["Base"], o["VssPath"]
            if not vss_path:
                emit("line", "--- %s [%s] -> Не найден" % (base, o["Source"]))
                continue
            out = _ss_run(cfg, ["Status", vss_path], user, pwd, env=env)
            m = re.search(r"\s(\w+)\s+(Exc|Out)\s", out)
            if m:
                emit("line", "+++ %s -> Извлечён: %s" % (base, m.group(1)))
            else:
                emit("line", "--- %s -> Свободен" % base)
        return
    project = (params.get("Project") or "").strip() or "$/"
    emit("line", "--- Кто использует объект: %s ---" % project)
    out = _ss_run(cfg, ["Status", project], user, pwd, env=env, recursive=recursive)
    found = False
    for line in out.splitlines():
        if re.match(r"^\s*No checked out files found\.?\s*$", line):
            emit("line", "Объект не извлечён никем")
        elif line.strip():
            found = True
            emit("line", line)
    if not found:
        emit("line", "Объект не извлечён никем")
    emit("line", "--- Проверка завершена ---")


def _op_vss_mutate(params, emit, journal, command, title_done, counter_title):
    """Checkout / Checkin / UndoCheckout (общий порт трёх хендлеров)."""
    cfg, env, user, pwd = _vss_setup(params)
    comment = (params.get("Comment") or "").strip()
    recursive = bool(params.get("Recursive"))
    task = (params.get("TaskName") or "").strip()
    if command == "Checkin" and not comment:
        raise RuntimeError("Комментарий обязателен для Checkin")
    if task:
        objs = get_task_vss_objects(task, affected=bool(params.get("Affected")))
        if not objs:
            emit("line", "ОШИБКА: Объекты задачи не найдены")
            return
        ok, skip = 0, 0
        for o in sorted(objs, key=lambda x: x["Base"]):
            if not o["VssPath"]:
                emit("line", "  ? %s - библиотека не определена" % o["Base"])
                skip += 1
                continue
            _ss_run(cfg, [command, o["VssPath"]], user, pwd, env=env,
                    comment=comment, recursive=recursive)
            ok += 1
        emit("line", "%s: %d, пропущено: %d" % (counter_title, ok, skip))
        return
    project = (params.get("Project") or "").strip() or "$/"
    emit("line", "--- %s: %s ---" % (title_done, project))
    out = _ss_run(cfg, [command, project], user, pwd, env=env,
                  comment=comment, recursive=recursive)
    for line in out.splitlines():
        if line.strip():
            emit("line", line)
    emit("line", "--- %s ---" % title_done)


def _op_vss_history(params, emit, journal):
    cfg, _env, user, pwd = _vss_setup(params)
    args = ["-VssDb", params.get("VssPath") or (cfg.get("vss") or {}).get("db_path", ""),
            "-VssUser", user, "-VssPass", pwd]
    if params.get("Project"):
        args += ["-VssPath", params["Project"]]
    if params.get("TaskName"):
        args += ["-TaskName", params["TaskName"]]
    if params.get("Affected"):
        args += ["-Affected"]
    args += ["-ShowHistory", "-Automated"]
    run_ps("VSS-History-Show.ps1", args, emit, journal,
           log="powershell -NoLogo -File VSS-History-Show.ps1 ... -VssPass *** "
               "-ShowHistory -Automated")
    emit("line", "###VSS_HISTORY_END###")


# ==================================================== делегирование .ps1

def _op_run_tests(params, emit, journal):
    args = ["-Quick"] if params.get("QuickMode") else []
    run_ps("Run-Tests.ps1", args, emit, journal)


def _op_export_service(params, emit, journal):
    cfg = mc.load_config()
    es = cfg.get("export_service") or {}
    src = es.get("source_path") or dc.PROJECT_ROOT
    dst = (params.get("DestPath") or "").strip() or es.get("dest_path") or r"Z:\AI\Prod"
    run_ps("Export-Service.ps1", ["-SourcePath", src, "-DestPath", dst, "-Force"],
           emit, journal)


def _op_export_pb(params, emit, journal):
    args = ["-Source", params.get("Source") or "Current"]
    if params.get("TaskName"):
        args += ["-TaskName", params["TaskName"]]
    run_ps("Export-PB.ps1", args, emit, journal)


def _op_compare_pb(params, emit, journal):
    args = ["-OutputFile", params.get("OutputFile") or ""]
    if params.get("TaskName"):
        args += ["-TaskName", params["TaskName"]]
    run_ps("Compare-PB.ps1", args, emit, journal)


def _op_compare_sql(params, emit, journal):
    password = params.get("Password") or ""
    if password:
        mc.add_secret(password)
    run_ps("Compare-SQL-Task.ps1",
           ["-TaskName", params.get("TaskName") or "", "-Password", password],
           emit, journal)


def _op_compare_verify(params, emit, journal):
    password = params.get("Password") or ""
    if password:
        mc.add_secret(password)
    args = ["-Password", password, "-TaskName", params.get("TaskName") or ""]
    if params.get("ShowDiff"):
        args += ["-ShowDiff"]
    if params.get("CreateRFC"):
        args += ["-CreateRFC"]
    run_ps("Compare-Export.ps1", args, emit, journal)


def _op_create_rfc(params, emit, journal):
    password = params.get("Password") or ""
    if password:
        mc.add_secret(password)
    if not password:
        emit("line", "ОШИБКА: Не указан пароль/токен Jira")
        return
    jr_user = (mc.load_config().get("jira") or {}).get("jira_email", "")
    run_ps("Create-RFC.ps1",
           ["-TaskName", params.get("TaskName") or "", "-JiraUser", jr_user,
            "-JiraPassword", password, "-Force"],
           emit, journal)


def _op_jira_comment(params, emit, journal):
    password = params.get("Password") or ""
    if password:
        mc.add_secret(password)
    run_ps("Add-ReleaseComment.ps1",
           ["-TaskName", params.get("TaskName") or "",
            "-ProjectName", params.get("ProjectName") or "AIS",
            "-JiraPassword", password, "-Force"],
           emit, journal)


def _op_settings(params, emit, journal):
    # Операция «Настройки» не запускается как процесс: параметры редактируются
    # на вкладке «Настройки» (build_settings_ui / save_settings_ui).
    emit("line", "Операция «Настройки параметров» выполняется на вкладке «Настройки».")
    emit("line", "Перейдите на вкладку «Настройки», измените параметры и нажмите «Сохранить».")


# ==================================================== диспетчер

HANDLERS = {
    "Invoke-OpSettings": _op_settings,
    "Invoke-OpRunTests": _op_run_tests,
    "Invoke-OpExportService": _op_export_service,
    "Invoke-OpCollectProd": _op_collect_prod,
    "Invoke-OpExportPb": _op_export_pb,
    "Invoke-OpComparePb": _op_compare_pb,
    "Invoke-OpSqlExport": _op_sql_export,
    "Invoke-OpCompareSql": _op_compare_sql,
    "Invoke-OpCompareVerify": _op_compare_verify,
    "Invoke-OpCreateRfc": _op_create_rfc,
    "Invoke-OpJiraComment": _op_jira_comment,
    "Invoke-OpVssGetLatest": _op_vss_get_latest,
    "Invoke-OpVssCheckStatus": _op_vss_check_status,
    "Invoke-OpVssWhoIsUsing": _op_vss_who,
    "Invoke-OpVssCheckout": lambda p, e, j: _op_vss_mutate(
        p, e, j, "Checkout", "Извлечение объекта", "Checkout"),
    "Invoke-OpVssCheckin": lambda p, e, j: _op_vss_mutate(
        p, e, j, "Checkin", "Сохранение объекта", "Checkin"),
    "Invoke-OpVssUndo": lambda p, e, j: _op_vss_mutate(
        p, e, j, "UndoCheckout", "Снятие резервирования", "Undo Checkout"),
    "Invoke-OpVssHistory": _op_vss_history,
}


def run_operation(op, params, emit, journal):
    """Выполнить операцию окна. emit(kind, value, value2): line / PHASE / STEP."""
    handler = op.get("Handler", "")
    fn = HANDLERS.get(handler)
    if fn is None:
        raise RuntimeError("нет обработчика для операции %s (Handler=%s)"
                           % (op.get("Name"), handler))
    journal.info("operation start: %s (%s)" % (op.get("Name"), handler))
    mc.add_secret(params.get("Password") or "")
    mc.add_secret(params.get("VssPass") or "")
    fn(params, emit, journal)
    journal.info("operation done: %s" % op.get("Name"))


# ==================================================== Настройки (UI)

_SETTINGS_FIELDS = [
    ("Пути проекта", [
        ("paths.release_root", "Корень релизов (release_root)"),
        ("paths.pb_current_export", "Выгрузка PB Current"),
        ("paths.pb_main_export", "Выгрузка PB Main"),
        ("paths.bd_current_export", "Выгрузка SQL Current (dev_golden)"),
        ("paths.bd_main_export", "Выгрузка SQL Main (galaxy)"),
    ]),
    ("Выгрузка и сбор", [
        ("export_service.dest_path", "Путь выгрузки Export Service"),
        ("collect_prod.dest_path", "Путь сбора объектов для PROD"),
    ]),
    ("VSS", [
        ("vss.db_path", "Путь к БД VSS (srcsafe.ini)"),
        ("vss.user", "Пользователь VSS"),
        ("vss.project", "Объект VSS по умолчанию"),
    ]),
    ("Jira", [
        ("jira.jira_email", "E-mail Jira"),
    ]),
]
_SETTINGS_PWD_FIELDS = [
    ("pwd_sybase", "Пароль синхбазы (пусто — не менять)"),
    ("pwd_vss", "Пароль VSS (пусто — не менять)"),
]


def build_settings_ui(app):
    """Панель Настроек: пути/параметры проекта + два поля пароля (маска)."""
    tk = app.tk
    for section, fields in _SETTINGS_FIELDS:
        app._add_label(section)
        for key, label in fields:
            cur = _cfg_get(mc.load_config(), key)
            if isinstance(cur, bool):
                cur = "true" if cur else "false"
            app._add_field(key, label, default="" if cur is None else str(cur))
    app._add_label("Пароли (сохраняются в config, шифрование AES-256)")
    for name, label in _SETTINGS_PWD_FIELDS:
        app._add_label(label)
        w = tk.Entry(app.params_panel, font=("Segoe UI", 10), show="•", bd=1,
                     relief="solid", highlightbackground=C_BORDER)
        w.pack(fill="x", pady=(1, 0), ipady=3)
        w._field_name = name
        app.reg["fld_" + name] = w
        app.fields.append((name, "text", w, False))


def _cfg_get(cfg, dotted):
    cur = cfg
    for part in dotted.split("."):
        if not isinstance(cur, dict) or part not in cur:
            return None
        cur = cur[part]
    return cur


def _cfg_set(cfg, dotted, value):
    parts = dotted.split(".")
    cur = cfg
    for part in parts[:-1]:
        cur = cur.setdefault(part, {})
    cur[parts[-1]] = value


def save_settings_ui(app, params):
    """Сохранение Настроек (порт Save-Settings): config.json + история."""
    cfg = mc.load_config(force=True)
    changed = []
    for section, fields in _SETTINGS_FIELDS:
        for key, _label in fields:
            if key not in params:
                continue
            new_val = (params.get(key) or "").strip()
            if not new_val:
                continue
            old = _cfg_get(cfg, key)
            if old == new_val:
                continue
            if isinstance(old, bool):
                new_val = (new_val.lower() in ("1", "true", "yes", "да"))
            _cfg_set(cfg, key, new_val)
            changed.append((key, "" if "password" in key else str(old), str(new_val)))
    # пароли — только если введены, шифрование тем же мастер-ключом
    pwd_result = []
    enc_cfg = {"pwd_sybase": ("sybase", "password_encrypted"),
               "pwd_vss": ("vss", "password_encrypted")}
    for name, _label in _SETTINGS_PWD_FIELDS:
        raw = (params.get(name) or "").strip()
        if not raw:
            continue
        key = mc.get_master_key(cfg)
        if not key:
            raise RuntimeError("мастер-ключ недоступен — пароль не сохранён")
        mc.add_secret(raw)
        holder, field = enc_cfg[name]
        _cfg_set(cfg, "%s.%s" % (holder, field), mc.encrypt_password(raw, key))
        pwd_result.append("%s=***" % field)
        changed.append(("%s.%s" % (holder, field), "***", "***"))
    mc.save_config(cfg)
    # история изменений (порт Add-SettingsHistory)
    try:
        hist_path = os.path.join(dc.PROJECT_ROOT, "config", "settings_history.json")
        history = []
        if os.path.exists(hist_path):
            with io.open(hist_path, encoding="utf-8-sig") as fh:
                history = json.load(fh) or []
        stamp = __import__("datetime").datetime.now().isoformat(timespec="seconds")
        for param, old_v, new_v in changed:
            history.insert(0, {"timestamp": stamp, "parameter": param,
                               "old_value": old_v, "new_value": new_v})
        history = history[:50]
        with io.open(hist_path, "w", encoding="utf-8", newline="\n") as fh:
            json.dump(history, fh, ensure_ascii=False, indent=2)
    except Exception as e:
        app.journal.warn("settings history: %s" % e)
    lines = ["Настройки сохранены: %s" % mc.CONFIG_PATH]
    if changed:
        lines.append("Изменено параметров: %d" % len(changed))
        for param, _o, _n in changed:
            lines.append("  %s" % param)
    else:
        lines.append("Изменений нет")
    if pwd_result:
        lines.append("Пароли обновлены: %s" % ", ".join(pwd_result))
    return "\n".join(lines)
