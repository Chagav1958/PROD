@echo off
REM mcp_process_gc.bat - diagnostics (default) or cleanup (--cleanup --yes) of stale MCP process generations
REM Portable launcher: Python is resolved relative to this file, no machine-specific paths.
chcp 65001 >nul
set "PYTHONIOENCODING=utf-8"
set "SDD_DIR=%~dp0"

if not "%SPEC_CHECK_PYTHON%"=="" goto run
if exist "%SDD_DIR%.venv\Scripts\python.exe" goto env_local
if exist "%SDD_DIR%..\.venv\Scripts\python.exe" goto env_root

where python.exe >nul 2>nul
if not errorlevel 1 goto sys_python
where py.exe >nul 2>nul
if not errorlevel 1 goto sys_py

echo [mcp_process_gc] Python not found: create a virtual environment in the project
echo                   or set SPEC_CHECK_PYTHON to the interpreter.
exit /b 2

:env_local
set "SPEC_CHECK_PYTHON=%SDD_DIR%.venv\Scripts\python.exe"
goto run
:env_root
set "SPEC_CHECK_PYTHON=%SDD_DIR%..\.venv\Scripts\python.exe"
goto run
:sys_python
set "SPEC_CHECK_PYTHON=python.exe"
goto run
:sys_py
set "SPEC_CHECK_PYTHON=py.exe -3"
goto run

:run
%SPEC_CHECK_PYTHON% "%SDD_DIR%mcp_process_gc.py" %*
exit /b %ERRORLEVEL%
