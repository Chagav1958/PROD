# -*- coding: utf-8 -*-
"""
restore.py - автономный восстановитель файлов AIS-Cleaner.

Спека: C:\\AIS\\AI\\Prod\\openspec\\changes\\AIS-CLEANUP-1\\spec.md, приложение Г.5.
Требование R9: НЕ импортирует cleaner.py, НЕ читает index.db и rules.json.

Читает опись прогона (items.jsonl) из C:\\AIS\\AI\\Delete\\_manifest\\<прогон>\\
и возвращает файлы на исходные пути.

Логика на каждый файл (п. Г.5):
  1) dst отсутствует           -> missing++ (файл уже восстановили вручную)
  2) src отсутствует           -> os.replace(dst, src), restored++
  3) src существует            -> os.replace(dst, Delete\\_restored\\<ts>\\<relpath>),
                                  conflict++ (исходный файл НИКОГДА не перезаписывается)

Коды возврата: 0 - успех, 2 - ошибка аргументов, 3 - прогон/манифест не найден.
"""
import argparse
import datetime as dt
import fnmatch
import json
import os
import sys

# Жёстко зашитые значения (R9: rules.json не читаем). Переопределяются --root/--delete.
ROOT = r"C:\AIS\AI"
DEL = r"C:\AIS\AI\Delete"
ACTOR = "ais-cleaner-restore/1.0"

LOG_DIR = os.path.join(DEL, "_restored")
RUNS_DIR = os.path.join(DEL, "_manifest")

_log_path = None
_log_fh = None


def die(msg, code=2):
    print("ОШИБКА: %s" % msg)
    if _log_fh:
        _log_fh.write("ОШИБКА: %s\n" % msg)
        _log_fh.flush()
    sys.exit(code)


def log(msg):
    print(msg)
    if _log_fh:
        _log_fh.write(msg + "\n")
        _log_fh.flush()


def open_log():
    global _log_path, _log_fh
    os.makedirs(LOG_DIR, exist_ok=True)
    stamp = dt.datetime.now().strftime("%Y%m%dT%H%M%S")
    _log_path = os.path.join(LOG_DIR, "restore-%s.log" % stamp)
    _log_fh = open(_log_path, "a", encoding="utf-8")
    _log_fh.write("=== restore %s (%s) ===\n"
                  % (dt.datetime.now().isoformat(timespec="seconds"), ACTOR))
    return stamp


def find_run(arg):
    """'last' -> самый свежий прогон; иначе id каталога или путь."""
    if not os.path.isdir(RUNS_DIR):
        die("Нет каталога манифестов: %s" % RUNS_DIR, 3)
    if not arg or arg in ("last", ""):
        cands = sorted(d for d in os.listdir(RUNS_DIR)
                       if d.startswith("run-") and os.path.isdir(os.path.join(RUNS_DIR, d)))
        if not cands:
            die("Прогонов в %s нет" % RUNS_DIR, 3)
        return os.path.join(RUNS_DIR, cands[-1])
    if os.path.isdir(arg):
        return arg
    p = os.path.join(RUNS_DIR, arg)
    if os.path.isdir(p):
        return p
    die("Прогон не найден: %s" % arg, 3)
    return None


def load_items(path):
    """Чтение items.jsonl; невалидные строки пропускаются с предупреждением (Г.4)."""
    if not os.path.isfile(path):
        die("Манифест не найден: %s" % path, 3)
    items = []
    bad = 0
    with open(path, encoding="utf-8") as f:
        for no, line in enumerate(f, 1):
            line = line.strip()
            if not line:
                continue
            try:
                rec = json.loads(line)
            except ValueError:
                bad += 1
                continue
            if not isinstance(rec, dict) or "src" not in rec or "dst" not in rec:
                bad += 1
                continue
            items.append(rec)
    if bad:
        log("ПРЕДУПРЕЖДЕНИЕ: пропущено битых строк манифеста: %d" % bad)
    return items


def select(items, args):
    """Все фильтры комбинируются по И (AND)."""
    out = items
    if args.rule:
        ids = [x.strip().upper() for x in args.rule.split(",") if x.strip()]
        out = [r for r in out if r.get("rule") in ids]
    if args.id:
        out = [r for r in out if r.get("id") == args.id]
    if args.path_mask:
        m = args.path_mask.lower()
        out = [r for r in out
               if fnmatch.fnmatch(str(r.get("src", "")).lower(), m)
               or fnmatch.fnmatch(str(r.get("dst", "")).lower(), m)]
    return out


def rel_of(path):
    """Относительный путь от ROOT; для путей вне ROOT - безопасное имя."""
    p = os.path.abspath(path)
    r = os.path.abspath(ROOT)
    try:
        rel = os.path.relpath(p, r)
    except ValueError:
        rel = None
    if not rel or rel.startswith("..") or os.path.isabs(rel):
        safe = p.replace(":", "").replace("\\", "_").replace("/", "_").lstrip("_")
        return os.path.join("_outside", safe)
    return rel


