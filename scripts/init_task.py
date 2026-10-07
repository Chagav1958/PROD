#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""init_task.py — создание структуры папок задачи (Python-замена Init-Task.ps1).

Правило AGENTS.md (TASK): логику из .ps1 переносим на Python — .ps1 не расширяем.

ОТЛИЧИЕ от Init-Task.ps1 (это и есть исправление нарушения):
  - имена папок Git_/Test_/Ready_ формируются ЕДИНОЙ утилитой
    scripts\\gen_pkg_dir.py из ТЕКУЩИХ даты+времени системы →
    единый формат <Префикс>_YYYY_MM_DD__hh_mm (например Test_2026_09_28__14_30).
    Никаких дат «из головы» и папок без времени.

Использование:
  python scripts\\init_task.py <TaskName> [--sql usp_x fn_y ...] [--pb w_x d_y ...]
          [--root C:\\AIS\\1 Release]

Что создаётся (в папке задачи по правилу TASK п.0/0a):
  Git_YYYY_MM_DD__hh_mm\\  (SQL\\<Type>\\..., PB\\<lib>\\... — если указаны объекты)
  Test_YYYY_MM_DD__hh_mm\\
  Ready_YYYY_MM_DD__hh_mm\\
  Describe\\  (+ шаблон <объект>.txt для каждого объекта)
