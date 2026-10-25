#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Regenerate config/abbreviations_data.json from live rule sources.

Sources (read-only, utf-8-sig):
  rules/abbreviations.md  - section tables -> tabs (reference tabs wholesale,
                            command sections merged into "Команды")
  AGENTS.md               - "| Команда | Действие |" table -> merged into "Команды"
  Prod/tasks, C:/AIS/1 Release - discovered task keys -> "Проектные" tab

Target: config/abbreviations_data.json (utf-8, CRLF, no trailing newline).
Backup of previous version: archives/ABBR/abbreviations_data_<ts>.json

Usage: update_abbreviations.py [--dry-run]
Stdout is ASCII-only (PS 5.1 console mangles Cyrillic); details go to
temp/abbreviations_update_report.txt (utf-8).
"""

import json
import os
import re
import shutil
import sys
from datetime import datetime

PROD = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MD_PATH = os.path.join(PROD, "rules", "abbreviations.md")
AGENTS_PATH = os.path.join(PROD, "AGENTS.md")
# GOVT-13 S2: правила проекта двухуровневые (GOVT-10) — база (AGENTS.md)
# + расширение проекта (.opencode/agents-ais.md). Читать ОБА, иначе теряются
# команды проекта (ПРОДОБР, СБОРКА, DEBUG, СТРАЖ, ГОТОВ и др.).
AGENTS_PATHS = [
    AGENTS_PATH,
    os.path.join(PROD, ".opencode", "agents-ais.md"),
]
JSON_PATH = os.path.join(PROD, "config", "abbreviations_data.json")
BACKUP_DIR = os.path.join(PROD, "archives", "ABBR")
REPORT_PATH = os.path.join(PROD, "temp", "abbreviations_update_report.txt")
RELEASE_ROOT = r"C:\AIS\1 Release"

# md section -> (json tab header, columns); positional mapping
SECTION_TABS = {
    "Каталоги и наборы": ("Каталоги", ["Abbr", "Value", "Desc"]),
    "Серверы и базы данных": ("Серверы и БД", ["Name", "Type", "Desc"]),
    "Типы объектов": ("Типы объектов", ["Type", "Ext", "Desc"]),
    "Статусы проверки": ("Статусы", ["Status", "Desc"]),
    "Утилиты": ("Утилиты", ["Tool", "Desc"]),
    "VSS команды": ("VSS команды", ["Cmd", "Desc", "Example", "Params"]),
    "Ключевые файлы": ("Файлы", ["File", "Desc", "Location"]),
    "Термины": ("Термины и названия", ["Term", "Desc"]),
}
# md sections whose rows go to the merged "Команды" tab (Abbr/Desc/Detail)
COMMAND_SECTIONS = {
    "Сокращения для промптов",
    "Правила работы с todowrite",
    "Команды OpenCode (сервисы)",
    "Git команды",
}
# Labels from the todowrite instruction table that are NOT user-typed commands
NOT_COMMANDS = {
    "Как завершить",
    "Копирование",
    "Сохранение в файл",
    "Команда для модели",
}
COMMAND_COLS = ["Abbr", "Desc", "Detail"]

# Static project-scoped abbreviations: (abbr, desc, project)
STATIC_PROJECT_ROWS = [
    ("SYBASE-*", "Задача Sybase ASE (комплекты Git_/Test_/Ready_ в 1 Release)", "1 Release"),
    ("SUPRT-*", "Задача поддержки (комплекты Git_/Test_/Ready_ в 1 Release)", "1 Release"),
    ("BSI-*", "Задача BSI", "1 Release"),
    ("TASK-*", "Задача TaskPlan (план, бриф, трекер)", "Prod/tasks"),
    ("Test_<дата>", "Комплект готовых объектов текущего раунда", "задача"),
    ("Git_<дата>", "Исходные версии объектов для сравнения", "задача"),
    ("DIAG_<дата>", "Объекты для диагностики (временные маркеры)", "задача"),
    ("Dial_<дата>", "Пары старое/новое для сравнения", "задача"),
    ("Ready_<дата>", "Готовые объекты (только по команде после тестов)", "задача"),
    ("Read_<дата>", "Объекты к выводу в ПРОДАКШН", "задача"),
    ("Exe_<дата>", "Сборка golden.exe + pbd (команда СБОРКА)", "задача"),
    ("Describe/", "Описания изменений, markers.json, manifest.json", "задача"),
    ("NEXT / N4", "Линейка NEXT4 (N4.Rudiment, каталог Т_ПБ/Т_АСА)", "NEXT"),
    ("Katalog", "Сервис каталога объектов (descriptions-кэш)", "Prod"),
    ("MCPProxy", "Шлюз MCP (служба Windows, порт 8080)", "Prod"),
    ("ST2", "СТАНДАРТ2 GUI (МОРДА2)", "Prod"),
]
TASK_KEY_RE = re.compile(r"^(SYBASE|SUPRT|BSI|TASK|NEXT|ORCH|MOVE_ARCH|TASKPLAN)[-_A-Z0-9]+$", re.IGNORECASE)


def split_row(line):
    """Split a markdown table line on pipes, respecting `code` and \\|."""
    line = line.strip()
    if line.startswith("|"):
        line = line[1:]
    if line.endswith("|") and not line.endswith("\\|"):
        line = line[:-1]
    cells, cur, in_tick = [], [], False
    i = 0
    while i < len(line):
        ch = line[i]
        if ch == "`":
            in_tick = not in_tick
            cur.append(ch)
        elif ch == "\\" and i + 1 < len(line) and line[i + 1] == "|":
            cur.append("|")
            i += 1
        elif ch == "|" and not in_tick:
            cells.append("".join(cur))
            cur = []
        else:
            cur.append(ch)
        i += 1
    cells.append("".join(cur))
    return [c.strip() for c in cells]


def is_separator(cells):
    return bool(cells) and all(re.fullmatch(r":?-{2,}:?", c or "") for c in cells)


def clean_cell(s):
    s = (s or "").replace("**", "").replace("`", "")
    return " ".join(s.split())


def norm_key(s):
    return " ".join((s or "").upper().split())


def read_text(path):
    with open(path, encoding="utf-8-sig") as f:
        return f.read().splitlines()


def parse_md_sections(lines):
    """Return {section_title: [row_cells, ...]} for tables under ## headers."""
    sections, cur, in_table = {}, None, False
    for line in lines:
        s = line.strip()
        if s.startswith("## "):
            cur = s[3:].strip()
            sections[cur] = []
            in_table = False
        elif cur is not None and s.startswith("|"):
            cells = split_row(s)
            if is_separator(cells):
                in_table = True
                continue
            if not in_table and sections[cur]:
                pass  # header row already consumed below
            sections[cur].append(cells)
            in_table = True
        elif s:
            in_table = False
    # drop header row (first row of each table)
    for k in sections:
        if sections[k]:
            sections[k] = sections[k][1:]
    return {k: v for k, v in sections.items() if v}


