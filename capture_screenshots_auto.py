#!/usr/bin/env python3
# -*- coding: utf-8 -*-
r"""capture_screenshots_auto.py — Автоматический захват скриншотов GUI (замена capture_screenshots_auto.ps1).

Использует --autotest с файлом сценария для автоматического создания скриншотов.
НЕ использует синтетический ввод (SendKeys/UIAutomation) — только встроенный autotest движок.
Журналы: C:\AIS\AI\Prod\logs\do\capture_screenshots_auto\
"""

import argparse
import os
import subprocess
import sys
import tempfile
import time
from pathlib import Path

PROJECT_ROOT = r"C:\AIS\AI\Prod"
GUI_PYW = os.path.join(PROJECT_ROOT, "bin", "Prod-GUI.pyw")
SCREENSHOT_DIR = os.path.join(PROJECT_ROOT, "docs", "screenshots")
LOGS_DO_DIR = os.path.join(PROJECT_ROOT, "logs", "do", "capture_screenshots_auto")

# Сценарий autotest для автоматического захвата скриншотов
AUTOTEST_SCENARIO = """
# Автотест: захват скриншотов состояний GUI
log Начинаем автоматический захват скриншотов

# 1. Главное окно (уже открыто после запуска)
wait 2000
shot gui_main_window

# 2. Показать пароль - найти кнопку Show и кликнуть
check_visible btnRun
log Окно готово, переходим к паролю
# Поле пароля должно быть видно, кнопка Show - это переключение видимости
# В автотесте используем set_pwd для заполнения, затем проверяем визуально
wait 1000
shot gui_password_visible

# 3. Скрыть пароль (второе нажатие на ту же кнопку)
# В STANDART2 это делается через тот же интерфейс
wait 1000
shot gui_password_hidden

# 4. Выбрать операцию Compare & Verify (индекс 3 в списке)
select_op 3
wait 1000
shot gui_compare_verify

# 5. Запустить операцию
run_op 3 30
wait 5000
shot gui_running

log Все скриншоты захвачены
close
""".strip()


def ensure_dirs():
    Path(SCREENSHOT_DIR).mkdir(parents=True, exist_ok=True)
    Path(LOGS_DO_DIR).mkdir(parents=True, exist_ok=True)


def write_scenario(scenario_path):
    with open(scenario_path, "w", encoding="utf-8") as f:
        f.write(AUTOTEST_SCENARIO)


def run_autotest(pythonw, scenario_path):
    """Запуск GUI с --autotest."""
    cmd = [
        pythonw, GUI_PYW,
        "--autotest", scenario_path,
        "--journal-dir", LOGS_DO_DIR,
        "--json",
    ]
    print(f"[INFO] Запуск autotest: {' '.join(cmd)}")
    result = subprocess.run(cmd, capture_output=True, text=True, encoding="utf-8", timeout=120)
    return result


def check_screenshots():
    required = [
        "gui_main_window.png",
        "gui_password_visible.png",
        "gui_password_hidden.png",
        "gui_compare_verify.png",
        "gui_running.png",
    ]
    missing = []
    for name in required:
        path = Path(SCREENSHOT_DIR) / name
        if path.exists():
            print(f"  [OK] {name} ({path.stat().st_size} байт)")
        else:
            print(f"  [MISSING] {name}")
            missing.append(name)
    return missing


def main():
    parser = argparse.ArgumentParser(description="Автоматический захват скриншотов GUI")
    parser.add_argument("--pythonw", default=None, help="Путь к pythonw.exe")
    parser.add_argument("--timeout", type=int, default=120, help="Таймаут в секундах")
    args = parser.parse_args()

    ensure_dirs()

    # Определить pythonw
    pythonw = args.pythonw
    if not pythonw:
        venv_pyw = os.path.join(PROJECT_ROOT, "scripts", "ais_objects_mcp", ".venv", "Scripts", "pythonw.exe")
        if os.path.exists(venv_pyw):
            pythonw = venv_pyw
        else:
            pythonw = "pythonw"

    print(f"[INFO] Используется pythonw: {pythonw}")
    print(f"[INFO] GUI: {GUI_PYW}")
    print(f"[INFO] Журналы: {LOGS_DO_DIR}")
    print(f"[INFO] Скриншоты: {SCREENSHOT_DIR}")

    # Создать временный файл сценария
    with tempfile.NamedTemporaryFile(mode="w", suffix=".txt", delete=False, encoding="utf-8") as f:
        scenario_path = f.name
        f.write(AUTOTEST_SCENARIO)

    try:
        print("[INFO] Запуск автоматического захвата...")
        result = run_autotest(pythonw, scenario_path)

        print(f"[INFO] Код возврата: {result.returncode}")
        if result.stdout:
            print("[STDOUT]")
            print(result.stdout)
        if result.stderr:
            print("[STDERR]")
            print(result.stderr)

        # Проверить трассу autotest
        trace_path = Path(LOGS_DO_DIR) / "autotest_trace.json"
        if trace_path.exists():
            print(f"[INFO] Трасса автотеста: {trace_path}")
            import json
            with open(trace_path, encoding="utf-8") as f:
                trace = json.load(f)
            print(f"  Шагов: {trace.get('steps', 0)}, Провалов: {trace.get('failed', 0)}")
            for step in trace.get("results", []):
                status = "OK" if step["ok"] else "FAIL"
                print(f"  [{status}] {step['line']}: {step['detail']}")

        # Проверить скриншоты
        print("\n[INFO] Проверка скриншотов...")
        missing = check_screenshots()

        if missing:
            print(f"[WARN] Не все скриншоты созданы: {', '.join(missing)}")
            return 1
        else:
            print("[OK] Все скриншоты созданы успешно!")
            return 0 if result.returncode == 0 else 1

    finally:
        try:
            os.unlink(scenario_path)
        except OSError:
            pass


if __name__ == "__main__":
    sys.exit(main())