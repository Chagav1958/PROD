@echo off
rem test_gui_automation.bat Ч лаунчер дл€ test_gui_automation.py (cp1251)
rem ∆урналы: C:\AIS\AI\Prod\logs\do\test_gui_automation\
set "PYW=C:\AIS\AI\Prod\scripts\ais_objects_mcp\.venv\Scripts\pythonw.exe"
if not exist "%PYW%" set "PYW=pythonw"
start "" "%PYW%" "%~dp0test_gui_automation.py" %*