def parse_agents_commands(lines):
    """Rows of the '| Команда | Действие |' table in AGENTS.md."""
    rows, active = [], False
    for line in lines:
        s = line.strip()
        if not active:
            if re.match(r"^\|\s*Команда\s*\|\s*Действие\s*\|", s):
                active = True
            continue
        if not s.startswith("|"):
            break
        cells = split_row(s)
        if is_separator(cells) or len(cells) < 2:
            continue
        tokens = re.findall(r"\*\*(.+?)\*\*", cells[0])
        if not tokens:
            continue
        abbr = " / ".join(t.strip() for t in tokens)
        rest = clean_cell(re.sub(r"\*\*(.+?)\*\*", "", cells[0]))
        desc = " ".join(cells[1].split())
        if rest:
            desc = (rest + " — " + desc).strip()
        rows.append((clean_cell(abbr), desc, "AGENTS.md"))
    return rows


def discover_task_keys():
    found = []
    for root, label in ((os.path.join(PROD, "tasks"), "Prod/tasks"), (RELEASE_ROOT, "1 Release")):
        if not os.path.isdir(root):
            continue
        try:
            names = os.listdir(root)
        except OSError:
            continue
        for n in sorted(names):
            if TASK_KEY_RE.match(n) and os.path.isdir(os.path.join(root, n)):
                found.append((n, "Папка задачи", label))
    return found[:80]


