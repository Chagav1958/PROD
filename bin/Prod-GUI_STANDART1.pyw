# -*- coding: utf-8 -*-
"""Prod-GUI_STANDART1.pyw — окно МОРДА1 (ПРОД-GUI STANDART1), запуск без консоли.

Точка входа для pythonw; логика окна — C:\\AIS\\AI\\Prod\\scripts\\Prod-GUI_STANDART1.py.
CLI: --version / --help / --selftest / --autotest <файл> / --json /
     --journal-dir <папка> / --quiet / --no-topmost.
"""
import importlib.util
import os
import sys

_SCRIPTS = r"C:\AIS\AI\Prod\scripts"
_ENTRY = os.path.join(_SCRIPTS, "Prod-GUI_STANDART1.py")

if __name__ == "__main__":
    sys.path.insert(0, _SCRIPTS)
    _spec = importlib.util.spec_from_file_location("morda_entry_morda1", _ENTRY)
    _mod = importlib.util.module_from_spec(_spec)
    _spec.loader.exec_module(_mod)
    sys.exit(_mod.main())