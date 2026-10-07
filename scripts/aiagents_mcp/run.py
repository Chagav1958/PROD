# -*- coding: utf-8 -*-
"""Лаунчер aiagents-mcp: импортирует сервер и запускает stdio-транспорт."""
import os
import sys

HEREDOC = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HEREDOC)

from server import mcp

if __name__ == "__main__":
    mcp.run()
