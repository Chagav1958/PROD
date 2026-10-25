# -*- coding: utf-8 -*-
"""Автотест S8: восстановление при ЗАНЯТОМ исходном пути.

Сценарий S8 спеки AIS-CLEANUP-1:
    WHEN исходный путь занят THEN файл восстановлен в
    Delete\\_restored\\<ts>\\..., существующий файл НЕ перезаписан.

«Занят» = по ТОЧНОМУ пути src уже лежит другой файл (с другим содержимым).
Файл с другим именем в той же папке занятым путём НЕ является — восстановление
тогда проходит штатно (это первая версия теста поймала).

Что делает (и всё возвращает назад):
  1. Берёт запись последнего боевого прогона: dst в карантине, src свободен.
  2. Создаёт по точному пути src «занятый» файл с другим содержимым.
  3. Запускает restore.py --id <id> --yes.
  4. Проверяет: (а) занятый файл не перезаписан, (б) копия из карантина ушла в
     Delete\\_restored\\<ts>\\..., (в) из карантина убран ровно 1 файл,
     (г) dst в карантине исчез.
  5. Возвращает копию в карантин и удаляет занятый файл — состояние до теста.

Коды возврата: 0 = S8 пройден, 1 = нарушение.
Запуск: python test_restore_conflict.py
"""
import io
import json
import os
import subprocess
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))

ROOT = r"C:\AIS\AI"
DEL = os.path.join(ROOT, "Delete")
MANIFEST = os.path.join(DEL, "_manifest")
RESTORE = os.path.join(HERE, "restore.py")
OCCUPANT_MARK = "S8: содержимое занявшего файл"


def say(msg):
    sys.stdout.write(msg + "\n")
    sys.stdout.flush()


def count_dir(path):
    n = 0
    for _dp, _dn, fn in os.walk(path):
        n += len(fn)
    return n


def latest_run():
    runs = sorted(d for d in os.listdir(MANIFEST)
                  if d.startswith("run-") and os.path.isdir(os.path.join(MANIFEST, d)))
    if not runs:
        raise SystemExit("нет прогонов в %s" % MANIFEST)
    return os.path.join(MANIFEST, runs[-1])


def load_items(run_dir):
    items = []
    with io.open(os.path.join(run_dir, "items.jsonl"), encoding="utf-8") as fh:
        for line in fh:
            line = line.strip()
            if line:
                items.append(json.loads(line))
    return items


def find_restored(rel_end):
    """Файлы в Delete\\_restored, путь которых оканчивается на rel_end."""
    hits = []
    base = os.path.join(DEL, "_restored")
    for dp, _dn, fn in os.walk(base):
        for f in fn:
            full = os.path.join(dp, f)
            if full.replace("/", "\\").endswith(rel_end.replace("/", "\\")):
                hits.append(full)
    return hits


def main():
    run_dir = latest_run()
    items = load_items(run_dir)
    say("прогон: %s (%d записей)" % (os.path.basename(run_dir), len(items)))

    item = None
    for it in items:
        if os.path.exists(it["dst"]) and not os.path.exists(it["src"]):
            item = it
            break
    if item is None:
        say("ПРОПУЩЕНО: нет записи с существующим dst и свободным src")
        return 0

    item_id, src, dst = item.get("id"), item["src"], item["dst"]
    size = int(item["size"])
    rel_end = os.path.relpath(src, ROOT)

    say("проверяемая запись: id=%s" % item_id)
    say("  src: %s" % src)
    say("  dst: %s" % dst)

    if os.path.exists(src):
        say("ПРОПУЩЕНО: src уже занят: %s" % src)
        return 0

    q_before = count_dir(os.path.join(DEL, "Quarantine"))
    made_occupant = False
    fail = []
    moved_back = False
    try:
        with io.open(src, "w", encoding="utf-8") as fh:
            fh.write(OCCUPANT_MARK + "\n")
        made_occupant = True
        say("занятый файл создан по точному пути src")

        before = set(find_restored(rel_end))
        proc = subprocess.run(
            [sys.executable, RESTORE, "--id", str(item_id), "--yes"],
            cwd=HERE, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
        out = proc.stdout.decode("utf-8", "replace")
        for line in out.splitlines():
            say("  | " + line)
        say("restore.py: код возврата %d" % proc.returncode)
        if proc.returncode != 0:
            fail.append("restore.py вернул %d" % proc.returncode)

        # (а) существующий (занятый) файл НЕ перезаписан
        with io.open(src, encoding="utf-8") as fh:
            content = fh.read()
        if OCCUPANT_MARK in content:
            say("OK: занятый файл не перезаписан (содержимое сохранено)")
        else:
            fail.append("занятый файл перезаписан: %r" % content[:80])

        # (б) копия из карантина оказалась в Delete\\_restored
        new = sorted(set(find_restored(rel_end)) - before, key=os.path.getmtime)
        if new:
            got = new[-1]
            got_size = os.path.getsize(got)
            say("OK: копия в %s (размер %d)" % (got, got_size))
            if got_size != size:
                fail.append("размер копии %d != %d" % (got_size, size))
        else:
            got = None
            fail.append("копия не обнаружена в Delete\\_restored")

        # (в) из карантина убран ровно 1 файл
        q_after = count_dir(os.path.join(DEL, "Quarantine"))
        if q_after == q_before - 1:
            say("OK: из карантина убран ровно 1 файл (%d -> %d)" % (q_before, q_after))
        else:
            fail.append("карантин %d -> %d (ожидалось %d)" % (q_before, q_after, q_before - 1))

        # (г) dst в карантине исчез
        if os.path.exists(dst):
            fail.append("dst всё ещё существует: %s" % dst)

        say("S8: %s" % ("ПРОЙДЕН" if not fail else "НАРУШЕНИЯ: " + "; ".join(fail)))

        # --- возврат состояния до теста ---
        if got and os.path.exists(got):
            if not os.path.isdir(os.path.dirname(dst)):
                os.makedirs(os.path.dirname(dst))
            os.replace(got, dst)
            moved_back = True
            say("возврат: копия возвращена в карантин -> %s" % dst)

    finally:
        if made_occupant and os.path.exists(src):
            os.remove(src)
            say("возврат: занятый файл удалён -> %s" % src)

    q_final = count_dir(os.path.join(DEL, "Quarantine"))
    state_ok = (os.path.exists(dst) and os.path.getsize(dst) == size
                and not os.path.exists(src) and q_final == q_before)
    say("состояние до/после: карантин %d -> %d, dst на месте: %s, src свободен: %s"
        % (q_before, q_final, os.path.exists(dst), not os.path.exists(src)))
    if not state_ok:
        say("ВНИМАНИЕ: состояние до теста не восстановлено полностью "
            "(moved_back=%s)" % moved_back)
        return 1
    return 0 if not fail else 1


if __name__ == "__main__":
    t0 = time.time()
    rc = main()
    say("ИТОГ: код %d, %.1f с" % (rc, time.time() - t0))
    sys.exit(rc)
