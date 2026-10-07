@echo off
rem gen_pkg_dir.bat - launcher for gen_pkg_dir.py (single name generator for pkg folders)
rem Usage: gen_pkg_dir.bat <Prefix> | --list | --check <name>
python "%~dp0gen_pkg_dir.py" %*