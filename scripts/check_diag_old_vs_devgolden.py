# -*- coding: utf-8 -*-
"""check_diag_old_vs_devgolden.py — проверить, что *_old.sql в Diag_ совпадают с dev_golden.

Использование:
    python check_diag_old_vs_devgolden.py <папка Diag_...> [--dev-golden <путь к BD\\dev_golden\\golden>]

Правило: файлы *_old.sql в диагностическом комплекте (Diag_...\\BD\\dev_golden\\golden\\...)
должны ПОБАЙТОВО совпадать с действующими объектами SQL в рабочем выгрузе BD\\dev_golden\\golden\\...
Иначе базовая версия взята не из рабочего выгруза (риск затирания чужой доработки).

Код возврата: 0 — все совпадают; 1 — есть расхождения/отсутствующие цели.
"""
import hashlib
import os
import sys

try:
    sys.stdout.reconfigure(encoding='utf-8', errors='replace')
except Exception:
    pass

DEFAULT_DG = r'C:\AIS\AI\Prod\BD\dev_golden\golden'


def md5(p):
    return hashlib.md5(open(p, 'rb').read()).hexdigest()


def main(argv):
    diag_arg = None
    dg = DEFAULT_DG
    i = 1
    while i < len(argv):
        a = argv[i]
        if a == '--dev-golden' and i + 1 < len(argv):
            dg = argv[i + 1]
            i += 2
            continue
        if diag_arg is None:
            diag_arg = a
        i += 1
    if not diag_arg:
        print('использование: check_diag_old_vs_devgolden.py <папка Diag_...> [--dev-golden <путь>]')
        return 2

    diag = os.path.join(diag_arg, 'BD', 'dev_golden', 'golden')
    if not os.path.isdir(diag):
        print('нет папки:', diag)
        return 2

    olds = []
    for dp, _dn, fn in os.walk(diag):
        for f in fn:
            if f.lower().endswith('_old.sql'):
                olds.append(os.path.join(dp, f))

    print('Diag : %s' % diag)
    print('База : %s' % dg)
    print('файлов *_old.sql: %d' % len(olds))
    print('')
    ok = bad = miss = 0
    for o in sorted(olds):
        rel = os.path.relpath(o, diag)
        base = os.path.basename(rel)
        rel_target = os.path.join(os.path.dirname(rel), base[:-len('_old.sql')] + '.sql')
        target = os.path.join(dg, rel_target)
        if not os.path.exists(target):
            print('НЕТ ЦЕЛИ   %-58s -> %s' % (rel, rel_target))
            miss += 1
            continue
        a, b = md5(o), md5(target)
        if a == b:
            print('СОВПАДАЕТ  %-58s  %s' % (rel, a[:12]))
            ok += 1
        else:
            print('РАЗЛИЧИЕ   %-58s  diag_old=%s dev_golden=%s' % (rel, a[:12], b[:12]))
            bad += 1
    print('')
    print('ИТОГ: совпадает=%d, различается=%d, нет цели=%d' % (ok, bad, miss))
    return 1 if (bad or miss) else 0


if __name__ == '__main__':
    sys.exit(main(sys.argv))
