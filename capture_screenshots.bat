@echo off
rem capture_screenshots.bat Ч лаунчер дл€ capture_screenshots.py (cp1251)
rem ∆урналы: C:\AIS\AI\Prod\logs\do\capture_screenshots\
set "PYW=C:\AIS\AI\Prod\scripts\ais_objects_mcp\.venv\Scripts\pythonw.exe"
if not exist "%PYW%" set "PYW=pythonw"
start "" "%PYW%" "%~dp0capture_screenshots.py" %*