# -*- coding: utf-8 -*-
"""Запись результата недельного цикла службы: cycle-state.json + cycle-log.jsonl.

Назначение
----------
Стандартный шаг службы после цикла (Разведка / Аналитика): зафиксировать факты —
когда запускался цикл, какой результат, какие ресурсы использовались, что
обнаружено и взято в обработку, куда перенесена обработанная информация.
Запись ведётся в единый файл состояния цикла, который читает ДО-пульт GOVT
(таб службы, блок «Недельный цикл»).

Файлы
-----
    C:\\AIS\\AI\\Service\\docs\\recon\\cycle-state.json  — состояние (последний цикл по юниту);
    C:\\AIS\\AI\\Service\\docs\\recon\\cycle-log.jsonl   — журнал событий цикла (append-only).

Использование
-------------
    python cycle_report.py --unit razvedka_weekly --service Разведка \
        --result "успешно" \
        --fact "Ресурсы поиска=websearch; справочник ai-agents; знания ais-catalog; changelog инструментов" \
        --fact "Обнаружено и взято в обработку=досье A, досье B" \
        --fact "Куда перенесена обработанная информация=Service\\docs\\recon\\...; знание ais-catalog; передано Аналитике" \
        --notes "первый цикл"

Каждый факт задаётся парой «метка=значение». Метки подписывает служба; ДО-пульт
показывает их как есть.

Код возврата: 0 — запись выполнена, 2 — ошибка.
"""
from __future__ import annotations

import argparse
import datetime
import json
import os
import sys

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8")

RECON_DIR = os.environ.get("GOVTPULT_RECON_DIR", r"C:\AIS\AI\Service\docs\recon")
STATE_FILE = os.path.join(RECON_DIR, "cycle-state.json")
LOG_FILE = os.path.join(RECON_DIR, "cycle-log.jsonl")


def load_state() -> dict:
    if not os.path.exists(STATE_FILE):
        return {"schema": "recon-cycle-state/1.0", "updated": "", "cycles": {}}
    try:
        with open(STATE_FILE, encoding="utf-8-sig") as f:
            st = json.load(f)
        if not isinstance(st, dict):
            raise ValueError("корень не объект")
        st.setdefault("cycles", {})
        return st
    except Exception:
        return {"schema": "recon-cycle-state/1.0", "updated": "", "cycles": {}}


def save_state(state: dict) -> None:
    os.makedirs(RECON_DIR, exist_ok=True)
    tmp = STATE_FILE + ".tmp"
    with open(tmp, "w", encoding="utf-8") as f:
        json.dump(state, f, ensure_ascii=False, indent=2)
    os.replace(tmp, STATE_FILE)


def append_log(rec: dict) -> None:
    try:
        os.makedirs(RECON_DIR, exist_ok=True)
        with open(LOG_FILE, "a", encoding="utf-8") as f:
            f.write(json.dumps(rec, ensure_ascii=False) + "\n")
    except Exception:
        pass


def build_parser() -> argparse.ArgumentParser:
    p = argparse.ArgumentParser(
        prog="cycle_report.py",
        description="Запись результата недельного цикла службы в cycle-state.json")
    p.add_argument("--unit", required=True, help="идентификатор юнита, напр. razvedka_weekly")
    p.add_argument("--service", default="", help="человеческое имя службы")
    p.add_argument("--result", default="", help="результат цикла (кратко)")
    p.add_argument("--fact", dest="facts", action="append", default=[],
                   help="факт в виде «метка=значение», можно повторять")
    p.add_argument("--facts-file", dest="facts_file", default="",
                   help="UTF-8-файл с фактами: строки «метка=значение» "
                        "либо JSON-массив объектов {label, value} "
                        "(надёжнее, чем кириллица в командной строке)")
    p.add_argument("--notes", default="", help="произвольные заметки")
    return p


def facts_from_file(path: str) -> list:
    """Прочитать факты из UTF-8-файла (строки «метка=значение» или JSON-массив)."""
    if not path or not os.path.exists(path):
        return []
    with open(path, encoding="utf-8-sig") as f:
        text = f.read()
    stripped = text.lstrip()
    if stripped.startswith("["):
        try:
            arr = json.loads(text)
            out = []
            for it in arr:
                if isinstance(it, dict) and it.get("label") is not None:
                    out.append({"label": str(it.get("label", "")).strip(),
                                "value": str(it.get("value", "")).strip()})
            return out
        except Exception:
            pass
    out = []
    for line in text.splitlines():
        line = line.strip()
        if not line or line.startswith("#"):
            continue
        if "=" in line:
            label, value = line.split("=", 1)
            out.append({"label": label.strip(), "value": value.strip()})
        else:
            out.append({"label": "Факт", "value": line})
    return out


def main(argv=None) -> int:
    args = build_parser().parse_args(argv)
    ts = datetime.datetime.now().strftime("%Y-%m-%d %H:%M")

    facts = []
    for raw in args.facts:
        if "=" in raw:
            label, value = raw.split("=", 1)
            facts.append({"label": label.strip(), "value": value.strip()})
        elif raw.strip():
            facts.append({"label": "Факт", "value": raw.strip()})
    if args.facts_file:
        facts.extend(facts_from_file(args.facts_file))

    state = load_state()
    entry = state["cycles"].get(args.unit) or {}
    entry["unit"] = args.unit
    entry["service"] = args.service or entry.get("service", "")
    entry["last_run"] = ts
    entry["result"] = args.result
    entry["facts"] = facts
    entry["notes"] = args.notes
    state["cycles"][args.unit] = entry
    state["updated"] = ts

    try:
        save_state(state)
    except Exception as ex:
        print(json.dumps({"ok": False, "error": str(ex)}, ensure_ascii=False, indent=2))
        return 2

    append_log({
        "ts": ts,
        "unit": args.unit,
        "service": entry.get("service", ""),
        "event": "report",
        "result": args.result,
        "facts_count": len(facts),
    })

    print(json.dumps({
        "ok": True,
        "unit": args.unit,
        "service": entry.get("service", ""),
        "last_run": ts,
        "result": args.result,
        "facts": facts,
        "state_file": STATE_FILE,
    }, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    sys.exit(main())
