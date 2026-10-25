#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Convert-Docs.py — конвертация docs\\*.md -> *.html + *.pdf (замена Convert-Docs.ps1).

Почему Python: старый Convert-Docs.ps1 читал .md через `Get-Content -Raw` (PS 5.1,
кодовая страница ACP=1251) — корректность зависела от профиля PowerShell; с Python
чтение/запись строго UTF-8, поведение не зависит от окружения.

HTML — inline CSS, белый фон, тёмный текст (правило проекта).
PDF — Edge/Chrome headless, при наличии wkhtmltopdf — им.

Коды возврата: 0 успех, 1 ошибка, 2 аргументы, 4 не прошёл --selftest.
"""

import argparse
import html as html_mod
import io
import os
import re
import shutil
import subprocess
import sys
import tempfile
from datetime import datetime
from pathlib import Path

try:
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")
except Exception:
    pass

PROJECT_ROOT = r"C:\AIS\AI\Prod"
DEFAULT_DOCS = os.path.join(PROJECT_ROOT, "docs")
VERSION = "1.0.0-py"

EDGE_CANDIDATES = [
    r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe",
    r"C:\Program Files\Microsoft\Edge\Application\msedge.exe",
]

EXIT_OK, EXIT_ERR, EXIT_ARGS, EXIT_SELFTEST = 0, 1, 2, 4

CSS_LINES = [
    "<style>body{font-family:Segoe UI,sans-serif;max-width:800px;margin:20px auto;padding:0 20px;line-height:1.6}",
    "h1,h2,h3{color:#1a3a60}code{background:#f0f0f0;padding:2px 4px;border-radius:3px}",
    "pre{background:#f5f5f5;padding:10px;border-radius:5px;overflow-x:auto}",
    "table{border-collapse:collapse;width:100%;margin:8px 0}td,th{border:1px solid #ccc;padding:6px;text-align:left}",
    "th{background:#eef2f7;font-weight:bold}tr:nth-child(even){background:#f9fafb}</style></head><body>",
]


def _enc(text):
    """Экранирование как .NET WebUtility.HtmlEncode: & < > " ' и символы 160..255."""
    s = html_mod.escape(text, quote=True).replace("&#x27;", "&#39;")
    return "".join(("&#%d;" % ord(ch)) if 160 <= ord(ch) <= 255 else ch for ch in s)


def _inline(text):
    """Markdown-инлайн -> HTML (как в Convert-Docs.ps1)."""
    out = _enc(text)
    out = re.sub(r"\[([^\]]+)\]\(([^)]+)\)", r'<a href="\2">\1</a>', out)
    out = re.sub(r"\*\*([^*]+)\*\*", r"<strong>\1</strong>", out)
    out = re.sub(r"\*([^*]+)\*", r"<em>\1</em>", out)
    out = re.sub(r"`([^`]+)`", r"<code>\1</code>", out)
    return out


def _table_html(rows):
    if not rows:
        return ""
    h = ["<table>"]
    for r, cells in enumerate(rows):
        tag = "th" if r == 0 else "td"
        h.append("<tr>")
        for cell in cells:
            v = _enc(cell)
            v = re.sub(r"\*\*([^*]+)\*\*", r"<strong>\1</strong>", v)
            v = re.sub(r"\[([^\]]+)\]\(([^)]+)\)", r'<a href="\2">\1</a>', v)
            v = re.sub(r"`([^`]+)`", r"<code>\1</code>", v)
            h.append("<%s>%s</%s>" % (tag, v, tag))
        h.append("</tr>")
    h.append("</table>")
    return "".join(h)


def md_to_html(md, title):
    h = ["<!DOCTYPE html><html><head><meta charset='utf-8'>",
         "<title>%s</title>" % title] + list(CSS_LINES)
    in_code = False
    in_table = False
    in_raw = False
    rows = []
    for raw_line in md.split("\n"):
        t = raw_line.rstrip()
        if re.match(r"^\s*<(style|div|/div)\b", t):
            h.append(t)
            in_raw = not re.search(r"</(style|div)>\s*$", t)
            continue
        if in_raw:
            h.append(t)
            continue
        if t.startswith("```"):
            if in_table:
                h.append(_table_html(rows)); in_table = False; rows = []
            in_code = not in_code
            h.append("<pre>" if in_code else "</pre>")
            continue
        if in_code:
            h.append(_enc(t) + "\n")
            continue
        m = re.match(r"^(#{1,6})\s", t)
        if m:
            if in_table:
                h.append(_table_html(rows)); in_table = False; rows = []
            lvl = len(m.group(1))
            h.append("<h%d>%s</h%d>" % (lvl, t[len(m.group(1)) + 1:].strip(), lvl))
            continue
        if t.startswith("|"):
            if re.match(r"^\|[\s\-:]+\|", t):
                continue
            cells = [c.strip() for c in t.split("|")[1:-1]]
            if not in_table:
                in_table = True
                rows = []
            rows.append(cells)
            continue
        if in_table:
            h.append(_table_html(rows)); in_table = False; rows = []
        if t != "":
            h.append("<p>%s</p>" % _inline(t))
        else:
            h.append("<br>")
    if in_table:
        h.append(_table_html(rows))
    if in_code:
        h.append("</pre>")
    h.append("</body></html>")
    return "\n".join(h)


