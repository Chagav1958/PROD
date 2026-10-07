# -*- coding: utf-8 -*-
r"""Побайтовый анализ выбранных строк SQL-файла: hex + декод cp1251/utf-8.

Использование:
    python check_sql_lines.py <файл> <номер_строки> [<номер_строки> ...]
"""
import sys


def main():
    path = sys.argv[1]
    nums = [int(x) for x in sys.argv[2:]]
    with open(path, "rb") as f:
        raw = f.read()
    lines = raw.split(b"\r\n") if b"\r\n" in raw else raw.split(b"\n")
    print("ФАЙЛ:", path, "| всего строк(разбивка):", len(lines))
    for n in nums:
        if n < 1 or n > len(lines):
            print("строка %d вне диапазона" % n)
            continue
        b = lines[n - 1]
        print("=" * 90)
        print("СТРОКА", n, "| байт:", len(b))
        print("  hex:", b[:120].hex(" "))
        for enc in ("cp1251", "utf-8"):
            try:
                print("  %-7s:" % enc, repr(b.decode(enc)[:160]))
            except UnicodeDecodeError as e:
                print("  %-7s: ОШИБКА %s" % (enc, e))
    print("=" * 90)


if __name__ == "__main__":
    main()
