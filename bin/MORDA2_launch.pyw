# -*- coding: utf-8 -*-
"""Лаунчер МОРДА2: запуск через dotnet (без .exe), без окна консоли.

Если MORDA2.dll отсутствует или повреждён (антивирус), восстанавливает
дистрибутив из архива MORDA2_dist.zip в %LOCALAPPDATA%\MORDA2\app.
"""
import os
import sys
import subprocess
import zipfile

APP_DIR = r"C:\AIS\AI\Prod\bin\MORDA2_CSharp"
DLL_PATH = os.path.join(APP_DIR, "MORDA2.dll")
ZIP_PATH = r"C:\AIS\AI\Prod\bin\MORDA2_dist.zip"
FALLBACK_DIR = os.path.join(
    os.environ.get("LOCALAPPDATA", r"C:\Temp"), "MORDA2", "app")
MIN_DLL_SIZE = 100 * 1024
CREATE_NO_WINDOW = 0x08000000


def dll_ok(folder):
    path = os.path.join(folder, "MORDA2.dll")
    return os.path.exists(path) and os.path.getsize(path) >= MIN_DLL_SIZE


def restore_from_zip():
    os.makedirs(FALLBACK_DIR, exist_ok=True)
    if not os.path.exists(ZIP_PATH):
        return None
    with zipfile.ZipFile(ZIP_PATH) as archive:
        archive.extractall(FALLBACK_DIR)
    # В архиве намеренно нет appsettings.json (конфиг машины и секреты):
    # после восстановления берём настройки текущего компьютера.
    target = os.path.join(FALLBACK_DIR, "appsettings.json")
    source = os.path.join(APP_DIR, "appsettings.json")
    if not os.path.exists(target) and os.path.exists(source):
        import shutil
        shutil.copy2(source, target)
    return FALLBACK_DIR if dll_ok(FALLBACK_DIR) else None


def resolve_folder():
    if dll_ok(APP_DIR):
        return APP_DIR
    restored = restore_from_zip()
    return restored if restored else APP_DIR


def main():
    folder = resolve_folder()
    command = ["dotnet", os.path.join(folder, "MORDA2.dll")] + sys.argv[1:]
    subprocess.Popen(
        command,
        cwd=folder,
        creationflags=CREATE_NO_WINDOW,
        close_fds=True)
    return 0


if __name__ == "__main__":
    sys.exit(main())
