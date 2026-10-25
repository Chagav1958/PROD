@echo off
rem Лаунчер ais-links MCP (Streamable HTTP) — универсальный доступ для
rem OpenCode / Cursor / Claude / ChatGPT на http://127.0.0.1:9000/mcp
rem Использует существующий venv atlassian-mcp (fastmcp 3.4.7).
setlocal
set PY=C:\AIS\AI\atlassian-mcp\.venv\Scripts\python.exe
if not exist "%PY%" (
  echo [ais-links] ERROR: %PY% not found
  echo Установите fastmcp: pip install fastmcp
  exit /b 1
)
"%PY%" "%~dp0http_server.py"
endlocal
