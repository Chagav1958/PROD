# -*- coding: utf-8 -*-
r"""Детектор порчи кодировки: считает U+FFFD (ef bf bd) и кириллицу.

Использование:
    python sql_corruption_scan.py <файл> [<файл> ...]
"""
import sys


def scan(path):
    try:
        with open(path, "rb") as f:
            raw = f.read()
    except OSError as e:
        print("НЕТ ФАЙЛА:", path, e)
        return
    fffd = raw.count(b"\xef\xbf\xbd")
    cp = sum(1 for b in raw if 0xC0 <= b <= 0xFF)
    bom = raw[:3] == b"\xef\xbb\xbf"
    # пытаемся декодировать как utf-8 целиком
    utf8_ok = True
    try:
        raw.decode("utf-8")
    except UnicodeDecodeError:
        utf8_ok = False
    verdict = "ПОРЧА (U+FFFD много)" if fffd > 50 else ("возможна порча" if fffd > 0 else "чисто")
    print("%-9s | bytes=%-7d fffd=%-6d cp1251hi=%-6d bom=%-5s utf8_ok=%-5s | %s"
          % ("", len(raw), fffd, cp, bom, utf8_ok, verdict))
    print("   ", path)


if __name__ == "__main__":
    for p in sys.argv[1:]:
        scan(p)
