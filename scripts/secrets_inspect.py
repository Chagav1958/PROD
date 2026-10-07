# -*- coding: utf-8 -*-
r"""Инспекция структуры .local_secrets.json: ключи и ДЛИНЫ значений (без значений).

Использование: python secrets_inspect.py [<путь>]
По умолчанию: C:\AIS\AI\Prod\config\.local_secrets.json
"""
import json
import os
import sys

DEFAULT = r"C:\AIS\AI\Prod\config\.local_secrets.json"


def walk(obj, prefix=""):
    if isinstance(obj, dict):
        for k, v in obj.items():
            walk(v, prefix + "." + k if prefix else k)
    else:
        s = "" if obj is None else str(obj)
        print("  %-40s len=%d %s" % (prefix, len(s), "(пусто)" if not s else ""))


def main():
    path = sys.argv[1] if len(sys.argv) > 1 else DEFAULT
    print("ФАЙЛ:", path, "| существует:", os.path.exists(path))
    if not os.path.exists(path):
        return 1
    with open(path, "rb") as f:
        raw = f.read()
    bom = raw[:3] == b"\xef\xbb\xbf"
    print("BOM:", bom, "| байт:", len(raw))
    try:
        data = json.loads(raw.decode("utf-8-sig"))
    except Exception as e:
        print("ОШИБКА JSON:", e)
        return 1
    walk(data)
    return 0


if __name__ == "__main__":
    sys.exit(main())
