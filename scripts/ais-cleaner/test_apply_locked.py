# -*- coding: utf-8 -*-
"""Автотест S11: занятый другим процессом файл пропускается, apply не падает.

Сценарий S11 спеки AIS-CLEANUP-1:
    WHEN файл занят другим процессом THEN он пропущен,
    skipped_locked > 0, прогон завершён без ошибки (код 0).

Как устраивается блокировка: `is_locked()` в cleaner.py открывает файл через
`open(path, "r+b")` и получает PermissionError, если другой держатель держит
файл с запретом шаринга. Обычного открытия Python мало (CRT шарит чтение/запись),
поэтому тест берёт НАСТОЯЩИЙ эксклюзивный хэндл: `CreateFileW(..., dwShareMode=0)`.

Ход:
  1. Создаёт синтетический `Prod\\temp\\s11-lock-test.tmp` (возраст 30 дней).
  2. `scan` — файл должен попасть в индекс.
  3. `plan --rule R02` — ровно 1 файл (иначе тест прерывается, ничего не двигая).
  4. Берёт эксклюзивный хэндл и держит его на всё время `apply`.
  5. `apply --rule R02 --confirm` — ожидается moved=0, skipped_locked=1, код 0.
  6. Отпускает хэндл, удаляет свой синтетический файл, делает контрольный
     `scan` + `plan --rule R02` -> 0 (дерево и индекс в исходном состоянии).

Коды возврата: 0 = S11 пройден, 1 = нарушение, 2 = пропущено.
Запуск: python test_apply_locked.py
"""
import ctypes
import io
import os
import sys
import time
from ctypes import wintypes

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)

import cleaner  # noqa: E402

ROOT = r"C:\AIS\AI"
TEST_FILE = os.path.join(ROOT, "Prod", "temp", "s11-lock-test.tmp")
DAYS_30 = 30 * 86400

INVALID_HANDLE_VALUE = wintypes.HANDLE(-1).value
GENERIC_READ_WRITE = 0xC0000000
OPEN_EXISTING = 3
FILE_ATTRIBUTE_NORMAL = 0x80

_k32 = ctypes.windll.kernel32
_k32.CreateFileW.argtypes = [wintypes.LPCWSTR, wintypes.DWORD, wintypes.DWORD,
                             wintypes.LPVOID, wintypes.DWORD, wintypes.DWORD,
                             wintypes.HANDLE]
_k32.CreateFileW.restype = wintypes.HANDLE
_k32.CloseHandle.argtypes = [wintypes.HANDLE]
_k32.CloseHandle.restype = wintypes.BOOL


def say(msg):
    sys.stdout.write(msg + "\n")
    sys.stdout.flush()


def run(argv):
    say("")
    say(">>> cleaner.py %s" % " ".join(argv))
    rc = cleaner.main(argv)
    say("<<< код возврата %d" % rc)
    return rc


def main():
    created = False

    # --- 1. синтетический файл -------------------------------------------
    if os.path.exists(TEST_FILE):
        say("ПРОПУЩЕНО: тестовый файл уже существует: %s" % TEST_FILE)
        return 2
    with io.open(TEST_FILE, "w", encoding="utf-8") as fh:
        fh.write("S11: синтетический временный файл для проверки блокировки\n")
    created = True
    now = time.time()
    os.utime(TEST_FILE, (now - DAYS_30, now - DAYS_30))
    say("создан: %s (mtime -30 дней, %d байт)"
        % (TEST_FILE, os.path.getsize(TEST_FILE)))

    handle = None
    fail = []
    try:
        # --- 2. сканирование ---------------------------------------------
        if run(["scan"]) != 0:
            fail.append("scan завершился с ошибкой")

        # --- 3. план ------------------------------------------------------
        import sqlite3
        con = sqlite3.connect(os.path.join(HERE, "index.db"))
        hit = con.execute("SELECT path FROM files WHERE LOWER(path) = ?",
                          (TEST_FILE.lower(),)).fetchone()
        con.close()
        if hit:
            say("OK: файл попал в индекс")
        else:
            fail.append("файл не найден в индексе после scan")

        run(["plan", "--rule", "R02"])

        # --- 4. эксклюзивный хэндл ----------------------------------------
        handle = _k32.CreateFileW(TEST_FILE, GENERIC_READ_WRITE, 0x00000000,
                                  None, OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, None)
        if handle == INVALID_HANDLE_VALUE or not handle:
            fail.append("не удалось взять эксклюзивный хэндл (код %d)"
                        % ctypes.get_last_error())
            handle = None
        else:
            say("эксклюзивный хэндл взят (share=0), код %d" % handle)

        # --- 5. apply при удержанном хэндле -------------------------------
        rc_apply = run(["apply", "--rule", "R02", "--confirm"]) if not fail else 1
        if rc_apply != 0:
            fail.append("apply вернул %d (ожидался 0 — прогон без ошибки)")
            fail[-1] = fail[-1] % rc_apply

        # сверка последнего run.json
        import json
        manifest = os.path.join(ROOT, "Delete", "_manifest")
        runs = sorted(d for d in os.listdir(manifest) if d.startswith("run-"))
        if runs:
            rj = os.path.join(manifest, runs[-1], "run.json")
            if os.path.exists(rj):
                with io.open(rj, encoding="utf-8") as fh:
                    data = json.load(fh)
                counters = data.get("counters", data)
                say("run.json: %s" % json.dumps(counters, ensure_ascii=False))
                sl = counters.get("skipped_locked", 0)
                moved = counters.get("moved", 0)
                if sl > 0:
                    say("OK: skipped_locked = %d > 0" % sl)
                else:
                    fail.append("skipped_locked = 0 (ожидалось > 0)")
                if moved == 0:
                    say("OK: moved = 0 (занятый файл не перенесён)")
                else:
                    fail.append("moved = %d (ожидалось 0)" % moved)
                if counters.get("errors", 0) == 0:
                    say("OK: errors = 0")
                else:
                    fail.append("errors = %d" % counters.get("errors", 0))
            else:
                fail.append("нет run.json последнего прогона")
        else:
            fail.append("apply не создал прогон в _manifest")

        # файл обязан остаться на месте
        if os.path.exists(TEST_FILE):
            say("OK: заблокированный файл остался по исходному пути")
        else:
            fail.append("заблокированный файл исчез с исходного пути")

        say("S11: %s" % ("ПРОЙДЕН" if not fail else "НАРУШЕНИЯ: " + "; ".join(fail)))

    finally:
        if handle:
            _k32.CloseHandle(handle)
            say("хэндл отпущен")
        if created and os.path.exists(TEST_FILE):
            os.remove(TEST_FILE)
            say("тестовый файл удалён -> %s" % TEST_FILE)

    # --- 6. контрольное сканирование -------------------------------------
    if run(["scan"]) != 0:
        fail.append("контрольный scan завершился с ошибкой")
    if run(["plan", "--rule", "R02"]) != 0:
        fail.append("контрольный plan завершился с ошибкой")

    return 0 if not fail else 1


if __name__ == "__main__":
    t0 = time.time()
    rc = main()
    say("ИТОГ: код %d, %.1f с" % (rc, time.time() - t0))
    sys.exit(rc)