def build_tabs():
    md_sections = parse_md_sections(read_text(MD_PATH))
    agents_rows = []
    _seen_agents = set()
    _sources = []
    for _p in AGENTS_PATHS:
        if not os.path.exists(_p):
            continue
        _rows = parse_agents_commands(read_text(_p))
        _sources.append("%s=%d" % (os.path.basename(_p), len(_rows)))
        for _abbr, _desc, _detail in _rows:
            _k = norm_key(_abbr)
            if _k in _seen_agents:
                continue
            _seen_agents.add(_k)
            agents_rows.append((_abbr, _desc, _detail))
    tabs = []
    headers_md = {
        "Каталоги и наборы": ["Сокращение", "Полное имя / Путь", "Назначение"],
        "Серверы и базы данных": ["Имя", "Тип", "Назначение"],
        "Типы объектов": ["Тип", "Расширение", "Описание"],
        "Статусы проверки": ["Статус", "Значение"],
        "Утилиты": ["Утилита", "Назначение"],
        "VSS команды": ["Команда", "Назначение", "Пример", "Параметры"],
        "Ключевые файлы": ["Файл", "Назначение", "Расположение"],
        "Термины": ["Термин", "Описание"],
    }
    for section, (header, cols) in SECTION_TABS.items():
        data = []
        for cells in md_sections.get(section, []):
            row = {}
            for i, col in enumerate(cols):
                row[col] = clean_cell(cells[i]) if i < len(cells) else ""
            if any(row.values()):
                data.append(row)
        tabs.append({"Header": header, "Columns": cols,
                     "Headers": headers_md.get(section, cols), "Data": data})

    # merged Команды tab
    cmd_rows = []
    for section in md_sections:
        if section in COMMAND_SECTIONS:
            for cells in md_sections[section]:
                abbr = clean_cell(cells[0]) if len(cells) > 0 else ""
                desc = clean_cell(cells[1]) if len(cells) > 1 else ""
                detail = clean_cell(" ".join(cells[2:])) if len(cells) > 2 else ""
                if abbr:
                    if abbr in NOT_COMMANDS:
                        continue
                    cmd_rows.append([abbr, desc, detail])
    seen = {norm_key(r[0]) for r in cmd_rows}
    for abbr, desc, detail in agents_rows:
        key = norm_key(abbr)
        if key in seen:
            for r in cmd_rows:
                if norm_key(r[0]) == key and not r[2]:
                    r[2] = detail
            continue
        seen.add(key)
        cmd_rows.append([abbr, desc, detail])
    cmd_data = [{"Abbr": a, "Desc": d, "Detail": t} for a, d, t in cmd_rows]
    tabs.append({"Header": "Команды", "Columns": COMMAND_COLS,
                 "Headers": ["Сокращение", "Значение", "Подробнее"], "Data": cmd_data})

    # Проектные tab
    proj = [{"Abbr": a, "Desc": d, "Project": p} for a, d, p in STATIC_PROJECT_ROWS]
    have = {norm_key(a) for a, _, _ in STATIC_PROJECT_ROWS}
    for key, desc, label in discover_task_keys():
        if norm_key(key) not in have:
            have.add(norm_key(key))
            proj.append({"Abbr": key, "Desc": desc, "Project": label})
    tabs.append({"Header": "Проектные", "Columns": ["Abbr", "Desc", "Project"],
                 "Headers": ["Сокращение", "Значение", "Проект"], "Data": proj})
    return tabs


def main():
    dry = "--dry-run" in sys.argv
    old = json.load(open(JSON_PATH, encoding="utf-8"))
    old_cmd = {}
    for t in old:
        if t.get("Header") == "Команды":
            for r in t.get("Data", []):
                old_cmd[norm_key(r.get("Abbr", ""))] = r
    tabs = build_tabs()
    added, updated, preserved = [], [], 0
    for t in tabs:
        if t["Header"] == "Команды":
            for r in t["Data"]:
                key = norm_key(r["Abbr"])
                o = old_cmd.get(key)
                if o is None:
                    added.append(r["Abbr"])
                elif (o.get("Desc", "") != r["Desc"] or o.get("Detail", "") != r["Detail"]):
                    updated.append(r["Abbr"])
                else:
                    preserved += 1
            # keep legacy rows absent from sources (never delete user knowledge)
            have = {norm_key(r["Abbr"]) for r in t["Data"]}
            for key, o in old_cmd.items():
                if key not in have:
                    t["Data"].append(o)
                    preserved += 1
    if not dry:
        os.makedirs(BACKUP_DIR, exist_ok=True)
        ts = datetime.now().strftime("%Y%m%d_%H%M%S")
        shutil.copy2(JSON_PATH, os.path.join(BACKUP_DIR, "abbreviations_data_%s.json" % ts))
        text = json.dumps(tabs, ensure_ascii=False, indent=2).replace("\n", "\r\n")
        with open(JSON_PATH, "w", encoding="utf-8", newline="") as f:
            f.write(text)
    n_cmd = sum(len(t["Data"]) for t in tabs if t["Header"] == "Команды")
    n_proj = sum(len(t["Data"]) for t in tabs if t["Header"] == "Проектные")
    report = [
        "dry_run=%s" % dry,
        "tabs=%d commands=%d project=%d" % (len(tabs), n_cmd, n_proj),
        "added=%d updated=%d preserved=%d" % (len(added), len(updated), preserved),
        "ADDED: " + "; ".join(added),
        "UPDATED: " + "; ".join(updated),
    ]
    with open(REPORT_PATH, "w", encoding="utf-8") as f:
        f.write("\n".join(report) + "\n")
    print("OK dry_run=%s tabs=%d commands=%d project=%d added=%d updated=%d preserved=%d"
          % (dry, len(tabs), n_cmd, n_proj, len(added), len(updated), preserved))


if __name__ == "__main__":
    main()
