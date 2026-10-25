#!/usr/bin/env python3
# -*- coding: utf-8 -*-
r"""create_screenshots.py — Создание базовых скриншотов GUI (замена create_screenshots.ps1).

Упрощённый вариант: запускает selftest, затем GUI для ручного создания скриншотов.
Журналы: C:\AIS\AI\Prod\logs\do\create_screenshots\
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
LOGS_DO_DIR = os.path.join(PROJECT_ROOT, "logs", "do", "create_screenshots")


def ensure_dirs():
    Path(SCREENSHOT_DIR).mkdir(parents=True, exist_ok=True)
    Path(LOGS_DO_DIR).mkdir(parents=True, exist_ok=True)


def run_selftest(pythonw):
    """Прогон --selftest для проверки GUI."""
    cmd = [pythonw, GUI_PYW, "--selftest", "--journal-dir", LOGS_DO_DIR]
    print(f"[INFO] Запуск selftest: {' '.join(cmd)}")
    result = subprocess.run(cmd, capture_output=True, text=True, encoding="utf-8")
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


def launch_gui(pythonw):
    """Запуск GUI в фоне."""
    cmd = [pythonw, GUI_PYW, "--journal-dir", LOGS_DO_DIR]
    print(f"[INFO] Запуск GUI: {' '.join(cmd)}")
    proc = subprocess.Popen(cmd, creationflags=subprocess.CREATE_NO_WINDOW)
    return proc


def print_guide():
    print("\n" + "=" * 60)
    print("=== СОЗДАНИЕ СКРИНШОТОВ GUI ===")
    print(f"Папка для скриншотов: {SCREENSHOT_DIR}")
    print("")
    print("Рекомендуемые скриншоты:")
    print("  1. gui_main_window.png       - главное окно с выбранной операцией")
    print("  2. gui_password_visible.png  - поле пароля (нажат Show)")
    print("  3. gui_password_hidden.png   - поле пароля (нажат Hide)")
    print("  4. gui_compare_verify.png    - операция Compare & Verify с чекбоксами")
    print("  5. gui_running.png           - выполнение скрипта с выводом")
    print("")
    print("Действия:")
    print("  1. Дождитесь появления окна 'AIS Release Preparation'")
    print("  2. Сделайте скриншоты (Win+Shift+S или PrintScreen)")
    print("  3. Сохраните файлы в папку выше с указанными именами")
    print("  4. Закройте окно GUI")
    print("=" * 60 + "\n")


def check_results():
    shots = [
        "gui_main_window.png",
        "gui_password_visible.png",
        "gui_password_hidden.png",
        "gui_compare_verify.png",
        "gui_running.png",
    ]
    print("Проверка результатов:")
    ok = 0
    for name in shots:
        path = Path(SCREENSHOT_DIR) / name
        if path.exists():
            print(f"  [OK] {name}")
            ok += 1
        else:
            print(f"  [--] {name} (не создан)")
    print(f"\nИтого: {ok}/{len(shots)} скриншотов")
    return ok


def main():
    parser = argparse.ArgumentParser(description="Создание скриншотов GUI")
    parser.add_argument("--no-selftest", action="store_true", help="Пропустить selftest")
    parser.add_argument("--auto-close", type=int, default=0, help="Автозакрытие GUI через N секунд (0=нет)")
    parser.add_argument("--pythonw", default=None, help="Путь к pythonw.exe")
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

    if not args.no_selftest:
        run_selftest(pythonw)

    print_guide()
    proc = launch_gui(pythonw)
    time.sleep(3)

    if args.auto_close > 0:
        print(f"[INFO] Автозакрытие через {args.auto_close} сек...")
        time.sleep(args.auto_close)
        if proc.poll() is None:
            proc.terminate()
    else:
        print("[INFO] Ожидание закрытия окна пользователем...")
        try:
            proc.wait()
        except KeyboardInterrupt:
            print("\n[INFO] Прервано")
        finally:
            if proc.poll() is None:
                proc.terminate()

    check_results()
    print("[DONE] Готово")
    return 0


if __name__ == "__main__":
    sys.exit(main())