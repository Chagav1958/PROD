# -*- coding: utf-8 -*-
"""make_manifest.py (ОБЩИЙ, для всех задач) — сформировать/обновить реестр доработок задачи.

Реестр (`<папка_задачи>\\Describe\\manifest.json`) — машиночитаемый перечень объектов
задачи: путь, эталонная MD5, обязательные маркеры доработок (must) и запрещённые
«откатные» шаблоны (forbid). Проверяется стражем scripts\\pkg_guard.py.

ИСПОЛЬЗОВАНИЕ
  python C:\\AIS\\AI\\Prod\\scripts\\make_manifest.py <папка_комплекта>
        [--task <папка_задачи>] [--markers <markers.json>]
  --task     куда писать Describe\\manifest.json (по умолчанию — родитель папки комплекта)
  --markers  файл вида {"<фрагмент_пути>": {"must": [...], "forbid": [...]}};
             ключи — фрагменты относительного пути в НИЖНЕМ регистре (суффикс/подстрока).
             Если не задан — маркеры берутся из существующего manifest.json (сохраняются),
             иначе пустые.

Пример: python scripts\\make_manifest.py "...\\SYBASE-19922\\Ready_2026_10_05__11_22" ^
             --markers "...\\SYBASE-19922\\Describe\\markers.json"
"""
import hashlib
import io
import json
import os
import sys

SKIP = ('ИНСТРУКЦИЯ.MD', 'MANIFEST.JSON', 'MARKERS.JSON')


def md5(p):
    return hashlib.md5(open(p, 'rb').read()).hexdigest()


def norm(s):
    return s.replace('/', '\\')


def load_json(p):
    with io.open(p, 'r', encoding='utf-8-sig') as fh:
        return json.load(fh)


def marker_for(rel, table):
    low = norm(rel).lower()
    for key, val in table.items():
        if low.endswith(norm(key).lower()) or norm(key).lower() in low:
            return val.get('must', []), val.get('forbid', [])
    return [], []


def main(argv):
    if not argv or argv[0] in ('-h', '--help'):
        out(__doc__)
        return 0
    pkg = os.path.abspath(argv[0])
    task = os.path.dirname(pkg)
    markers_file = None
    i = 1
    while i < len(argv):
        if argv[i] == '--task':
            i += 1
            task = os.path.abspath(argv[i])
        elif argv[i] == '--markers':
            i += 1
            markers_file = argv[i]
        i += 1

    mpath = os.path.join(task, 'Describe', 'manifest.json')

    # таблица маркеров: приоритет --markers > существующий manifest
    table = {}
    if markers_file and os.path.exists(markers_file):
        table = load_json(markers_file)
        src_table = 'markers.json'
    elif os.path.exists(mpath):
        old = load_json(mpath)
        for o in old.get('objects', []):
            if o.get('must') or o.get('forbid'):
                table[o['rel'].lower()] = {'must': o.get('must', []), 'forbid': o.get('forbid', [])}
        src_table = 'существующий manifest.json'
    else:
        src_table = 'нет (маркеры пустые)'

    objs = []
    for dp, dn, fs in os.walk(pkg):
        for f in sorted(fs):
            if f.upper() in SKIP:
                continue
            p = os.path.join(dp, f)
            rel = norm(os.path.relpath(p, pkg))
            must, forbid = marker_for(rel, table)
            objs.append({'rel': rel, 'md5': md5(p), 'must': must, 'forbid': forbid})

    task_name = os.path.basename(task)
    manifest = {
        'task': task_name,
        'updated': __import__('datetime').date.today().isoformat(),
        'source_of_truth': 'PB: C:\\AIS\\AI\\Prod\\PB_Current; SQL: BD\\<server>\\golden',
        'markers_source': src_table,
        'objects': objs,
    }
    os.makedirs(os.path.dirname(mpath), exist_ok=True)
    with io.open(mpath, 'w', encoding='utf-8') as fh:
        json.dump(manifest, fh, ensure_ascii=False, indent=2)
    out(u'manifest -> %s  (%d объектов; маркеры: %s)' % (mpath, len(objs), src_table))
    out(u'затем проверьте: python scripts\\pkg_guard.py "%s"' % pkg)
    return 0


def out(s):
    try:
        sys.stdout.reconfigure(encoding='utf-8', errors='replace')
    except Exception:
        pass
    print(s)


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