def make_pdf(html_path, pdf_path):
    """PDF через Edge headless (или wkhtmltopdf). True при успехе."""
    wk = shutil.which("wkhtmltopdf")
    if wk:
        try:
            subprocess.run([wk, str(html_path), str(pdf_path)], capture_output=True, timeout=120)
            return os.path.isfile(pdf_path)
        except Exception:
            pass
    edge = next((p for p in EDGE_CANDIDATES if os.path.isfile(p)), None)
    if not edge:
        return False
    try:
        subprocess.run([edge, "--headless", "--no-pdf-header-footer",
                        "--print-to-pdf=%s" % pdf_path, str(html_path)],
                       capture_output=True, timeout=180)
    except Exception:
        return False
    return os.path.isfile(pdf_path)


def convert_one(md_path, skip_pdf=False):
    md_path = Path(md_path)
    md = io.open(md_path, encoding="utf-8-sig").read()
    if not md:
        return False, False
    title = md_path.stem
    html_path = md_path.with_suffix(".html")
    io.open(html_path, "w", encoding="utf-8-sig", newline="").write(md_to_html(md, title) + "\r\n")
    pdf_ok = False
    if not skip_pdf:
        pdf_ok = make_pdf(html_path, md_path.with_suffix(".pdf"))
    return True, pdf_ok


def collect(docs_dir, only):
    out = []
    for root, dirs, files in os.walk(docs_dir):
        for n in sorted(files):
            if not n.lower().endswith(".md"):
                continue
            full = os.path.join(root, n)
            if only:
                rel = os.path.relpath(full, docs_dir).replace("\\", "/").lower()
                if not any(o.lower() in rel or o.lower() in n.lower() for o in only):
                    continue
            out.append(full)
    return out


def run_selftest():
    ok = True

    def chk(t, c):
        nonlocal ok
        print("  %s %s" % ("OK " if c else "FAIL", t))
        ok = ok and bool(c)

    tmp = Path(tempfile.mkdtemp(prefix="convertdocs_selftest_"))
    try:
        md = tmp / "t.md"
        md.write_text("# Заголовок\n\n| A | B |\n|---|---|\n| 1 | 2 |\n\n"
                      "**жирный** и `код` и [ссылка](http://x)\n\n```\nprint(1)\n```\n",
                      encoding="utf-8")
        done, _ = convert_one(md, skip_pdf=True)
        chk("md -> html", done and md.with_suffix(".html").exists())
        h = io.open(md.with_suffix(".html"), encoding="utf-8-sig").read()
        chk("кириллица не бьётся", "Заголовок" in h)
        chk("таблица", "<table>" in h and "<th>A</th>" in h)
        chk("заголовок", "<h1>Заголовок</h1>" in h)
        chk("жирный/код/ссылка", "<strong>жирный</strong>" in h and "<code>код</code>" in h
            and 'href="http://x"' in h)
        chk("код-блок", "<pre>" in h)
        edge = next((p for p in EDGE_CANDIDATES if os.path.isfile(p)), None)
        chk("PDF-движок найден (Edge/wkhtmltopdf)", bool(edge) or bool(shutil.which("wkhtmltopdf")))
    finally:
        shutil.rmtree(tmp, ignore_errors=True)
    print("\nИТОГ Convert-Docs: " + ("OK — все проверки пройдены" if ok else "ЕСТЬ ОШИБКИ"))
    return EXIT_OK if ok else EXIT_SELFTEST


def main(argv=None):
    ap = argparse.ArgumentParser(prog="Convert-Docs.py",
                                 description="Конвертация docs\\*.md -> *.html + *.pdf (UTF-8)")
    ap.add_argument("--docs-dir", default=DEFAULT_DOCS, help="каталог документации (по умолчанию Prod\\docs)")
    ap.add_argument("--only", action="append", default=None,
                    help="конвертировать только файлы, чей путь/имя содержит подстроку (можно повторять)")
    ap.add_argument("--skip-pdf", action="store_true", help="только HTML, без PDF")
    ap.add_argument("--version", action="store_true")
    ap.add_argument("--selftest", action="store_true")
    a = ap.parse_args(sys.argv[1:] if argv is None else argv)

    if a.version:
        print("Convert-Docs %s" % VERSION)
        return EXIT_OK
    if a.selftest:
        return run_selftest()

    files = collect(a.docs_dir, a.only)
    if not files:
        print("Нет .md в %s" % a.docs_dir)
        return EXIT_OK
    n_html = n_pdf = 0
    for f in files:
        done, pdf = convert_one(f, skip_pdf=a.skip_pdf)
        if done:
            n_html += 1
            print("HTML: %s" % Path(f).with_suffix(".html"))
        if pdf:
            n_pdf += 1
            print("PDF:  %s" % Path(f).with_suffix(".pdf"))
    print("\nОбработано: %d .md | HTML: %d | PDF: %d" % (len(files), n_html, n_pdf))
    return EXIT_OK


if __name__ == "__main__":
    sys.exit(main())
