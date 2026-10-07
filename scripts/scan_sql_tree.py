# -*- coding: utf-8 -*-
r"""Сканирование всех .sql в дереве на порчу кодировки (U+FFFD) и BOM.

Использование:
    python scan_sql_tree.py <корневая_папка>
"""
import os
import sys


def main():
    root = sys.argv[1]
    bad = []
    total = 0
    for dirpath, _dirs, files in os.walk(root):
        for fn in files:
            if not fn.lower().endswith(".sql"):
                continue
            total += 1
            p = os.path.join(dirpath, fn)
            try:
                with open(p, "rb") as f:
                    raw = f.read()
            except OSError as e:
                print("ОШИБКА ЧТЕНИЯ:", p, e)
                continue
            fffd = raw.count(b"\xef\xbf\xbd")
            bom = raw[:3] == b"\xef\xbb\xbf"
            if fffd > 0 or bom:
                bad.append((p, len(raw), fffd, bom))
    print("ПРОСКАНИРОВАНО .sql:", total)
    print("ПОВРЕЖДЁННЫХ / с BOM:", len(bad))
    for p, n, fffd, bom in bad:
        print("  fffd=%-6d bom=%-5s bytes=%-7d %s" % (fffd, bom, n, p))


if __name__ == "__main__":
    main()
