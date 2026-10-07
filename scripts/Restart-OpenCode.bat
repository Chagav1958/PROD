@echo off
setlocal
chcp 65001 >nul

REM ============================================================
REM  Restart OpenCode  (fix "black screen" / thrashing server)
REM  Kills hung OpenCode processes, clears GPU cache, restarts.
REM ============================================================

set "OPENCODE_EXE=C:\Users\vchaga\AppData\Local\Programs\@opencode-aidesktop\OpenCode.exe"
set "CACHE_DIR=C:\Users\vchaga\AppData\Roaming\ai.opencode.desktop"

echo === Restart OpenCode ===

echo [1/3] Killing OpenCode processes...
taskkill /F /IM OpenCode.exe >nul 2>&1
taskkill /F /IM opencode-cli.exe >nul 2>&1
timeout /t 2 /nobreak >nul

echo [2/3] Clearing GPU cache...
for %%D in (GPUCache GPUPersistentCache DawnGraphiteCache DawnWebGPUCache ShaderCache GrShaderCache) do (
    if exist "%CACHE_DIR%\%%D" (
        rmdir /S /Q "%CACHE_DIR%\%%D" >nul 2>&1
    )
)

echo [3/3] Starting OpenCode...
start "" "%OPENCODE_EXE%"

echo Done.
endlocal
