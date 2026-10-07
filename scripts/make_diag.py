# -*- coding: utf-8 -*-
r"""make_diag — собрать DIAG_-комплект: изменённый объект + его исходный (orig).

Назначение: по правилу проекта в папке DIAG_ рядом с изменённым объектом ВСЕГДА
кладётся исходный объект (orig из Git_... или old) — для Merge-сравнения.

Использование:
    python make_diag.py --out <DIAG_папка> --new <папка_Test> --orig <папка_Git> \
        --file <относительный_путь> [--file ...]

Для каждого --file:
  new/<file>            -> out/<file>
  orig/<file>           -> out/<dir>/<name>_orig<ext>
Плюс создаётся ИНСТРУКЦИЯ.md.
"""
import os
import shutil
import sys

try:
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")
except Exception:
    pass


def opt(argv, name, default=None):
    return argv[argv.index(name) + 1] if name in argv else default


def opt_all(argv, name):
    out = []
    i = 0
    while i < len(argv):
        if argv[i] == name:
            out.append(argv[i + 1])
            i += 2
        else:
            i += 1
    return out


def main(argv):
    out = opt(argv, "--out")
    new = opt(argv, "--new")
    orig = opt(argv, "--orig")
    files = opt_all(argv, "--file")
    if not (out and new and orig and files):
        print(__doc__)
        return 2
    os.makedirs(out, exist_ok=True)
    made = []
    for rel in files:
        src_new = os.path.join(new, rel)
        src_orig = os.path.join(orig, rel)
        if not os.path.exists(src_new):
            print("НЕТ НОВОГО ФАЙЛА:", src_new)
            return 2
        if not os.path.exists(src_orig):
            print("НЕТ ИСХОДНОГО ФАЙЛА:", src_orig)
            return 2
        dst_new = os.path.join(out, rel)
        os.makedirs(os.path.dirname(dst_new), exist_ok=True)
        shutil.copy2(src_new, dst_new)
        d = os.path.dirname(rel)
        base, ext = os.path.splitext(os.path.basename(rel))
        dst_orig = os.path.join(out, d, base + "_orig" + ext)
        shutil.copy2(src_orig, dst_orig)
        made.append(rel)
        print("  NEW :", dst_new)
        print("  ORIG:", dst_orig)
    # инструкция
    instr = os.path.join(out, "ИНСТРУКЦИЯ.md")
    with open(instr, "w", encoding="utf-8", newline="\r\n") as f:
        f.write("# DIAG: сравнение изменённых объектов с исходными\n\n")
        f.write("Папка для Merge-сравнения: рядом с каждым изменённым объектом лежит его\n")
        f.write("исходная версия (`*_orig.*`).\n\n")
        f.write("## Пары для сравнения\n\n")
        f.write("| Изменённый (new) | Исходный (orig) |\n|---|---|\n")
        for rel in made:
            d = os.path.dirname(rel)
            base, ext = os.path.splitext(os.path.basename(rel))
            f.write("| `%s` | `%s` |\n" % (rel, os.path.join(d, base + "_orig" + ext)))
        f.write("\n## Как сравнивать\n\n")
        f.write("1. Открыть оба файла в редакторе диалогового сравнения (TortoiseMerge).\n")
        f.write("2. Оценить, что изменено относительно исходного объекта.\n")
        f.write("3. Проверить, что изменения соответствуют поставленной задаче и не вносят регресс.\n")
    print("ИНСТРУКЦИЯ:", instr)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
