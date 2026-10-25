#!/usr/bin/env python3
# md_to_html_pdf.py — конвертация одного .md в .html и .pdf (для документов docs).
# Использует пакет markdown (таблицы, код, картинки) и Edge/Chrome headless для PDF.
# Запуск: python md_to_html_pdf.py <файл.md>
import sys, os, subprocess, html, io

def find_edge():
    for p in [r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe",
              r"C:\Program Files\Microsoft\Edge\Application\msedge.exe"]:
        if os.path.exists(p):
            return p
    return None

CSS = """
body{font-family:'Segoe UI',Arial,Calibri,sans-serif;font-size:15px;color:#1A202C;background:#FFFFFF;
max-width:1000px;margin:24px auto;padding:0 24px;line-height:1.55;}
h1{color:#1A3A60;font-size:26px;border-bottom:2px solid #1A3A60;padding-bottom:6px;}
h2{color:#1A3A60;font-size:21px;margin-top:28px;}
h3{color:#2D3748;font-size:17px;margin-top:22px;}
h4{color:#2D3748;font-size:15px;}
code{background:#F1F3F6;color:#1A202C;padding:1px 5px;border-radius:3px;font-family:Consolas,'Courier New',monospace;}
pre{background:#F7F9FB;border:1px solid #E2E8F0;border-radius:5px;padding:12px;overflow-x:auto;}
pre code{background:none;padding:0;}
table{border-collapse:collapse;width:100%;margin:10px 0;}
th,td{border:1px solid #C8D0DA;padding:6px 9px;text-align:left;vertical-align:top;font-size:14px;}
th{background:#1A3A60;color:#FFFFFF;font-weight:600;}
tr:nth-child(even) td{background:#F5F7FA;}
img{max-width:100%;border:1px solid #C8D0DA;border-radius:4px;margin:8px 0;}
a{color:#1264A3;}
blockquote{border-left:4px solid #C8D0DA;margin:8px 0;padding:2px 12px;color:#2D3748;background:#F7F9FB;}
hr{border:none;border-top:1px solid #E2E8F0;margin:22px 0;}
"""

def main():
    if len(sys.argv) < 2:
        print("usage: md_to_html_pdf.py <file.md>"); sys.exit(1)
    md_path = os.path.abspath(sys.argv[1])
    if not os.path.exists(md_path):
        print("нет файла:", md_path); sys.exit(1)
    d = os.path.dirname(md_path)
    base = os.path.splitext(os.path.basename(md_path))[0]

    with io.open(md_path, 'r', encoding='utf-8') as f:
        md_text = f.read()

    try:
        import markdown
    except Exception as e:
        print("нет пакета markdown:", e); sys.exit(1)

    body = markdown.markdown(md_text, extensions=['tables', 'fenced_code', 'sane_lists', 'attr_list', 'toc'])
    title = base
    for line in md_text.splitlines():
        if line.startswith('# '):
            title = line[2:].strip(); break

    html_doc = ("<!DOCTYPE html><html lang=\"ru\"><head><meta charset=\"utf-8\">"
                "<title>" + html.escape(title) + "</title><style>" + CSS + "</style></head><body>"
                + body + "</body></html>")

    html_path = os.path.join(d, base + ".html")
    with io.open(html_path, 'w', encoding='utf-8') as f:
        f.write(html_doc)
    print("HTML:", html_path)

    edge = find_edge()
    if not edge:
        print("PDF: пропущен (не найден Edge/Chrome)"); return
    pdf_path = os.path.join(d, base + ".pdf")
    try:
        subprocess.run([edge, "--headless=new", "--disable-gpu", "--no-pdf-header-footer",
                        "--virtual-time-budget=8000", "--print-to-pdf=" + pdf_path,
                        "file:///" + html_path.replace("\\", "/")],
                       timeout=120, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        if os.path.exists(pdf_path):
            print("PDF:", pdf_path, os.path.getsize(pdf_path), "bytes")
        else:
            print("PDF: не создан")
    except Exception as e:
        print("PDF ошибка:", e)

if __name__ == "__main__":
    main()
