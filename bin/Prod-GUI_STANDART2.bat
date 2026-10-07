@echo off
start "" powershell -NoLogo -ExecutionPolicy RemoteSigned -File "%~dp0Prod-GUI_STANDART2.ps1" %*
