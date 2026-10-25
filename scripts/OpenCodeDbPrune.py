#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Обслуживание opencode.db: отчёт по сессиям и (по ключу) удаление старых.

Запуск (при ЗАКРЫТОМ OpenCode!):
  python OpenCodeDbPrune.py                 # только отчёт (ничего не меняет)
  python OpenCodeDbPrune.py --days 90       # отчёт: что будет удалено (сессии старше 90 дней)
  python OpenCodeDbPrune.py --apply --days 90 --yes   # бэкап + удаление
"""
import os
import sys
import sqlite3
import datetime
import shutil

DB = r'C:\Users\vchaga\.local\share\opencode\opencode.db'
BK_DIR = r'C:\AIS\AI\Service\backups\opencode-db'


def connect(ro=True):
    if ro:
        return sqlite3.connect('file:' + DB.replace('\\', '/') + '?mode=ro', uri=True, timeout=30)
    return sqlite3.connect(DB, timeout=60)


def fks(con):
    out = []
    for (t,) in con.execute("SELECT name FROM sqlite_master WHERE type='table'").fetchall():
        try:
            for row in con.execute('PRAGMA foreign_key_list("%s")' % t):
                out.append((t, row[2], row[3], row[4], row[6]))  # table, ref_table, from, to, on_delete
        except Exception:
            pass
    return out


def report():
    con = connect(True)
    cur = con.cursor()
    print('=== opencode.db ===')
    print('размер файла:', os.path.getsize(DB), 'байт')
    print('page_count:', cur.execute('PRAGMA page_count').fetchone()[0],
          '| freelist:', cur.execute('PRAGMA freelist_count').fetchone()[0])
    print()
    print('=== внешние ключи (для корректного удаления) ===')
    for t, rt, f, to, od in fks(con):
        print('  %s.%s -> %s.%s  ON DELETE %s' % (t, f, rt, to, od))
    print()
    print('=== сессии по возрасту (session_v2) ===')
    try:
        rows = cur.execute(
            "SELECT date(time_created/1000,'unixepoch') AS d, COUNT(*) FROM session_v2 GROUP BY d ORDER BY d DESC LIMIT 15"
        ).fetchall()
        for d, c in rows:
            print('  %s : %s' % (d, c))
        total = cur.execute('SELECT COUNT(*) FROM session_v2').fetchone()[0]
        print('  ВСЕГО сессий session_v2:', total)
    except Exception as e:
        print('  (нет session_v2.time_created?)', e)
    print()
    print('=== объёмы таблиц (строк) ===')
    for t in ('session', 'session_v2', 'message', 'part', 'session_message'):
        try:
            print('  %-16s %s' % (t, cur.execute('SELECT COUNT(*) FROM "%s"' % t).fetchone()[0]))
        except Exception as e:
            print('  %-16s ?' % t)
    con.close()


def apply(days, yes):
    if not yes:
        print('Отказ: для удаления нужен флаг --yes')
        return 2
    con = connect(False)
    cur = con.cursor()
    cutoff = int((datetime.datetime.now() - datetime.timedelta(days=days)).timestamp() * 1000)
    ids = [r[0] for r in cur.execute('SELECT id FROM session_v2 WHERE time_created < ?', (cutoff,)).fetchall()]
    print('Сессий старше %d дней: %d' % (days, len(ids)))
    if not ids:
        con.close()
        return 0
    os.makedirs(BK_DIR, exist_ok=True)
    bk = os.path.join(BK_DIR, 'opencode_before_prune_%s.db' % datetime.datetime.now().strftime('%Y%m%d_%H%M%S'))
    print('бэкап ->', bk)
    bck = sqlite3.connect(bk)
    with bck:
        con.backup(bck)
    bck.close()
    cur.execute('PRAGMA foreign_keys=ON')
    q = ','.join('?' * len(ids))
    # дочерние таблицы по известным FK (страховка), затем сама сессия
    for sql in (
        'DELETE FROM part WHERE message_id IN (SELECT id FROM message WHERE session_id IN (%s))' % q,
        'DELETE FROM message WHERE session_id IN (%s)' % q,
        'DELETE FROM session_message WHERE session_id IN (%s)' % q,
        'DELETE FROM session WHERE id IN (%s)' % q,
        'DELETE FROM session_v2 WHERE id IN (%s)' % q,
    ):
        try:
            cur.execute(sql, ids)
        except Exception as e:
            print('  (пропуск: %s)' % str(e)[:80])
    con.commit()
    print('VACUUM...')
    con.execute('VACUUM')
    con.close()
    print('Готово. Размер после:', os.path.getsize(DB))
    return 0


def main(argv):
    if '--apply' in argv:
        days = 90
        if '--days' in argv:
            days = int(argv[argv.index('--days') + 1])
        return apply(days, '--yes' in argv)
    if '--days' in argv:
        days = int(argv[argv.index('--days') + 1])
        con = connect(True)
        cutoff = int((datetime.datetime.now() - datetime.timedelta(days=days)).timestamp() * 1000)
        n = con.execute('SELECT COUNT(*) FROM session_v2 WHERE time_created < ?', (cutoff,)).fetchone()[0]
        print('Сессий старше %d дней (кандидаты на удаление): %d' % (days, n))
        con.close()
    report()
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
