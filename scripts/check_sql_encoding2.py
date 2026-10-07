# -*- coding: utf-8 -*-
r"""Расширенная диагностика кодировки SQL: показывает одни и те же строки
в декодировке cp1251 и utf-8, ищет признаки двойного кодирования.

Использование:
    python check_sql_encoding2.py <файл>
"""
import sys


def show(path):
    with open(path, "rb") as f:
        raw = f.read()
    print("=" * 100)
    print("ФАЙЛ:", path)
    print("размер:", len(raw), "BOM:", raw[:3] == b"\xef\xbb\xbf")
    for enc in ("cp1251", "utf-8"):
        try:
            txt = raw.decode(enc)
            ok = True
        except UnicodeDecodeError as e:
            txt = raw[:e.start].decode(enc, errors="replace")
            ok = False
        print("-" * 100)
        print("ДЕКОД", enc, "->", "OK" if ok else "ОШИБКА на позиции %d" % e.start)
        # найти строки с кириллицей
        lines = txt.splitlines()
        shown = 0
        for i, ln in enumerate(lines, 1):
            if any("\u0400" <= ch <= "\u04ff" for ch in ln):
                print("  строка %d:" % i, ln.strip()[:160])
                shown += 1
                if shown >= 8:
                    break
        if shown == 0:
            print("  (кириллических символов при этой кодировке не найдено)")
    print("=" * 100)


if __name__ == "__main__":
    for p in sys.argv[1:]:
        show(p)
