@echo off
chcp 1251 >nul
title Обслуживание БД OpenCode (бэкап + VACUUM)
setlocal
set "PY=C:\Program Files\Python312\python.exe"
set "SCRIPT=C:\AIS\AI\Prod\scripts\OpenCodeDbMaintenance.py"
set "EXE=%LOCALAPPDATA%\Programs\@opencode-aidesktop\OpenCode.exe"
echo ============================================================
echo   Обслуживание opencode.db (бэкап + integrity_check + VACUUM)
echo   Внимание: OpenCode будет закрыт и запущен заново.
echo ============================================================
echo.
taskkill /F /IM OpenCode.exe >nul 2>&1
taskkill /F /IM opencode-cli.exe >nul 2>&1
timeout /t 3 /nobreak >nul
"%PY%" "%SCRIPT%"
echo.
echo Готово. Запускаю OpenCode...
start "" "%EXE%"
pause
