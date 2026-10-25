#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Prod-GUI_STANDART1.py — тонкая точка входа МОРДА1 (STANDART1).

Перенос с Prod-GUI_STANDART1.ps1 на Python/tkinter через morda_common.
Заголовок окна: \"ПРОД-GUI STANDART1\".
Журнал: C:\\AIS\\AI\\Prod\\logs\\do\\МОРДА1 (через do_common).
Контракт СТАНДАРТ3: --version / --help / --selftest / --autotest / --json / --journal-dir / --quiet / --no-topmost.
"""

import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import morda_common as mc
import morda_ops


def main():
    return mc.run_app(
        do_name="МОРДА1",
        title="ПРОД-GUI STANDART1",
        version=mc.VERSION,
        description="Главное окно подготовки релизов AIS (ПРОД-GUI STANDART1)",
        operations=morda_ops.OPERATIONS,
    )


if __name__ == "__main__":
    sys.exit(main())