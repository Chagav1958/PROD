# -*- coding: utf-8 -*-
r"""Скан кодировок любых файлов в дереве: BOM / U+FFFD / utf-8 vs cp1251.

Использование:
    python scan_files_encoding.py <dir> [<ext1> <ext2> ...]
Без расширений — сканирует .sql .srd .srw .sru .srm .sra .srs .txt .json
"""
import os
import sys

DEFAULT_EXTS = (".sql", ".srd", ".srw", ".sru", ".srm", ".sra", ".srs", ".txt", ".json")


def sniff(path):
    with open(path, "rb") as f:
        raw = f.read()
    bom = raw[:3] == b"\xef\xbb\xbf"
    utf16 = raw[:2] in (b"\xff\xfe", b"\xfe\xff")
    fffd = raw.count(b"\xef\xbf\xbd")
    try:
        raw.decode("utf-8")
        u8 = True
    except UnicodeDecodeError:
        u8 = False
    cp_hi = sum(1 for b in raw if 0xC0 <= b <= 0xFF)
    if bom:
        enc = "utf-8-bom"
    elif utf16:
        enc = "utf-16"
    elif u8 and cp_hi == 0:
        enc = "ascii/utf-8"
    elif u8:
        enc = "utf-8(or ascii)"
    else:
        enc = "cp1251"
    return enc, len(raw), fffd, bom


def main():
    root = sys.argv[1]
    exts = tuple(sys.argv[2:]) if len(sys.argv) > 2 else DEFAULT_EXTS
    for dp, _d, files in os.walk(root):
        for fn in sorted(files):
            if not fn.lower().endswith(exts):
                continue
            p = os.path.join(dp, fn)
            enc, n, fffd, bom = sniff(p)
            flag = "  <-- U+FFFD!" if fffd else ""
            print("%-14s %-7d %-52s%s" % (enc, n, os.path.relpath(p, root), flag))


if __name__ == "__main__":
    main()
