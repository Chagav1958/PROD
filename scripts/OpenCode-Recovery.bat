@echo off
title OpenCode Recovery
echo ============================================================
echo  OpenCode RECOVERY - restore working config + restart GUI
echo ============================================================
echo.
"C:\AIS\AI\Prod\scripts\OpenCodeRecovery\bin\Release\net6.0\OpenCodeRecovery.exe" restore
if errorlevel 1 (
  echo.
  echo Recovery reported an error. See log:
  echo   C:\AIS\AI\Prod\scripts\OpenCodeRecovery\known-good\recovery.log
  pause
)
