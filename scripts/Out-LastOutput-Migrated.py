#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Out-LastOutput-Migrated.py — команда ОБР/OUT: анализ вывода ДО (GOVT-13 S11).

Ключевое отличие от старого Out-LastOutput.ps1:
  источник берётся ЯВНО из события ДО (``Prod\\logs\\do\\<имя>\\last_event.json``),
  а НЕ по свежести ``%TEMP%\\tech_journal_*.log``. Поэтому при двух открытых ДО
  команда анализирует УКАЗАННЫЙ (``--do-name``), а не «самый свежий».

Режимы:
  * ``--do-name <имя>`` — проанализировать указанное ДО (детерминированно);
  * ``--list``          — показать все ДО с их последним событием;
  * ``--all``           — проанализировать все ДО с событиями;
  * без аргументов      — одно ДО → оно; ноль → подсказка; два и более → отказ
                          (неоднозначно, требуется ``--do-name``);
  * ``--legacy``        — добавить старые источники (совместимость 1 релиз):
                          ``Prod\\temp\\last_output.log`` и ``%TEMP%\\tech_journal_*.log``.

Коды возврата: 0 — успех; 1 — ошибка; 3 — нет источника / неоднозначно.
"""

import argparse
import io
import json
import os
import shutil
import sys
import tempfile
from datetime import datetime
from pathlib import Path

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import do_common as dc  # noqa: E402

try:
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    sys.stderr.reconfigure(encoding="utf-8", errors="replace")
except Exception:
    pass

EXIT_OK, EXIT_ERR, EXIT_NO_SOURCE = 0, 1, 3


def read_content(path, tail=None):
    try:
        text = io.open(path, encoding="utf-8", errors="replace").read()
    except OSError as e:
        return None, str(e)
    if tail and tail > 0:
        lines = text.splitlines()
        text = "\n".join(lines[-tail:])
    return text, None


def analyze_do(name, tail=None):
    """Явный анализ указанного ДО. Возвращает dict-результат."""
    ev = dc.read_last_event(name)
    if not ev:
        return {
            "do": name, "ok": False, "reason": "нет события ДО",
            "hint": "ДО не запускалось после миграции. Список: --list; старые пути: --legacy.",
        }
    path, source = dc.resolve_journal(ev)
    if path is None:
        return {"do": name, "ok": False, "reason": source, "event": ev}
    content, err = read_content(path, tail)
    res = {
        "do": name,
        "ok": err is None,
        "source": source,
        "event": ev.get("event"),
        "event_ts": ev.get("ts"),
        "journal": str(path),
        "exists": Path(path).exists(),
        "content": content,
    }
    if err:
        res["reason"] = err
    return res


def print_do_result(r, path_only=False, as_json=False):
    if as_json:
        return
    if not r.get("ok"):
        print("=== ДО '%s': НЕТ ВЫВОДА ===" % r.get("do"))
        print("Причина: %s" % r.get("reason"))
        if r.get("hint"):
            print(r["hint"])
        return
    print("=== ВЫБРАН ЛОГ [%s] ===" % r["do"])
    print("Источник: %s" % r.get("source"))
    print("Путь: %s" % r["journal"])
    if r.get("event_ts"):
        print("Событие ДО: %s (%s)" % (r["event_ts"], r.get("event")))
    print("")
    if not path_only and r.get("content") is not None:
        print(r["content"])


def cmd_list(as_json=False):
    events = dc.list_events()
    if as_json:
        print(json.dumps({"count": len(events), "events": events}, ensure_ascii=False, indent=2))
        return EXIT_OK
    if not events:
        print("Активных ДО с событиями нет (каталог %s)." % dc.LOGS_DO_ROOT)
        print("Старые источники: --legacy")
        return EXIT_OK
    print("ДО с последним событием (%d):" % len(events))
    for ev in events:
        path, source = dc.resolve_journal(ev)
        mark = "OK " if path and Path(path).exists() else "НЕТ"
        print("  [%s] %-18s %s  %s" % (mark, ev.get("do"), ev.get("ts"), path))
    print("\nВыбрать конкретное: --do-name <имя>")
    return EXIT_OK


def cmd_legacy(hours, tail, path_only, as_json, all_sources=False):
    srcs = dc.legacy_sources()
    cutoff = datetime.now().timestamp() - hours * 3600
    fresh = [s for s in srcs if s["mtime"] > cutoff]
    if not fresh:
        msg = "Нет старых источников свежее %d ч." % hours
        if as_json:
            print(json.dumps({"legacy": True, "count": 0, "message": msg}, ensure_ascii=False))
        else:
            print(msg)
        return EXIT_NO_SOURCE
    fresh.sort(key=lambda s: s["mtime"], reverse=True)
    chosen = fresh if all_sources else fresh[:1]
    if as_json:
        print(json.dumps({"legacy": True, "count": len(chosen), "total_fresh": len(fresh), "sources": [
            {"source": s["source"], "path": s["path"],
             "time": datetime.fromtimestamp(s["mtime"]).strftime("%Y-%m-%d %H:%M:%S")} for s in chosen]},
            ensure_ascii=False, indent=2))
        return EXIT_OK
    for s in chosen:
        content, err = read_content(s["path"], tail)
        print("=== СТАРЫЙ ИСТОЧНИК [%s] ===" % s["source"])
        print("Путь: %s" % s["path"])
        print("Время: %s" % datetime.fromtimestamp(s["mtime"]).strftime("%Y-%m-%d %H:%M:%S"))
        print("")
        if not path_only and content is not None:
            print(content)
    return EXIT_OK


def cmd_selftest():
    """Самопроверка: при двух ДО команда выбирает УКАЗАННОЕ, а не свежайшее."""
    tmp = Path(tempfile.mkdtemp(prefix="obr_selftest_"))
    ok = True

    def chk(title, cond):
        nonlocal ok
        print("  %s %s" % ("OK " if cond else "FAIL", title))
        ok = ok and bool(cond)

    saved_root = dc.LOGS_DO_ROOT
    try:
        dc.LOGS_DO_ROOT = str(tmp / "logs_do")
        # два «открытых» ДО; у DO-OLD событие СВЕЖЕЕ, у DO-NEW — старее
        for name, ts, text in (("DO-OLD", "2026-01-01T10:00:00", "старый вывод"),
                               ("DO-NEW", "2026-01-01T09:00:00", "нужный вывод")):
            d = Path(dc.LOGS_DO_ROOT) / name
            d.mkdir(parents=True, exist_ok=True)
            j = d / ("tech_journal_%s.log" % ts.replace(":", ""))
            j.write_text(text, encoding="utf-8")
            dc._atomic_write_json(d / "last_event.json", {
                "do": name, "event": "start", "ts": ts, "pid": 1,
                "journal": str(j), "journal_dir": str(d),
            })
        events = dc.list_events()
        chk("видно два ДО", len(events) == 2)
        r = analyze_do("DO-NEW")
        chk("выбрано УКАЗАННОЕ ДО", r.get("ok") and "нужный вывод" in (r.get("content") or ""))
        chk("свежесть НЕ влияет", "старый вывод" not in (r.get("content") or ""))
        r2 = analyze_do("DO-OLD")
        chk("второе ДО тоже читается", r2.get("ok") and "старый вывод" in (r2.get("content") or ""))
        r3 = analyze_do("DO-НЕТ")
        chk("несуществующее ДО -> отказ", r3.get("ok") is False)
    finally:
        dc.LOGS_DO_ROOT = saved_root
        shutil.rmtree(tmp, ignore_errors=True)
    print("\nИТОГ ОБР: " + ("OK — все проверки пройдены" if ok else "ЕСТЬ ОШИБКИ"))
    return EXIT_OK if ok else EXIT_ERR


def main(argv=None):
    ap = argparse.ArgumentParser(
        prog="Out-LastOutput-Migrated.py",
        description="ОБР/OUT — анализ вывода указанного ДО (явный источник, не %%TEMP%%).")
    ap.add_argument("--do-name", default=None, help="имя ДО (каталог Prod\\logs\\do\\<имя>)")
    ap.add_argument("--list", action="store_true", help="список ДО с последним событием")
    ap.add_argument("--all", action="store_true", help="анализировать все ДО с событиями")
    ap.add_argument("--json", action="store_true", help="машиночитаемый вывод")
    ap.add_argument("--path-only", action="store_true", help="только путь к журналу")
    ap.add_argument("--tail", type=int, default=0, help="последние N строк (0 — весь журнал)")
    ap.add_argument("--legacy", action="store_true", help="добавить старые пути (1 релиз)")
    ap.add_argument("--hours", type=int, default=2, help="окно свежести для --legacy (часы)")
    ap.add_argument("--selftest", action="store_true", help="самопроверка выбора ДО")
    a = ap.parse_args(argv)

    if a.selftest:
        return cmd_selftest()
    if a.list:
        return cmd_list(as_json=a.json)

    if a.do_name:
        r = analyze_do(a.do_name, tail=a.tail)
        if a.json:
            print(json.dumps(r, ensure_ascii=False, indent=2))
            return EXIT_OK if r.get("ok") else EXIT_NO_SOURCE
        print_do_result(r, path_only=a.path_only)
        return EXIT_OK if r.get("ok") else EXIT_NO_SOURCE

    if a.all:
        events = dc.list_events()
        if not events:
            if a.legacy:
                return cmd_legacy(a.hours, a.tail, a.path_only, a.json, all_sources=True)
            print("Активных ДО с событиями нет. Список: --list; старые пути: --legacy")
            return EXIT_NO_SOURCE
        results = [analyze_do(e["do"], tail=a.tail) for e in events]
        if a.json:
            print(json.dumps({"results": results}, ensure_ascii=False, indent=2))
            return EXIT_OK
        for r in results:
            print_do_result(r, path_only=a.path_only)
            print("")
        return EXIT_OK

    # без явного имени: детерминированно — только если ДО ровно одно
    events = dc.list_events()

    if a.legacy:
        rc = cmd_legacy(a.hours, a.tail, a.path_only, a.json, all_sources=False)
        if rc == EXIT_OK:
            return EXIT_OK
        # старых источников нет — продолжаем работу с ДО

    if len(events) == 1:
        r = analyze_do(events[0]["do"], tail=a.tail)
        if a.json:
            print(json.dumps(r, ensure_ascii=False, indent=2))
            return EXIT_OK if r.get("ok") else EXIT_NO_SOURCE
        print_do_result(r, path_only=a.path_only)
        return EXIT_OK if r.get("ok") else EXIT_NO_SOURCE

    if len(events) > 1:
        # ГЛАВНОЕ: НЕ выбираем «самый свежий» — это и была ошибка старого скрипта
        if a.json:
            print(json.dumps({"ambiguous": True, "count": len(events),
                              "events": events}, ensure_ascii=False, indent=2))
        else:
            print("Открыто ДО: %d — выберите явно (--do-name):" % len(events))
            for ev in events:
                print("  - %-18s %s" % (ev.get("do"), ev.get("ts")))
        return EXIT_NO_SOURCE

    print("Нет активных ДО с событиями (каталог %s)." % dc.LOGS_DO_ROOT)
    print("Действия: --list (кто открыт), --do-name <имя>, --legacy (старые пути).")
    return EXIT_NO_SOURCE


if __name__ == "__main__":
    sys.exit(main())
