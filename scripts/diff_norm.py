# -*- coding: utf-8 -*-
r"""Нормализованное сравнение двух SQL-файлов.

Приводит любой не-ASCII символ к '#', чтобы сравнить структуру кода
независимо от кириллицы/порчи. Показывает построчный diff.

Использование:
    python diff_norm.py <файлA_cp1251> <файлB_utf8_or_cp1251>
Файл A читается как cp1251, файл B (если utf8_valid) — как utf-8, иначе cp1251.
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


def norm(s):
    return "".join("#" if ord(c) > 127 else c for c in s)


def main():
    a_path, b_path = sys.argv[1], sys.argv[2]
    a, aenc = read_auto(a_path)
    b, benc = read_auto(b_path)
    print("A:", a_path, "enc=", aenc)
    print("B:", b_path, "enc=", benc)
    a_lines = [norm(x) for x in a.splitlines()]
    b_lines = [norm(x) for x in b.splitlines()]
    diff = list(difflib.unified_diff(b_lines, a_lines, fromfile="B(clean)", tofile="A(corrupt)", lineterm="", n=3))
    print("размер A строк:", len(a_lines), "| B строк:", len(b_lines))
    print("строк diff:", len(diff))
    for d in diff[:400]:
        print(d)


if __name__ == "__main__":
    main()
