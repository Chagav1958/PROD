# -*- coding: utf-8 -*-
"""Создание эталонного файла параметров param.ini для N4.Rudiment.Team.

Формат файла (по ТЗ):
  ; комментарий
  [СЕКЦИЯ]                 — секция (наименование в квадратных скобках)
  ИмяПараметра=Значение     — параметр секции

Содержимое:
  [VERSION] / [UPDATE]     — дата версии ПО и параметры сервиса обновления
  [WORKPLACE] и [WORKPLACE_*] — параметры текущего места работы
                               (заполняются программой при закрытии; при обновлении
                                файл НЕ заменяется — меняется только дата обновления)

Запуск:
  python make_param_ini.py --exe <путь к N4.Rudiment.Team.exe> --out <папка> [--out ...]
"""
import argparse
import hashlib
import os
from datetime import datetime

SHARE_DIR = r"\\servdev\Software\AI\AS-1892"
EXE_NAME = "N4.Rudiment.Team.exe"

HEADER = f"""; N4.Rudiment.Team - файл параметров ({EXE_NAME})
; Формат: секция = наименование в квадратных скобках [ИМЯ]; параметр = ИМЯ=ЗНАЧЕНИЕ
; Файл ведёт программа: при закрытии сохраняет место работы, при обновлении ПО
; меняет только дату обновления (параметр Date) - сам файл при этом НЕ заменяется.
;
; [VERSION]                  - дата и состав установленной версии
; [UPDATE]                   - параметры сервиса обновления ПО
; [WORKPLACE]                - главная вкладка ДО
; [WORKPLACE_ALL]            - вкладка "Все объекты" (подвкладки, поиск, фильтры)
; [WORKPLACE_CONF]           - вкладка "Используются в АИС"
; [WORKPLACE_UNCONF]         - вкладка "Возможно рудименты"
; [WORKPLACE_VER]            - вкладка "Версионные копии"
; [WORKPLACE_GRID]           - сортировка и текущая строка активного списка
"""

SECTIONS = [
    ("[VERSION]", [
        ("Date", "{date}"),
        ("Exe", EXE_NAME),
        ("Sha256", "{sha}"),
        ("Installed", ""),
    ]),
    ("[UPDATE]", [
        ("Date", "{date}"),
        ("ShareDir", SHARE_DIR),
        ("ShareExe", EXE_NAME),
        ("WaitExitSec", "60"),
        ("WaitStartSec", "6"),
    ]),
    ("[WORKPLACE]", [
        ("Date", ""),
        ("MainTab", "0"),
    ]),
    ("[WORKPLACE_ALL]", [
        ("Date", ""),
        ("Inner", "0"),
        ("PbInner", "0"),
        ("PbLib", "0"),
        ("PbType", "0"),
        ("SqlInner", "0"),
        ("SqlLib", "0"),
        ("SqlType", "0"),
        ("SearchField", "All"),
        ("SearchText", ""),
        ("FilterField", "All"),
        ("FilterText", ""),
        ("KindIndex", "-1"),
        ("OnlyLinks", "0"),
    ]),
    ("[WORKPLACE_CONF]", [
        ("Date", ""),
        ("Inner", "0"),
        ("PbInner", "0"),
        ("PbLib", "0"),
        ("PbType", "0"),
        ("SqlInner", "0"),
        ("SqlLib", "0"),
        ("SqlType", "0"),
        ("SearchField", "All"),
        ("SearchText", ""),
        ("FilterField", "All"),
        ("FilterText", ""),
    ]),
    ("[WORKPLACE_UNCONF]", [
        ("Date", ""),
        ("Inner", "0"),
        ("PbInner", "0"),
        ("PbLib", "0"),
        ("PbType", "0"),
        ("SqlInner", "0"),
        ("SqlLib", "0"),
        ("SqlType", "0"),
        ("SearchField", "All"),
        ("SearchText", ""),
        ("FilterField", "All"),
        ("FilterText", ""),
    ]),
    ("[WORKPLACE_VER]", [
        ("Date", ""),
        ("SearchText", ""),
    ]),
    ("[WORKPLACE_GRID]", [
        ("Date", ""),
        ("SortMember", ""),
        ("SortDir", ""),
        ("SelectedObj", ""),
    ]),
]


def sha256_of(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest().upper()


def build(exe_path):
    if os.path.isfile(exe_path):
        date = datetime.fromtimestamp(os.path.getmtime(exe_path)).strftime("%d.%m.%Y %H:%M:%S")
        sha = sha256_of(exe_path)
    else:
        date = datetime.now().strftime("%d.%m.%Y %H:%M:%S")
        sha = ""
    parts = [HEADER]
    for name, items in SECTIONS:
        block = [name]
        for key, val in items:
            block.append(f"{key}={val.format(date=date, sha=sha)}")
        parts.append("\n".join(block))
    return "\n\n".join(parts) + "\n"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--exe", required=True, help="путь к N4.Rudiment.Team.exe (для даты и SHA256)")
    ap.add_argument("--out", nargs="+", required=True, help="папки, куда положить param.ini")
    args = ap.parse_args()

    text = build(args.exe)
    for folder in args.out:
        path = os.path.join(folder, "param.ini")
        with open(path, "w", encoding="utf-8", newline="\r\n") as f:
            f.write(text)
        print(f"OK {path} ({os.path.getsize(path)} байт)")


if __name__ == "__main__":
    main()
