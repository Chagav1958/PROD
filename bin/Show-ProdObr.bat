@echo off
rem ПРОДОБР — лаунчер ДО (GOVT-13 S11): Python-версия вместо .ps1
rem Кодировка ASCII, без -ExecutionPolicy Bypass (антивирус).
setlocal
set "PY=C:\AIS\AI\Prod\scripts\ais_objects_mcp\.venv\Scripts\python.exe"
if not exist "%PY%" set "PY=python"
start "" "%PY%" "%~dp0..\scripts\Show-ProdObr-GUI.py" %*
endlocal
