# -*- coding: utf-8 -*-
r"""Проверка: ASCII-проекции двух SQL-файлов совпадают построчно.

Удаляет все не-ASCII символы из обеих версий и сравнивает построчно.
Если расхождений нет — код идентичен, различается только кириллица.

Использование:
    python verify_ascii_proj.py <файлA> <файлB>
"""
import sys
import difflib


def read_auto(path):
    with open(path, "rb") as f:
        raw = f.read()
    try:
        raw.decode("utf-8")
        return raw.decode("utf-8"), "utf-8"
    except UnicodeDecodeError:
        return raw.decode("cp1251"), "cp1251"


def ascii_lines(path):
    txt, enc = read_auto(path)
    out = []
    for ln in txt.splitlines():
        out.append("".join(c for c in ln if ord(c) < 128))
    return out, enc


def main():
    a, aenc = ascii_lines(sys.argv[1])
    b, benc = ascii_lines(sys.argv[2])
    print("A:", sys.argv[1], "enc=", aenc)
    print("B:", sys.argv[2], "enc=", benc)
    # убираем пустые строки, чтобы не ловить шум от разбиения
    a2 = [x for x in a if x.strip() != ""]
    b2 = [x for x in b if x.strip() != ""]
    print("непустых строк: A=%d B=%d" % (len(a2), len(b2)))
    diff = list(difflib.unified_diff(a2, b2, fromfile="A", tofile="B", lineterm=""))
    if not diff:
        print("РЕЗУЛЬТАТ: ASCII-проекции ИДЕНТИЧНЫ (код совпадает полностью)")
        return 0
    print("РАСХОЖДЕНИЯ (%d строк):" % len(diff))
    for d in diff[:80]:
        print(d)
    return 1


if __name__ == "__main__":
    sys.exit(main())
