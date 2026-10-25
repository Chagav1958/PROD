@echo off
rem GOVT-13: C# MORDA2 (СТАНДАРТ3) вместо Prod-GUI_STANDART2.ps1
rem Журнал: C:\AIS\AI\Prod\logs\do\МОРДА2\ (через do_common)
set "EXE=C:\AIS\AI\Prod\bin\MORDA2_CSharp\MORDA2.exe"
if not exist "%EXE%" (
    echo Не найден %EXE%
    pause
    exit /b 1
)
start "" "%EXE%" %*