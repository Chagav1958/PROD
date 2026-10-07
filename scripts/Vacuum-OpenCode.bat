@echo off
setlocal
set LOG=C:\Users\vchaga\AppData\Local\Temp\opencode\vacuum_result.txt
set PY=C:\Program Files\Python312\python.exe
set VSCRIPT=C:\Users\vchaga\AppData\Local\Temp\opencode\db_vacuum.py
set OPENCODE_EXE=C:\Users\vchaga\AppData\Local\Programs\@opencode-aidesktop\OpenCode.exe

echo === vacuum start %date% %time% === > "%LOG%"

rem give the launcher time to return before killing processes
ping -n 5 127.0.0.1 >nul

taskkill /F /IM OpenCode.exe >> "%LOG%" 2>&1
taskkill /F /IM opencode-cli.exe >> "%LOG%" 2>&1
ping -n 4 127.0.0.1 >nul

echo --- vacuum --- >> "%LOG%"
"%PY%" "%VSCRIPT%" >> "%LOG%" 2>&1
echo vacuum exit=%errorlevel% >> "%LOG%"

start "" "%OPENCODE_EXE%"
echo === restarted %time% === >> "%LOG%"
endlocal
