#!/usr/bin/env python3
# -*- coding: utf-8 -*-
r"""test_gui_automation.py — Автоматизированный тест GUI (замена test_gui_automation.ps1).

Использует встроенный --autotest движок (СТАНДАРТ3) для тестирования:
- поиск окна и элементов
- выбор операции
- заполнение полей
- нажатие кнопки Выполнить
- проверка результата

НЕ использует синтетический ввод (SendKeys/UIAutomation.click) — только autotest API.
Журналы: C:\AIS\AI\Prod\logs\do\test_gui_automation\
"""

import argparse
import json
import os
import subprocess
import sys
import tempfile
import time
from pathlib import Path

PROJECT_ROOT = r"C:\AIS\AI\Prod"
GUI_PYW = os.path.join(PROJECT_ROOT, "bin", "Prod-GUI.pyw")
LOGS_DO_DIR = os.path.join(PROJECT_ROOT, "logs", "do", "test_gui_automation")

# Полный сценарий autotest, повторяющий логику test_gui_automation.ps1
AUTOTEST_SCENARIO = """
# Автотест: полная проверка GUI (порт test_gui_automation.ps1)
log ==== НАЧАЛО ТЕСТА GUI ====

# 1. Проверка, что окно построено
check_visible cmbOp
check_visible btnRun
check_visible btnExit
check_visible btnHistory
log Окно и базовые элементы найдены

# 2. Проверить количество операций (ожидаем >= 18)
expect_ops 18
log Операций: достаточно

# 3. Выбрать операцию "Compare & Verify" (индекс 3)
select_op 3
wait 500
check_fields
log Операция Compare & Verify выбрана, поля построены

# 4. Заполнить поле Task Name (fld_TaskName)
set_text fld_TaskName=SYBASE-19337
wait 200
log Task Name заполнен

# 5. Заполнить пароль (pwdField)
set_pwd sqlsql
wait 200
log Пароль заполнен

# 6. Проверить видимость кнопки Выполнить
check_visible btnRun
log Кнопка Выполнить доступна

# 7. Запустить операцию (индекс 3, таймаут 60 сек)
run_op 3 60
wait 65000

# 8. Проверить, что операция завершилась (кнопка снова активна)
check_visible btnRun
log Операция завершена, кнопка активна

# 9. Проверить результат в выводе
expect_output Успешно
log Результат содержит 'Успешно'

# 10. Скриншот финального состояния
shot gui_test_final

log ==== ТЕСТ ЗАВЕРШЁН УСПЕШНО ====
close
""".strip()


def ensure_dirs():
    Path(LOGS_DO_DIR).mkdir(parents=True, exist_ok=True)


def run_selftest(pythonw):
    """Запуск --selftest перед автотестом."""
    cmd = [pythonw, GUI_PYW, "--selftest", "--journal-dir", LOGS_DO_DIR]
    print(f"[INFO] Selftest: {' '.join(cmd)}")
    result = subprocess.run(cmd, capture_output=True, text=True, encoding="utf-8", timeout=60)
    if result.returncode == 0:
        print("[OK] Selftest пройден")
        return True
    else:
        print(f"[FAIL] Selftest упал (code={result.returncode})")
        if result.stdout:
            print(result.stdout)
        if result.stderr:
            print(result.stderr)
        return False


def run_autotest(pythonw, scenario_path, timeout):
    """Запуск GUI с --autotest."""
    cmd = [
        pythonw, GUI_PYW,
        "--autotest", scenario_path,
        "--journal-dir", LOGS_DO_DIR,
        "--json",
    ]
    print(f"[INFO] Autotest (timeout={timeout}s): {' '.join(cmd)}")
    try:
        result = subprocess.run(cmd, capture_output=True, text=True, encoding="utf-8", timeout=timeout)
        return result
    except subprocess.TimeoutExpired as e:
        print(f"[ERROR] Таймаут {timeout} сек")
        return e