"""
import argparse
import json
import os
import shutil
import subprocess
import sys

PROD = r"C:\AIS\AI\Prod"
SCRIPTS = os.path.join(PROD, "scripts")
GEN = os.path.join(SCRIPTS, "gen_pkg_dir.py")
CONFIG = os.path.join(PROD, "config", "config.json")
SQL_BAT = os.path.join(PROD, "bin", "SQL_exp_single.bat")
FIX_HEX = os.path.join(SCRIPTS, "Fix-HexEncoding.ps1")


def gen_name(prefix):
    """Имя папки через ЕДИНУЮ утилиту gen_pkg_dir.py (текущие дата+время)."""
    r = subprocess.run(
        [sys.executable, GEN, prefix],
        capture_output=True, text=True, encoding="utf-8", errors="replace",
    )
    out = (r.stdout or "").strip()
    if r.returncode != 0 or not out:
        raise RuntimeError("gen_pkg_dir.py %s -> rc=%s: %s" % (prefix, r.returncode, r.stderr or r.stdout))
    return out


def find_task_dir(root, task):
    """Правило TASK п.0a: сначала папка <имя>_*, иначе <имя>."""
    if not os.path.isdir(root):
        raise RuntimeError("Нет корня задач: %s" % root)
    candidates = sorted(
        d for d in os.listdir(root)
        if os.path.isdir(os.path.join(root, d)) and d.startswith(task)
    )
    if candidates:
        return os.path.join(root, candidates[-1])
    return os.path.join(root, task)


def load_config():
    with open(CONFIG, "r", encoding="utf-8-sig") as f:
        return json.load(f)


def sql_type(obj):
    if obj.startswith("fn_"):
        return "Function"
    if obj.startswith("td_"):
        return "Trigger"
    if obj.startswith("v_"):
        return "View"
    return "Procedure"


def sql_dir_name(t):
    return {"Function": "Functions", "Trigger": "Triggers", "View": "Views"}.get(t, "Procedure")


def export_sql(git_dir, sql_objects, server, db):
    if not sql_objects:
        return
    sql_git = os.path.join(git_dir, "SQL")
    os.makedirs(sql_git, exist_ok=True)
    print("--- Экспорт SQL из %s ---" % server)
    for obj in sql_objects:
        t = sql_type(obj)
        type_dir = os.path.join(sql_git, t)
        os.makedirs(type_dir, exist_ok=True)
        print("  Экспорт: %s (%s)" % (obj, t))
        subprocess.run(
            '"%s" %s %s %s %s sqlsql' % (SQL_BAT, t, obj, server, db),
            shell=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
        )
        src = os.path.join(PROD, "BD", server, db, sql_dir_name(t), obj + ".sql")
        if os.path.isfile(src):
            shutil.copy2(src, os.path.join(type_dir, obj + ".sql"))
            print("    -> %s\\%s.sql" % (type_dir, obj))
        else:
            print("    НЕ НАЙДЕН: %s" % src)


def copy_pb(git_dir, pb_objects, cur_dir, main_dir):
    if not pb_objects:
        return
    pb_git = os.path.join(git_dir, "PB")
    os.makedirs(pb_git, exist_ok=True)
    print("--- Копирование PB ---")
    for obj in pb_objects:
        found = None
        for src_dir in (cur_dir, main_dir):
            if not src_dir or not os.path.isdir(src_dir):
                continue
            for root, _dirs, files in os.walk(src_dir):
                for f in files:
                    if f.startswith(obj + "."):
                        found = os.path.join(root, f)
                        break
                if found:
                    break
            if found:
                break
        if found:
            lib = os.path.basename(os.path.dirname(os.path.dirname(found))) or "?"
            lib_dir = os.path.join(pb_git, lib)
            os.makedirs(lib_dir, exist_ok=True)
            shutil.copy2(found, os.path.join(lib_dir, os.path.basename(found)))
            print("  %s -> PB\\%s\\%s" % (obj, lib, os.path.basename(found)))
        else:
            print("  %s : НЕ НАЙДЕН в PB_Current / PB_Main" % obj)


def fix_hex(pb_git_dir):
    """Вызов существующей утилиты Fix-HexEncoding.ps1 (HEX-защита рус. текста)."""
    if not os.path.isdir(pb_git_dir) or not any(os.listdir(pb_git_dir)):
        return
    subprocess.run(
        ["powershell", "-NoLogo", "-ExecutionPolicy", "RemoteSigned",
         "-File", FIX_HEX, "-Path", pb_git_dir, "-Recurse", "-Quiet"],
        shell=False,
    )


def describe_templates(desc_dir, objects, task):
    os.makedirs(desc_dir, exist_ok=True)
    for obj in sorted(set(objects)):
        df = os.path.join(desc_dir, obj + ".txt")
        if os.path.exists(df):
            continue
        t = "SQL-процедура" if obj.startswith("usp_") else \
            "SQL-функция" if obj.startswith("fn_") else \
            "PB-окно" if obj.startswith("w_") else \
            "PB-UserObject" if obj.startswith("u_") else \
            "PB-DataWindow" if obj.startswith("d_") else \
            "объект"
        tmpl = "Объект: %s\r\nТип: %s\r\nЗадача: %s\r\n\r\nЧто изменено:\r\n\r\nПричина:\r\n" % (obj, t, task)
        with open(df, "w", encoding="utf-8-sig", newline="") as f:
            f.write(tmpl)
        print("  Describe\\%s.txt — создан" % obj)


def main():
    ap = argparse.ArgumentParser(description="Создание структуры папок задачи (правило TASK)")
    ap.add_argument("task", help="Имя задачи (SYBASE-*/SUPRT-* и т.п.)")
    ap.add_argument("--sql", nargs="*", default=[], help="SQL-объекты для выгрузки")
    ap.add_argument("--pb", nargs="*", default=[], help="PB-объекты для копирования")
    ap.add_argument("--root", default=r"C:\AIS\1 Release", help="Корень задач")
    args = ap.parse_args()

    try:
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    except Exception:
        pass

    task = args.task.strip()
    if not task:
        print("Ошибка: не указано имя задачи"); return 2

    cfg = load_config()
    task_path = find_task_dir(args.root, task)
    os.makedirs(task_path, exist_ok=True)

    # Единая генерация имён: ТЕКУЩИЕ дата+время.
    git_name = gen_name("Git")
    test_name = gen_name("Test")
    ready_name = gen_name("Ready")
    git_dir = os.path.join(task_path, git_name)
    test_dir = os.path.join(task_path, test_name)
    ready_dir = os.path.join(task_path, ready_name)
    desc_dir = os.path.join(task_path, "Describe")
    for d in (git_dir, test_dir, ready_dir, desc_dir):
        os.makedirs(d, exist_ok=True)

    paths = cfg.get("paths", {})
    sql_server = paths.get("bd_current_server", "dev_golden")
    sql_db = paths.get("bd_database", "golden")
    pb_cur = paths.get("pb_current_source", "")
    pb_main = paths.get("pb_main_source", "")

    export_sql(git_dir, args.sql, sql_server, sql_db)
    pb_git = os.path.join(git_dir, "PB")
    copy_pb(git_dir, args.pb, pb_cur, pb_main)
    fix_hex(pb_git)
    describe_templates(desc_dir, list(args.sql) + list(args.pb), task)

    print()
    print("=== ГОТОВО ===")
    print("Git_:   %s" % git_dir)
    print("Test_:  %s" % test_dir)
    print("Ready_: %s" % ready_dir)
    print("Describe: %s" % desc_dir)
    return 0


if __name__ == "__main__":
    sys.exit(main())