def main(argv=None):
    global ROOT, DEL, LOG_DIR, RUNS_DIR
    ap = argparse.ArgumentParser(
        prog="restore.py",
        description="Восстановление файлов из карантина AIS-Cleaner (автономно от cleaner.py)")
    ap.add_argument("--run", default="", help="имя прогона (run-...) или 'last'")
    ap.add_argument("--manifest", default="", help="прямой путь к items.jsonl")
    ap.add_argument("--rule", default="", help="только эти правила, через запятую (R01,R02)")
    ap.add_argument("--id", default="", help="только один item-id")
    ap.add_argument("--path-mask", default="", help="маска пути (fnmatch, напр. *pycache*)")
    ap.add_argument("--dry-run", action="store_true", help="только показать, ничего не двигать")
    ap.add_argument("--yes", action="store_true", help="подтвердить восстановление")
    ap.add_argument("--root", default=ROOT, help="корень проекта (для относительных путей)")
    ap.add_argument("--delete", default=DEL, help="каталог карантина")
    a = ap.parse_args(argv)

    ROOT = os.path.abspath(a.root)
    DEL = os.path.abspath(a.delete)
    LOG_DIR = os.path.join(DEL, "_restored")
    RUNS_DIR = os.path.join(DEL, "_manifest")

    sources = []  # [(run_dir, items_path)]
    if a.manifest:
        mp = os.path.abspath(a.manifest)
        sources = [(os.path.dirname(mp), mp)]
    elif a.run:
        rd = find_run(a.run)
        sources = [(rd, os.path.join(rd, "items.jsonl"))]
    elif a.rule or a.id or a.path_mask:
        # Фильтр без указания прогона: ищем по ВСЕМ прогонам, иначе
        # `--rule R02` без --run молча смотрел бы только в последний прогон
        # (в нём лежат файлы другого правила) и находил 0 записей.
        cands = sorted(d for d in os.listdir(RUNS_DIR)
                       if d.startswith("run-") and os.path.isdir(os.path.join(RUNS_DIR, d)))
        if not cands:
            die("Прогонов в %s нет" % RUNS_DIR, 3)
        sources = [(os.path.join(RUNS_DIR, d), os.path.join(RUNS_DIR, d, "items.jsonl"))
                   for d in cands]
    else:
        rd = find_run("")
        sources = [(rd, os.path.join(rd, "items.jsonl"))]

    items = []
    for rd, ip in sources:
        for rec in load_items(ip):
            rec["_run"] = os.path.basename(rd)
            items.append(rec)
    items = select(items, a)

    runs_label = ", ".join(sorted(set(r["_run"] for r in items))) or "(пусто)"
    if not items:
        print("Нет файлов по заданным условиям (прогоны: %s)." % runs_label)
        return 0

    # Считаем, что будет сделано (список к действию)
    plan = []
    for it in items:
        src, dst = it.get("src"), it.get("dst")
        if not os.path.exists(dst):
            plan.append((it, "missing"))
        elif not os.path.exists(src):
            plan.append((it, "restore"))
        else:
            plan.append((it, "conflict"))

    n_missing = sum(1 for _, k in plan if k == "missing")
    n_restore = sum(1 for _, k in plan if k == "restore")
    n_conflict = sum(1 for _, k in plan if k == "conflict")
    bytes_restore = sum(int(it.get("size") or 0) for it, k in plan if k == "restore")

    print("")
    print("ПРОГОН(Ы): %s" % runs_label)
    print("МАНИФЕСТ(Ы): %s" % "; ".join(ip for _, ip in sources))
    print("  к восстановлению : %6d файлов (%.1f МБ)" % (n_restore, bytes_restore / 1048576.0))
    print("  конфликт (src есть): %5d -> уйдут в %s" % (n_conflict, os.path.join(DEL, "_restored")))
    print("  уже восстановлено : %6d" % n_missing)
    print("")

    if a.dry_run:
        for it, k in plan:
            if k == "restore":
                print("  RESTORE  %s" % it["src"])
            elif k == "conflict":
                print("  CONFLICT %s" % it["src"])
        print("\nDRY-RUN: ничего не перемещено.")
        return 0

    if not a.yes:
        print("Нет --yes: ничего не выполнено. Повторите с --yes (или --dry-run).")
        return 2

    open_log()
    log("Прогон(ы) %s, условий: rule=%r id=%r mask=%r"
        % (runs_label, a.rule, a.id, a.path_mask))

    stamp = dt.datetime.now().strftime("%Y%m%dT%H%M%S")
    restored = conflict = missing = errors = 0

    for it, kind in plan:
        src, dst = it.get("src"), it.get("dst")
        if kind == "missing":
            missing += 1
            continue
        try:
            if kind == "restore":
                os.makedirs(os.path.dirname(src), exist_ok=True)
                os.replace(dst, src)
                restored += 1
            else:
                target = os.path.join(DEL, "_restored", stamp, rel_of(src))
                if os.path.exists(target):
                    base, ext = os.path.splitext(target)
                    i = 1
                    while os.path.exists("%s.dup%d%s" % (base, i, ext)):
                        i += 1
                    target = "%s.dup%d%s" % (base, i, ext)
                os.makedirs(os.path.dirname(target), exist_ok=True)
                os.replace(dst, target)
                conflict += 1
                log("КОНФЛИКТ: %s -> %s (исходный не тронут)" % (src, target))
        except OSError as e:
            errors += 1
            log("ОШИБКА %s: %s" % (src, e))

    log("")
    log("ИТОГ: восстановлено %d, в _restored %d, уже на месте %d, ошибок %d"
        % (restored, conflict, missing, errors))
    log("Лог: %s" % _log_path)
    if _log_fh:
        _log_fh.close()
    return 0 if errors == 0 else 3


if __name__ == "__main__":
    sys.exit(main())
