#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""gen_pkg_dir.py — ЕДИНАЯ генерация имени папки комплекта AIS.

ПРАВИЛО (AGENTS.md, правило TASK): имя папки комплекта (Git_, Test_, DIAG_,
Diag_, Dial_, Ready_, Read_) формируется ТОЛЬКО через эту утилиту — из ТЕКУЩИХ
даты и времени системы. Запрещено писать дату/время «из головы» или из контекста
задачи: имя папки обязано соответствовать фактическому моменту её создания.

ЕДИНЫЙ ФОРМАТ:      <Префикс>_YYYY_MM_DD__hh_mm
Примеры:            Test_2026_09_28__14_30
                    DIAG_2026_09_28__14_30
                    Git_2026_09_28__14_30
Разделитель перед временем — ДВА подчёркивания (__) для всех префиксов.

Использование:
  python gen_pkg_dir.py <Префикс>              -> имя папки с текущей датой+временем
  python gen_pkg_dir.py --list                 -> список допустимых префиксов
  python gen_pkg_dir.py --check <имя_папки>    -> проверка имени на соответствие единому
                                                  шаблону и ТЕКУЩЕЙ дате (код 0 = ок,
                                                  иначе ненулевой код + сообщение)
  python gen_pkg_dir.py --help

Выход основного режима — только ASCII (префикс латиницей + цифры + '_'),
безопасен для любой кодировки консоли.
"""
import datetime
import re
import sys

PREFIXES = ("Test", "DIAG", "Diag", "Dial", "Git", "Ready", "Read", "Exe")
FMT = "%Y_%m_%d__%H_%M"
# Шаблон имени: <Префикс>_YYYY_MM_DD__hh_mm, допускается осмысленный суффикс
# через '_' (например _MIN), но дата+время обязаны быть ТЕКУЩИМИ.
RE_NAME = re.compile(
    r"^(%s)_(\d{4})_(\d{2})_(\d{2})__(\d{2})_(\d{2})(?:_[\w\-]+)?$"
    % "|".join(PREFIXES)
)


def _now():
    return datetime.datetime.now()


def gen_name(prefix):
    p = prefix.strip()
    if p not in PREFIXES:
        raise ValueError(
            "Недопустимый префикс: '%s'. Допустимые: %s" % (prefix, ", ".join(PREFIXES))
        )
    return "%s_%s" % (p, _now().strftime(FMT))


def check_name(name):
    """Проверка имени на единый шаблон и соответствие ТЕКУЩЕЙ дате."""
    name = name.strip()
    m = RE_NAME.match(name)
    if not m:
        return (
            False,
            "Имя '%s' не соответствует единому шаблону "
            "<Префикс>_YYYY_MM_DD__hh_mm (префиксы: %s). "
            "Хотите сгенерировать? python gen_pkg_dir.py <Префикс>"
            % (name, ", ".join(PREFIXES)),
        )
    prefix, yy, mm, dd, hh, mi = m.groups()
    today = _now()
    try:
        name_date = datetime.date(int(yy), int(mm), int(dd))
    except ValueError:
        return False, "Имя '%s': неверная дата %s-%s-%s" % (name, yy, mm, dd)
    if name_date != today.date():
        return (
            False,
            "Имя '%s': дата %s НЕ ТЕКУЩАЯ (сегодня %s). "
            "Имя обязано формироваться в момент создания папки через gen_pkg_dir.py."
            % (name, name_date.isoformat(), today.date().isoformat()),
        )
    # Время: допускаем любое (имя формируется в момент создания),
    # но проверяем, что час/минуты корректны.
    try:
        datetime.time(int(hh), int(mi))
    except ValueError:
        return False, "Имя '%s': неверное время %s:%s" % (name, hh, mi)
    return True, "OK: %s (текущая дата %s)" % (name, today.date().isoformat())


def main(argv):
    if not argv or argv[0] in ("-h", "--help", "/?"):
        print(__doc__)
        return 0
    if argv[0] == "--list":
        print("Допустимые префиксы папок комплектов:")
        for p in PREFIXES:
            print("  %-6s -> %s" % (p, gen_name(p)))
        return 0
    if argv[0] == "--check":
        if len(argv) < 2:
            print("Укажите имя папки: python gen_pkg_dir.py --check <имя>")
            return 2
        ok, msg = check_name(argv[1])
        print(msg)
        return 0 if ok else 1
    # Основной режим: генерация имени по префиксу.
    try:
        print(gen_name(argv[0]))
        return 0
    except ValueError as e:
        print("Ошибка: %s" % e)
        print("Префиксы: %s. Справка: python gen_pkg_dir.py --help" % ", ".join(PREFIXES))
        return 2


if __name__ == "__main__":
    try:
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    except Exception:
        pass
    sys.exit(main(sys.argv[1:]))