def parse_trace(trace_path):
    """Распарсить autotest_trace.json и вывести сводку."""
    if not trace_path.exists():
        print("[WARN] Трасса не найдена")
        return None
    try:
        with open(trace_path, encoding="utf-8") as f:
            trace = json.load(f)
        print(f"\n=== ТРАССА АВТОТЕСТА ===")
        print(f"Сценарий: {trace.get('scenario')}")
        print(f"Журнал: {trace.get('journal')}")
        print(f"Шагов: {trace.get('steps', 0)}")
        print(f"Провалов: {trace.get('failed', 0)}")
        print(f"Код возврата: {trace.get('code')}")
        print(f"Длительность: {trace.get('duration_s', 0)} сек")
        print(f"Время: {trace.get('at')}")
        print()
        for step in trace.get("results", []):
            status = "OK" if step["ok"] else "FAIL"
            print(f"  [{status}] Шаг {step['step']}: {step['line']}")
            if step["detail"]:
                print(f"       -> {step['detail']}")
        return trace
    except Exception as e:
        print(f"[ERROR] Ошибка чтения трассы: {e}")
        return None


def main():
    parser = argparse.ArgumentParser(description="Автоматизированный тест GUI")
    parser.add_argument("--no-selftest", action="store_true", help="Пропустить selftest")
    parser.add_argument("--timeout", type=int, default=90, help="Таймаут автотеста (сек)")
    parser.add_argument("--pythonw", default=None, help="Путь к pythonw.exe")
    parser.add_argument("--scenario", default=None, help="Путь к кастомному файлу сценария")
    args = parser.parse_args()

    ensure_dirs()

    pythonw = args.pythonw
    if not pythonw:
        venv_pyw = os.path.join(PROJECT_ROOT, "scripts", "ais_objects_mcp", ".venv", "Scripts", "pythonw.exe")
        if os.path.exists(venv_pyw):
            pythonw = venv_pyw
        else:
            pythonw = "pythonw"

    print(f"[INFO] pythonw: {pythonw}")
    print(f"[INFO] GUI: {GUI_PYW}")
    print(f"[INFO] Журналы: {LOGS_DO_DIR}")

    # 1. Selftest
    if not args.no_selftest:
        if not run_selftest(pythonw):
            print("[WARN] Selftest не прошёл, продолжаем...")

    # 2. Подготовить сценарий
    if args.scenario:
        scenario_path = args.scenario
        print(f"[INFO] Используем кастомный сценарий: {scenario_path}")
    else:
        with tempfile.NamedTemporaryFile(mode="w", suffix=".txt", delete=False, encoding="utf-8") as f:
            scenario_path = f.name
            f.write(AUTOTEST_SCENARIO)
        print(f"[INFO] Временный сценарий: {scenario_path}")

    # 3. Запуск автотеста
    try:
        result = run_autotest(pythonw, scenario_path, args.timeout)

        if isinstance(result, subprocess.TimeoutExpired):
            print("[FAIL] Автотест не завершился в отведённое время")
            return 1

        print(f"\n[INFO] Код возврата: {result.returncode}")
        if result.stdout:
            print("[STDOUT]")
            print(result.stdout)
        if result.stderr:
            print("[STDERR]")
            print(result.stderr)

        # 4. Анализ трассы
        trace_path = Path(LOGS_DO_DIR) / "autotest_trace.json"
        trace = parse_trace(trace_path)

        # 5. Итог
        if trace and trace.get("failed", 0) == 0 and result.returncode == 0:
            print("\n[OK] ВСЕ ТЕСТЫ ПРОЙДЕНЫ")
            return 0
        else:
            failed = trace.get("failed", 0) if trace else -1
            print(f"\n[FAIL] ТЕСТЫ НЕ ПРОЙДЕНЫ (провалов: {failed}, код: {result.returncode})")
            return 1

    finally:
        if not args.scenario:
            try:
                os.unlink(scenario_path)
            except OSError:
                pass


if __name__ == "__main__":
    sys.exit(main())