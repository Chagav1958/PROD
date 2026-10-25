@echo off
rem Show-GovtPult - GOVT control panel (STANDART3, C# WPF)
set "EXE=%~dp0..\scripts\Show-GovtPult-CS\bin\Release\net6.0-windows\Show-GovtPult.exe"
if not exist "%EXE%" goto nobuild
start "" "%EXE%" %*
exit /b 0
:nobuild
echo EXE not found: %EXE%
echo Build: dotnet build C:\AIS\AI\Prod\scripts\Show-GovtPult-CS -c Release
pause
exit /b 1
