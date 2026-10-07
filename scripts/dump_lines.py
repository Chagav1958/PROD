# -*- coding: utf-8 -*-
r"""Дамп строк файла с repr (показывает табы/пробелы).

Использование: python dump_lines.py <файл> <с> <по>
"""
import sys

try:
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")
except Exception:
    pass


def main():
    path = sys.argv[1]
    a = int(sys.argv[2])
    b = int(sys.argv[3])
    with open(path, "rb") as f:
        raw = f.read()
    if raw[:3] == b"\xef\xbb\xbf":
        txt = raw[3:].decode("utf-8")
    else:
        try:
            txt = raw.decode("utf-8")
        except UnicodeDecodeError:
            txt = raw.decode("cp1251")
    lines = txt.split("\r\n") if "\r\n" in txt else txt.split("\n")
    for i in range(a - 1, min(b, len(lines))):
        print("%5d: %r" % (i + 1, lines[i]))


if __name__ == "__main__":
    main()
