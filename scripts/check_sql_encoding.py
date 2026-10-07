# -*- coding: utf-8 -*-
r"""Диагностика кодировки SQL-файлов: BOM, попытка декодировать cp1251/utf-8.

Использование:
    python check_sql_encoding.py <файл> [<файл2> ...]
"""
import sys


def sniff(path):
    with open(path, "rb") as f:
        raw = f.read()
    bom = ""
    if raw[:3] == b"\xef\xbb\xbf":
        bom = "UTF-8 BOM"
    elif raw[:2] in (b"\xff\xfe", b"\xfe\xff"):
        bom = "UTF-16 BOM"
    # эвристика: кириллица в cp1251 - байты 0xC0-0xFF; в utf-8 - пары D0/D1 xx
    cyr_cp1251 = sum(1 for b in raw if 0xC0 <= b <= 0xFF)
    cyr_utf8 = sum(1 for i in range(len(raw) - 1) if raw[i] in (0xD0, 0xD1) and 0x80 <= raw[i + 1] <= 0xBF)
    def try_dec(enc):
        try:
            raw.decode(enc)
            return True
        except UnicodeDecodeError:
            return False
    print("ФАЙЛ:", path)
    print("  размер:", len(raw))
    print("  BOM:", bom or "нет")
    print("  кириллица cp1251 (0xC0-0xFF):", cyr_cp1251)
    print("  кириллица utf-8 (D0/D1 xx):", cyr_utf8)
    print("  декодируется как cp1251:", try_dec("cp1251"))
    print("  декодируется как utf-8:", try_dec("utf-8"))
    if try_dec("cp1251"):
        txt = raw.decode("cp1251")
        has_mojibake = any(s in txt for s in ("Ð", "Ñ", "Ã", "Â"))
        print("  признак кракозябр в cp1251-декоде:", has_mojibake)
        print("  первые 300 символов:", repr(txt[:300]))
    print()


if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Использование: python check_sql_encoding.py <файл> [...]")
        sys.exit(2)
    for p in sys.argv[1:]:
        sniff(p)
