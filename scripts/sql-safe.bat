@echo off
rem sql-safe.bat - launcher for sqlsafe.py (safe SQL object handling, no corruption)
rem Encoding: ASCII only (compatible with Windows-1251). No -ExecutionPolicy Bypass.
chcp 1251 >nul
python "%~dp0sqlsafe.py" %*
