#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Prod-GUI_STANDART2.py — окно МОРДА2 (МОРДА — Подготовка релизов),
Python-перенос Prod-GUI_STANDART2.ps1.

Тонкая точка входа: вся логика в morda_common.py + morda_ops.py.
Запуск: pythonw C:\\AIS\\AI\\Prod\\bin\\Prod-GUI_STANDART2.pyw
(или python ...\\Prod-GUI_STANDART2.py --help).
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import morda_common as mc


def main():
    return mc.run_app(
        do_name="МОРДА2",
        title="МОРДА — Подготовка релизов",
        version=mc.VERSION,
        description="Окно подготовки релизов AIS (СТАНДАРТ2)")


if __name__ == "__main__":
    sys.exit(main())
