#!/usr/bin/env python3
# -*- coding: utf-8 -*-
r"""capture_screenshots.py — Ручной захват скриншотов GUI (замена capture_screenshots.ps1).

Запускает МОРДА (Prod-GUI.pyw) и показывает инструкции для ручного создания скриншотов.
Использует контракт СТАНДАРТ3: --selftest для проверки работоспособности.
Журналы: C:\AIS\AI\Prod\logs\do\capture_screenshots\
"""

import argparse
import os
import subprocess
import sys
import time
from pathlib import Path

PROJECT_ROOT = r"C:\AIS\AI\Prod"
GUI_PYW = os.path.join(PROJECT_ROOT, "bin", "Prod-GUI.pyw")
SCREENSHOT_DIR = os.path.join(PROJECT_ROOT, "docs", "screenshots")
LOGS_DO_DIR = os.path.join(PROJECT_ROOT, "logs", "do", "capture_screenshots")

REQUIRED_SHOTS = [
    "gui_main_window.png",
    "gui_password_visible.png",
    "gui_password_hidden.png",
    "gui_compare_verify.png",
    "gui_running.png",
]


def ensure_dirs():
    Path(SCREENSHOT_DIR).mkdir(parents=True, exist_ok=True)
    Path(LOGS_DO_DIR).mkdir(parents=True, exist_ok=True)


def run_selftest(pythonw):
    """Прогон --selftest для проверки GUI без окна."""
    cmd = [pythonw, GUI_PYW, "--selftest", "--journal-dir", LOGS_DO_DIR]
    print(f"[INFO] Запуск selftest: {' '.join(cmd)}")
    result = subprocess.run(cmd, capture_output=True, text=True, encoding="utf-8")
    if result.returncode == 0:
        print("[OK] Selftest пройден")
        return True
    else:
        print(f"[FAIL] Selftest упал (code={result.returncode})")
        print(result.stdout)
        print(result.stderr)
        return False


def launch_gui(pythonw):
    """Запуск GUI в фоне (pythonw — без консоли)."""
    cmd = [pythonw, GUI_PYW, "--journal-dir", LOGS_DO_DIR]
    print(f"[INFO] Запуск GUI: {' '.join(cmd)}")
    proc = subprocess.Popen(cmd, creationflags=subprocess.CREATE_NO_WINDOW)
    return proc


def print_instructions():
    print("\n" + "=" * 60)
    print("=== РУЧНОЙ ЗАХВАТ СКРИНШОТОВ ===")
    print(f"Скриншоты сохранять в: {SCREENSHOT_DIR}")
    print("")
    print("Необходимые скриншоты:")
    for i, name in enumerate(REQUIRED_SHOTS, 1):
        print(f"  {i}. {name}")
    print("")
    print("Инструкции:")
    print("  1. Дождитесь появления окна 'AIS Release Preparation'")
    print("  2. Скриншот главного окна -> gui_main_window.png")
    print("  3. Нажмите кнопку 'Show' у пароля -> gui_password_visible.png")
    print("  4. Нажмите 'Hide' -> gui_password_hidden.png")
    print("  5. В ComboBox выберите 'Compare & Verify' -> gui_compare_verify.png")
    print("  6. Нажмите 'Выполнить' и дождитесь вывода -> gui_running.png")
    print("  7. Закройте окно GUI когда закончите")
    print("=" * 60 + "\n")


def check_existing_shots():
    print("Проверка существующих скриншотов:")
    missing = []
    for name in REQUIRED_SHOTS:
        path = Path(SCREENSHOT_DIR) / name
        if path.exists():
            print(f"  [OK] {name} ({path.stat().st_size} байт)")
        else:
            print(f"  [MISSING] {name}")
            missing.append(name)
    if missing:
        print(f"\nОтсутствуют: {', '.join(missing)}")
    else:
        print("\nВсе скриншоты на месте!")
    return missing


def main():
    parser = argparse.ArgumentParser(description="Ручной захват скриншотов GUI")
    parser.add_argument("--no-selftest", action="store_true", help="Пропустить selftest")
    parser.add_argument("--check-only", action="store_true", help="Только проверить наличие скриншотов")
    parser.add_argument("--pythonw", default=None, help="Путь к pythonw.exe")
    args = parser.parse_args()

    ensure_dirs()

    if args.check_only:
        check_existing_shots()
        return 0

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

    # 1. Selftest
    if not args.no_selftest:
        if not run_selftest(pythonw):
            print("[WARN] Selftest не прошёл, но продолжаем...")

    # 2. Запуск GUI
    print_instructions()
    proc = launch_gui(pythonw)

    # 3. Дать время на запуск
    print("[INFO] Ожидание запуска GUI (3 сек)...")
    time.sleep(3)

    # 4. Ждать завершения процесса (пользователь закроет окно)
    print("[INFO] GUI запущен. Сделайте скриншоты, затем закройте окно.")
    try:
        proc.wait()
    except KeyboardInterrupt:
        print("\n[INFO] Прервано пользователем")
    finally:
        if proc.poll() is None:
            proc.terminate()

    # 5. Проверка результата
    print("\n[INFO] GUI закрыт. Проверка скриншотов...")
    missing = check_existing_shots()

    if missing:
        print(f"[WARN] Не все скриншоты созданы. Отсутствуют: {', '.join(missing)}")
        return 1
    else:
        print("[OK] Все скриншоты созданы успешно!")
        return 0


if __name__ == "__main__":
    sys.exit(main())