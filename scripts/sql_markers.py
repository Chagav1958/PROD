# -*- coding: utf-8 -*-
r"""Поиск маркеров в SQL-файле (читает как cp1251) + краткая сводка.

Использование:
    python sql_markers.py <файл> [<файл> ...]
Маркеры:
    @external_date_override  - параметр override
    ais_cat_pdf_location cpl - признак R1 (проверка external_date брокера)
    @spid = 10               - ветка ручной генерации
    dateadd(day, 0 - datepart(day - вычисление последнего дня пред. месяца
    isnull(@external_date_override - SET/INSERT через override
    ~SYBASE-19922            - метки задачи
    U+FFFD                   - порча
"""
import sys

MARKERS = [
    "@external_date_override",
    "ais_cat_pdf_location cpl",
    "@spid = 10",
    "dateadd(day, 0 - datepart(day",
    "isnull(@external_date_override",
    "SYBASE-19922",
]


def scan(path):
    with open(path, "rb") as f:
        raw = f.read()
    fffd = raw.count(b"\xef\xbf\xbd")
    try:
        txt = raw.decode("cp1251")
    except UnicodeDecodeError as e:
        txt = raw.decode("cp1251", errors="replace")
    print("=" * 100)
    print("ФАЙЛ:", path)
    print("  bytes=%d  U+FFFD=%d  utf8_valid=%s" % (
        len(raw), fffd, _u8(raw)))
    for m in MARKERS:
        cnt = txt.count(m)
        print("    %-34s : %d" % (m, cnt))
    print()


def _u8(raw):
    try:
        raw.decode("utf-8")
        return True
    except UnicodeDecodeError:
        return False


if __name__ == "__main__":
    for p in sys.argv[1:]:
        scan(p)
