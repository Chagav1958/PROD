@echo off
rem create_screenshots.bat Ч лаунчер дл€ create_screenshots.py (cp1251)
rem ∆урналы: C:\AIS\AI\Prod\logs\do\create_screenshots\
set "PYW=C:\AIS\AI\Prod\scripts\ais_objects_mcp\.venv\Scripts\pythonw.exe"
if not exist "%PYW%" set "PYW=pythonw"
start "" "%PYW%" "%~dp0create_screenshots.py" %*