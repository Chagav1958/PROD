@echo off
REM json-guard.bat - launch JSON antivirus-protection service (json-guard.py)
chcp 65001 >nul
set "PYTHONIOENCODING=utf-8"
"C:\AIS\AI\sybase-docs-mcp\venv\Scripts\python.exe" "C:\AIS\AI\Prod\scripts\json-guard.py" %*
