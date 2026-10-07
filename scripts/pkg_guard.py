# -*- coding: utf-8 -*-
"""pkg_guard.py — страж комплектов: проверка, что все доработки задачи на месте.

Читает реестр доработок <задача>\\Describe\\manifest.json и проверяет папку комплекта:
  - для каждого объекта: файл есть; все маркеры must присутствуют;
    ни один запрещённый шаблон forbid не встречается; MD5 совпадает с эталоном.

Назначение: не допустить «тихого» отката ранее сделанных доработок при пересборке
комплекта из свежего эталона (инцидент SYBASE-19922, 05.10.2026 — потеря п.14, колонка L).

ИСПОЛЬЗОВАНИЕ
  python pkg_guard.py <папка_комплекта> [--manifest <manifest.json>]
        проверка (по умолчанию манифест = <родитель папки>\\Describe\\manifest.json)
  python pkg_guard.py <папка_комплекта> --md5
        напечатать MD5 всех объектов комплекта
  python pkg_guard.py <папка> --compare <другая_папка>
        сравнить MD5 объектов двух комплектов (найти непредвиденные расхождения)
  python pkg_guard.py <папка> --update-md5 --yes
        обновить MD5 в манифесте по текущей папке (ТОЛЬКО после осознанной проверки)

Код возврата: 0 — всё в порядке; 1 — есть проблемы.
"""
import hashlib
import io
import json
import os
import sys

DEFAULT_MANIFEST_REL = os.path.join('Describe', 'manifest.json')


def md5(p):
    return hashlib.md5(open(p, 'rb').read()).hexdigest()


def read_text(p):
    raw = open(p, 'rb').read()
    enc = 'utf-8-sig' if raw[:3] == b'\xef\xbb\xbf' else 'cp1251'
    return raw.decode(enc, 'replace')


def load_manifest(pkg, explicit):
    path = explicit or os.path.join(os.path.dirname(os.path.abspath(pkg)), DEFAULT_MANIFEST_REL)
    if not os.path.exists(path):
        print(u'НЕТ манифеста: %s' % path)
        sys.exit(1)
    with io.open(path, 'r', encoding='utf-8') as fh:
        return path, json.load(fh)


def out(s):
    try:
        sys.stdout.reconfigure(encoding='utf-8', errors='replace')
    except Exception:
        pass
    print(s)


def cmd_check(pkg, mpath, manifest, skip_missing=False):
    problems = 0
    for o in manifest.get('objects', []):
        rel = o['rel']
        p = os.path.join(pkg, rel)
        if not os.path.exists(p):
            if skip_missing:
                out(u'пропуск (нет в комплекте) %s' % rel)
                continue
            out(u'OТСУТСТВУЕТ %s' % rel)
            problems += 1
            continue
        t = read_text(p)
        miss = [m for m in o.get('must', []) if m not in t]
        bad = [b for b in o.get('forbid', []) if b in t]
        cur = md5(p)
        md5ok = (not o.get('md5')) or (cur == o['md5'])
        if miss or bad or not md5ok:
            problems += 1
            det = []
            if miss:
                det.append(u'нет маркеров=%s' % miss)
            if bad:
                det.append(u'запрещено=%s' % bad)
            if not md5ok:
                det.append(u'md5=%s (эталон %s)' % (cur[:12], o['md5'][:12]))
            out(u'ОШИБКА %s: %s' % (rel, u'; '.join(det)))
        else:
            out(u'OK     %s' % rel)
    out(u'\nМанифест: %s' % mpath)
    out(u'ИТОГ: %s' % (u'все доработки на месте' if not problems else u'ПРОБЛЕМ = %d' % problems))
    return 0 if not problems else 1


def cmd_md5(pkg, manifest):
    for o in manifest.get('objects', []):
        p = os.path.join(pkg, o['rel'])
        out(u'%s  %s' % (md5(p) if os.path.exists(p) else 'НЕТ         ', o['rel']))
    return 0


def cmd_compare(pkg, other, manifest):
    diff = 0
    for o in manifest.get('objects', []):
        a = os.path.join(pkg, o['rel'])
        b = os.path.join(other, o['rel'])
        ha = md5(a) if os.path.exists(a) else None
        hb = md5(b) if os.path.exists(b) else None
        if ha != hb:
            diff += 1
            out(u'РАСХОЖДЕНИЕ %s\n    %s = %s\n    %s = %s' % (
                o['rel'], os.path.basename(pkg), (ha or 'НЕТ')[:12],
                os.path.basename(other), (hb or 'НЕТ')[:12]))
    out(u'\nИТОГ: расхождений = %d' % diff)
    return 0 if diff == 0 else 1


def cmd_update_md5(pkg, mpath, manifest):
    n = 0
    for o in manifest.get('objects', []):
        p = os.path.join(pkg, o['rel'])
        if os.path.exists(p):
            o['md5'] = md5(p)
            n += 1
    with io.open(mpath, 'w', encoding='utf-8') as fh:
        json.dump(manifest, fh, ensure_ascii=False, indent=2)
    out(u'обновлено MD5: %d -> %s' % (n, mpath))
    return 0


def main(argv):
    if not argv or argv[0] in ('-h', '--help'):
        out(__doc__)
        return 0
    pkg = argv[0]
    manifest_path = None
    compare = None
    do_md5 = False
    update = False
    yes = False
    skip_missing = False
    i = 1
    while i < len(argv):
        a = argv[i]
        if a == '--manifest':
            i += 1
            manifest_path = argv[i]
        elif a == '--compare':
            i += 1
            compare = argv[i]
        elif a == '--md5':
            do_md5 = True
        elif a == '--update-md5':
            update = True
        elif a == '--yes':
            yes = True
        elif a == '--skip-missing':
            skip_missing = True
        i += 1

    mpath, manifest = load_manifest(pkg, manifest_path)
    if do_md5:
        return cmd_md5(pkg, manifest)
    if compare:
        return cmd_compare(pkg, compare, manifest)
    if update:
        if not yes:
            out(u'--update-md5 требует --yes (осознанное действие)')
            return 2
        return cmd_update_md5(pkg, mpath, manifest)
    return cmd_check(pkg, mpath, manifest, skip_missing=skip_missing)


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
