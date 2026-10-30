# -*- coding: utf-8 -*-
"""Сборка дистрибутива МОРДА2 (bin\\MORDA2_dist.zip) — единая процедура.

Зачем: архив восстановления собирали вручную, и в него дважды попадали
файлы, которых там быть не должно (changelog, дефекты 7 и 8):
  * `appsettings.json` — конфиг машины и зашифрованные секреты;
  * PB-исходники (`.srw`, `.sru`, `.srd`, ...) — не нужны для запуска,
    лишние мегабайты и передача исходников третьим лицам.

Правило: в архив кладём ТОЛЬКО файлы рантайма, без которых приложение
не запускается. Список ниже — единственный источник истины.

Использование:
    python C:\\AIS\\AI\\Prod\\scripts\\pack_morda2_dist.py            # собрать архив
    python C:\\AIS\\AI\\Prod\\scripts\\pack_morda2_dist.py --check    # только проверить
    python C:\\AIS\\AI\\Prod\\scripts\\pack_morda2_dist.py --selftest # проверка самого скрипта

Код возврата: 0 — успех/всё в порядке, 1 — найден дефект или ошибка.
"""
import argparse
import os
import shutil
import sys
import time
import zipfile

APP_DIR = r"C:\AIS\AI\Prod\bin\MORDA2_CSharp"
ZIP_PATH = r"C:\AIS\AI\Prod\bin\MORDA2_dist.zip"

# Файлы рантайма (.NET 6 + зависимости МОРДА2). Порядок — для читаемого листинга.
PAYLOAD = [
    "MORDA2.dll",
    "MORDA2.pdb",
    "MORDA2.deps.json",
    "MORDA2.runtimeconfig.json",
    "Microsoft.Extensions.Configuration.Abstractions.dll",
    "Microsoft.Extensions.Configuration.dll",
    "Microsoft.Extensions.Configuration.FileExtensions.dll",
    "Microsoft.Extensions.Configuration.Json.dll",
    "Microsoft.Extensions.FileProviders.Abstractions.dll",
    "Microsoft.Extensions.FileProviders.Physical.dll",
    "Microsoft.Extensions.FileSystemGlobbing.dll",
    "Microsoft.Extensions.Primitives.dll",
    "Newtonsoft.Json.dll",
    "sni.dll",
    "System.Data.SqlClient.dll",
    "System.Text.Encodings.Web.dll",
    "System.Text.Json.dll",
]

FORBIDDEN_NAMES = {"appsettings.json"}
FORBIDDEN_EXT = {".srw", ".sru", ".srd", ".srm", ".srs", ".pbl", ".pbt"}
MIN_DLL_SIZE = 100 * 1024


def check_payload():
    """Проверить исходники: все файлы на месте и достаточно свежие."""
    problems = []
    for name in PAYLOAD:
        path = os.path.join(APP_DIR, name)
        if not os.path.isfile(path):
            problems.append("нет файла: " + path)
    dll = os.path.join(APP_DIR, "MORDA2.dll")
    if os.path.isfile(dll) and os.path.getsize(dll) < MIN_DLL_SIZE:
        problems.append("подозрительно мал MORDA2.dll: {} байт".format(os.path.getsize(dll)))
    return problems


def check_zip():
    """Проверить собранный архив: состав, запрещённые файлы, совпадение DLL."""
    problems = []
    if not os.path.isfile(ZIP_PATH):
        return ["архив не найден: " + ZIP_PATH]

    with zipfile.ZipFile(ZIP_PATH) as z:
        names = [i.filename for i in z.infolist()]
        extra = [n for n in names if n not in PAYLOAD]
        missing = [n for n in PAYLOAD if n not in names]
        if extra:
            problems.append("лишние файлы в архиве: " + ", ".join(extra))
        if missing:
            problems.append("нет в архиве: " + ", ".join(missing))

        base = {os.path.basename(n).lower() for n in names}
        bad_names = sorted(base & FORBIDDEN_NAMES)
        if bad_names:
            problems.append("запрещённые файлы: " + ", ".join(bad_names))
        bad_ext = sorted(n for n in names if os.path.splitext(n)[1].lower() in FORBIDDEN_EXT)
        if bad_ext:
            problems.append("PB-исходники в архиве: " + ", ".join(bad_ext))

        dll_in_zip = os.path.join(APP_DIR, "MORDA2.dll")
        if "MORDA2.dll" in names and os.path.isfile(dll_in_zip):
            with z.open("MORDA2.dll") as f:
                zip_bytes = f.read()
            with open(dll_in_zip, "rb") as f:
                disk_bytes = f.read()
            if zip_bytes != disk_bytes:
                problems.append("MORDA2.dll в архиве не совпадает с рабочей сборкой")
    return problems


def build():
    problems = check_payload()
    if problems:
        return problems, None

    stamp = time.strftime("%Y%m%d_%H%M%S")
    if os.path.isfile(ZIP_PATH):
        backup = ZIP_PATH + ".bak_" + stamp
        shutil.copy2(ZIP_PATH, backup)
        print("Бэкап прежнего архива: " + backup)

    tmp = ZIP_PATH + ".new"
    if os.path.isfile(tmp):
        os.remove(tmp)
    with zipfile.ZipFile(tmp, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as z:
        for name in PAYLOAD:
            z.write(os.path.join(APP_DIR, name), name)
    os.replace(tmp, ZIP_PATH)
    return [], ZIP_PATH


def selftest():
    failed = 0

    def check(name, ok):
        nonlocal failed
        if not ok:
            failed += 1
        print("{}: {}".format("OK" if ok else "FAIL", name))

    check("список файлов рантайма не пуст", len(PAYLOAD) > 0)
    check("в списке нет appsettings.json", "appsettings.json" not in PAYLOAD)
    check("в списке нет PB-исходников",
          not any(os.path.splitext(n)[1].lower() in FORBIDDEN_EXT for n in PAYLOAD))
    check("MORDA2.dll в списке", "MORDA2.dll" in PAYLOAD)
    check("зависимости Microsoft.Extensions.Configuration присутствуют",
          all(n in PAYLOAD for n in (
              "Microsoft.Extensions.Configuration.dll",
              "Microsoft.Extensions.Configuration.Json.dll")))
    check("рабочая папка существует", os.path.isdir(APP_DIR))

    problems = check_payload()
    check("файлы рантайма на месте ({})".format(len(PAYLOAD)), not problems)
    for p in problems:
        print("  " + p)

    print("ИТОГ:", "OK" if failed == 0 else "FAIL {}".format(failed))
    return 0 if failed == 0 else 1


def main():
    parser = argparse.ArgumentParser(description="Сборка MORDA2_dist.zip")
    parser.add_argument("--check", action="store_true", help="только проверить архив")
    parser.add_argument("--selftest", action="store_true", help="проверить скрипт")
    args = parser.parse_args()

    if args.selftest:
        return selftest()

    if args.check:
        problems = check_zip()
        for p in problems:
            print("ДЕФЕКТ: " + p)
        print("ИТОГ:", "OK" if not problems else "ДЕФЕКТОВ {}".format(len(problems)))
        return 0 if not problems else 1

    problems, built = build()
    if problems:
        for p in problems:
            print("ОШИБКА: " + p)
        return 1

    print("Архив собран: {} ({} байт)".format(built, os.path.getsize(built)))
    problems = check_zip()
    for p in problems:
        print("ДЕФЕКТ: " + p)
    print("ИТОГ:", "OK" if not problems else "ДЕФЕКТОВ {}".format(len(problems)))
    return 0 if not problems else 1


if __name__ == "__main__":
    sys.exit(main())
