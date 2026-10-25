@echo off
rem AIS-Cleaner launcher (see spec AIS-CLEANUP-1)
chcp 65001 >nul
set "PYTHONIOENCODING=utf-8"
python "%~dp0cleaner.py" %*
exit /b %ERRORLEVEL%
