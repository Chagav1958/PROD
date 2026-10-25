#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Prod-GUI.py — окно МОРДА (ПРОД-GUI), Python-перенос Prod-GUI.ps1.

Тонкая точка входа: вся логика в morda_common.py + morda_ops.py.
Запуск: pythonw C:\\AIS\\AI\\Prod\\bin\\Prod-GUI.pyw (или python ...\\Prod-GUI.py --help).
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import morda_common as mc


def main():
    return mc.run_app(
        do_name="МОРДА",
        title="ПРОД-GUI",
        version=mc.VERSION,
        description="Главное окно подготовки релизов AIS (ПРОД-GUI)")


if __name__ == "__main__":
    sys.exit(main())
