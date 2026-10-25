@echo off
rem capture_screenshots_auto.bat Ч лаунчер дл€ capture_screenshots_auto.py (cp1251)
rem ∆урналы: C:\AIS\AI\Prod\logs\do\capture_screenshots_auto\
set "PYW=C:\AIS\AI\Prod\scripts\ais_objects_mcp\.venv\Scripts\pythonw.exe"
if not exist "%PYW%" set "PYW=pythonw"
start "" "%PYW%" "%~dp0capture_screenshots_auto.py" %*