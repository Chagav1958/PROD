# -*- coding: utf-8 -*-
"""Ярлыки задачи: Docs / Specs / Bin (замечание GOVT id=14, 24.10.2026).

Для задачи/сервиса/проекта создаёт папку
  C:\\Users\\vchaga\\Desktop\\AI\\Tasks\\<Название>\\
с подпапками Docs / Specs / Bin и кладёт в нужную подпапку ярлык (.lnk)
на полный путь исходного файла (сам файл НЕ копируется).

Примеры:
  python make_shortcuts.py --task "Стандарты GOVT" --doc "C:\\AIS\\AI\\Service\\docs\\govt\\itog.md"
  python make_shortcuts.py --task "GOVT-14" --spec "C:\\...\\spec.md" --bin "C:\\...\\app.exe"

Коды возврата: 0 — успех, 1 — ошибка, 2 — неверные аргументы.
"""
import argparse
import os
import sys

sys.stdout.reconfigure(encoding="utf-8", errors="replace")

DEFAULT_TASKS_ROOT = r"C:\Users\vchaga\Desktop\AI\Tasks"
# Подпапка -> (человеческое имя, ключ аргумента)
KINDS = [
    ("Docs", "doc", "документация"),
    ("Specs", "spec", "планы работ и спеки"),
    ("Bin", "bin", "исполняемые файлы"),
]


def make_shortcut(lnk_path: str, target: str) -> None:
    """Создаёт ярлык lnk_path -> target через WScript.Shell (идемпотентно)."""
    import win32com.client  # pywin32; присутствует в системном Python

    shell = win32com.client.Dispatch("WScript.Shell")
    short = shell.CreateShortcut(lnk_path)
    short.TargetPath = target
    short.WorkingDirectory = os.path.dirname(target)
    short.Description = "Ярлык задачи (GOVT id=14): " + os.path.basename(target)
    short.Save()


def link_name(target: str) -> str:
    """Имя ярлыка: имя файла с расширением + .lnk (чтобы .md/.html/.pdf не сталкивались)."""
    return os.path.basename(target) + ".lnk"


def main() -> int:
    ap = argparse.ArgumentParser(
        description="Создать ярлыки Docs/Specs/Bin для задачи (GOVT id=14).")
    ap.add_argument("--task", required=True, help="Название задачи/сервиса/проекта (папка в Tasks).")
    ap.add_argument("--tasks-root", default=DEFAULT_TASKS_ROOT, help="Корень папок задач.")
    ap.add_argument("--doc", nargs="*", default=[], help="Файлы документации -> Docs.")
    ap.add_argument("--spec", nargs="*", default=[], help="Файлы планов/спек -> Specs.")
    ap.add_argument("--bin", nargs="*", default=[], help="Исполняемые файлы -> Bin.")
    ap.add_argument("--dry-run", action="store_true", help="Только показать, что будет сделано.")
    args = ap.parse_args()

    task = args.task.strip()
    if not task:
        print("ОШИБКА: пустое название задачи")
        return 2
    if any(ch in task for ch in '\\/:*?"<>|'):
        print("ОШИБКА: недопустимые символы в названии задачи: " + task)
        return 2

    task_dir = os.path.join(args.tasks_root, task)
    created = 0
    skipped = 0

    for sub, key, human in KINDS:
        files = getattr(args, key)
        if not files:
            continue
        dest_dir = os.path.join(task_dir, sub)
        if not args.dry_run:
            os.makedirs(dest_dir, exist_ok=True)
        for raw in files:
            target = os.path.abspath(raw)
            if not os.path.isfile(target):
                print("ПРОПУСК (нет файла): " + target)
                skipped += 1
                continue
            lnk = os.path.join(dest_dir, link_name(target))
            if args.dry_run:
                print(f"[dry-run] {sub}: {lnk}  ->  {target}")
                created += 1
                continue
            try:
                make_shortcut(lnk, target)
            except Exception as ex:
                print(f"ОШИБКА ярлыка {lnk}: {ex}")
                skipped += 1
                continue
            print(f"{sub} ({human}): {lnk}  ->  {target}")
            created += 1

    if created == 0 and skipped == 0:
        print("НЕЧЕГО ДЕЛАТЬ: не переданы файлы (--doc/--spec/--bin).")
        return 2

    print(f"ИТОГ: создано ярлыков {created}, пропущено {skipped}; папка задачи: {task_dir}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
