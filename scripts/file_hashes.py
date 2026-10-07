# -*- coding: utf-8 -*-
r"""MD5 (и размер) файлов — для сверки версий объектов.

Использование: python file_hashes.py <file1> [<file2> ...]
"""
import hashlib
import os
import sys

try:
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")
except Exception:
    pass


def h(path):
    if not os.path.exists(path):
        return "НЕТ ФАЙЛА", 0
    with open(path, "rb") as f:
        data = f.read()
    return hashlib.md5(data).hexdigest(), len(data)


if __name__ == "__main__":
    for p in sys.argv[1:]:
        digest, n = h(p)
        print("%s  %-8d  %s" % (digest, n, p))
