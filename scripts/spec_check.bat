@echo off
REM spec_check.bat - run acceptance checks from an OpenSpec spec.md (SDD)
REM Portable launcher: Python is resolved relative to this file, no machine-specific paths.
REM Order: SPEC_CHECK_PYTHON env -> project .venv -> .venv one level up -> shared venv -> python/py in PATH.
chcp 65001 >nul
set "PYTHONIOENCODING=utf-8"
set "SDD_DIR=%~dp0"

if not "%SPEC_CHECK_PYTHON%"=="" goto run
if exist "%SDD_DIR%.venv\Scripts\python.exe" goto env_local
if exist "%SDD_DIR%..\.venv\Scripts\python.exe" goto env_root
if exist "%SDD_DIR%..\..\sybase-docs-mcp\venv\Scripts\python.exe" goto env_shared

where python.exe >nul 2>nul
if not errorlevel 1 goto sys_python
where py.exe >nul 2>nul
if not errorlevel 1 goto sys_py

echo [spec_check] Python not found: create a virtual environment in the project
echo             (scripts\.venv) or set SPEC_CHECK_PYTHON to the interpreter.
exit /b 2

:env_local
set "SPEC_CHECK_PYTHON=%SDD_DIR%.venv\Scripts\python.exe"
goto run
:env_root
set "SPEC_CHECK_PYTHON=%SDD_DIR%..\.venv\Scripts\python.exe"
goto run
:env_shared
set "SPEC_CHECK_PYTHON=%SDD_DIR%..\..\sybase-docs-mcp\venv\Scripts\python.exe"
goto run
:sys_python
set "SPEC_CHECK_PYTHON=python.exe"
goto run
:sys_py
set "SPEC_CHECK_PYTHON=py.exe -3"
goto run

:run
%SPEC_CHECK_PYTHON% "%SDD_DIR%spec_check.py" %*
exit /b %ERRORLEVEL%
