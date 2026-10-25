@echo off
rem GOVT-13 morda-standart1-migrate: Python-окно МОРДА1 (Prod-GUI_STANDART1.pyw) вместо Prod-GUI_STANDART1.ps1
rem Журнал: C:\AIS\AI\Prod\logs\do\МОРДА1 (через do_common).
set "PYW=C:\AIS\AI\Prod\scripts\ais_objects_mcp\.venv\Scripts\pythonw.exe"
if not exist "%PYW%" set "PYW=pythonw"
start "" "%PYW%" "%~dp0Prod-GUI_STANDART1.pyw" %*