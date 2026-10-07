# -*- coding: utf-8 -*-
r"""Сравнение SQL без комментариев + вывод контекста вокруг шаблона.

Использование:
    python sql_code_diff.py <A> <B>            # diff кода (комментарии удалены)
    python sql_show_context.py <файл> <шаблон> [<до> <после>]
"""
import sys
import re
import difflib

try:
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")
except Exception:
    pass


def read_auto(path):
    with open(path, "rb") as f:
        raw = f.read()
    try:
        raw.decode("utf-8")
        return raw.decode("utf-8")
    except UnicodeDecodeError:
        return raw.decode("cp1251")


def strip_comments(text):
    out = []
    i = 0
    n = len(text)
    in_block = False
    while i < n:
        if not in_block and text.startswith("/*", i):
            in_block = True
            i += 2
            continue
        if in_block and text.startswith("*/", i):
            in_block = False
            i += 2
            continue
        if in_block:
            i += 1
            continue
        if text.startswith("--", i):
            # до конца строки
            j = text.find("\n", i)
            if j == -1:
                break
            i = j + 1
            continue
        out.append(text[i])
        i += 1
    return "".join(out)


def cmd_diff(a_path, b_path):
    a = strip_comments(read_auto(a_path))
    b = strip_comments(read_auto(b_path))
    a_lines = [ln.rstrip() for ln in a.splitlines() if ln.strip()]
    b_lines = [ln.rstrip() for ln in b.splitlines() if ln.strip()]
    diff = list(difflib.unified_diff(b_lines, a_lines, fromfile="B", tofile="A", lineterm="", n=2))
    print("строк кода A:", len(a_lines), "| B:", len(b_lines), "| diff:", len(diff))
    for d in diff:
        print(d)


def cmd_context(path, pattern, before=4, after=10):
    txt = read_auto(path)
    lines = txt.splitlines()
    rx = re.compile(pattern)
    hits = []
    for i, ln in enumerate(lines):
        if rx.search(ln):
            hits.append(i)
    print("файл:", path)
    print("совпадений шаблона %r: %d" % (pattern, len(hits)))
    for i in hits:
        lo = max(0, i - before)
        hi = min(len(lines), i + after + 1)
        print("-" * 90)
        for k in range(lo, hi):
            mark = ">>" if k == i else "  "
            print("%s %5d: %s" % (mark, k + 1, lines[k]))


if __name__ == "__main__":
    if sys.argv[1] == "diff":
        cmd_diff(sys.argv[2], sys.argv[3])
    elif sys.argv[1] == "ctx":
        cmd_context(sys.argv[2], sys.argv[3],
                    int(sys.argv[4]) if len(sys.argv) > 4 else 4,
                    int(sys.argv[5]) if len(sys.argv) > 5 else 10)
