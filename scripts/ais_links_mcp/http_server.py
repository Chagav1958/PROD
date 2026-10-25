#!/usr/bin/env python3
"""
HTTP-сервер ais-links — Streamable HTTP transport (универсальный доступ).

Endpoint: http://127.0.0.1:9000/mcp

Совместим с:
  - OpenCode:  http://127.0.0.1:9000/mcp
  - Cursor:    http://127.0.0.1:9000/mcp
  - Claude:    http://127.0.0.1:9000/mcp
  - ChatGPT:   http://127.0.0.1:9000/mcp

Запуск: python http_server.py
"""
import sys
import os

# Подключаем server.py из этой же папки
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from server import mcp  # noqa: E402


if __name__ == "__main__":
    host = os.environ.get("AIS_LINKS_HOST", "127.0.0.1")
    port = int(os.environ.get("AIS_LINKS_PORT", "9000"))
    print(f"[ais-links] Streamable HTTP MCP: http://{host}:{port}/mcp")
    mcp.run(transport="streamable-http", host=host, port=port)
