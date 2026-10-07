# -*- coding: utf-8 -*-
"""Прямой вызов MCP-инструментов через локальный прокси.

Зачем: привязка MCP-инструментов к сессии OpenCode происходит один раз при
создании сессии. Если в момент её создания MCP был недоступен (например,
сервис `opencode-cli.exe serve --service` не поднялся), инструменты не
появятся даже после перезагрузки ПК и перезапуска службы - понадобится новый
чат. Этот скрипт обращается к тем же серверам напрямую по HTTP и не зависит
от привязки.

Проверено 30.09.2026: знание сохранено через ais-catalog (id 215) при
отсутствии MCP-инструментов в сессии.

Использование:
    python mcp_direct_call.py list
    python mcp_direct_call.py tools ais-catalog
    python mcp_direct_call.py call ais-catalog search_knowledge '{"query":"MOVE_ARCH","limit":3}'
    python mcp_direct_call.py call ais-catalog save_knowledge @файл.txt '{"tags":"MOVE_ARCH"}'
    python mcp_direct_call.py health

Код возврата: 0 - успех, 1 - сервер недоступен или вернул ошибку.
"""
from __future__ import annotations

import io
import json
import os
import sys
import urllib.error
import urllib.request

BASE = os.environ.get("MCP_PROXY_URL", "http://127.0.0.1:8080/mcp").rstrip("/")

# Серверы, объявленные в %USERPROFILE%\.config\opencode\opencode.jsonc (mcp.*)
KNOWN_SERVERS = [
    "atlassian", "sybase-docs", "rules-mcp", "ais-objects", "ais-catalog",
    "opencode-mcp", "ai-agents", "ews", "konflikt",
]


def call(server: str, tool: str, args: dict | None = None, timeout: int = 120) -> dict:
    """Вызов tools/call. Возвращает распарсенный JSON-RPC ответ."""
    payload = {
        "jsonrpc": "2.0",
        "id": 1,
        "method": "tools/call",
        "params": {"name": tool, "arguments": args or {}},
    }
    req = urllib.request.Request(
        BASE + "/" + server,
        data=json.dumps(payload, ensure_ascii=False).encode("utf-8"),
        method="POST",
    )
    req.add_header("Content-Type", "application/json")
    req.add_header("Accept", "application/json, text/event-stream")
    with urllib.request.urlopen(req, timeout=timeout) as r:
        raw = r.read(8_000_000).decode("utf-8", "replace")
    return json.loads(_unwrap(raw))


def tools(server: str, timeout: int = 30) -> list:
    payload = {"jsonrpc": "2.0", "id": 1, "method": "tools/list"}
    req = urllib.request.Request(
        BASE + "/" + server,
        data=json.dumps(payload).encode("utf-8"),
        method="POST",
    )
    req.add_header("Content-Type", "application/json")
    req.add_header("Accept", "application/json, text/event-stream")
    with urllib.request.urlopen(req, timeout=timeout) as r:
        raw = r.read(4_000_000).decode("utf-8", "replace")
    return json.loads(_unwrap(raw)).get("result", {}).get("tools", [])


def _unwrap(raw: str) -> str:
    """streamable-HTTP может вернуть SSE-обёртку - достаём строку data:."""
    for line in raw.splitlines():
        if line.startswith("data: "):
            return line[6:]
    return raw


def text_of(obj: dict) -> str:
    """Текст из ответа MCP (content[].text), иначе - сам JSON."""
    res = obj.get("result", obj)
    if isinstance(res, dict) and isinstance(res.get("content"), list):
        return "\n".join(
            c.get("text", "") for c in res["content"] if c.get("type") == "text"
        )
    return json.dumps(res, ensure_ascii=False, indent=2)


def _load_args(arg: str | None) -> dict:
    """Аргументы: JSON-строка или @файл (для длинного текста знания)."""
    if not arg:
        return {}
    if arg.startswith("@"):
        path = arg[1:]
        body = io.open(path, encoding="utf-8-sig").read()
        return {"text": body}
    return json.loads(arg)


def main(argv: list[str]) -> int:
    if not argv:
        print(__doc__)
        return 0
    cmd = argv[0].lower()

    if cmd == "health":
        bad = 0
        for s in KNOWN_SERVERS:
            try:
                n = len(tools(s))
                print("  %-14s OK, инструментов: %d" % (s, n))
                if n == 0:
                    bad += 1
            except Exception as e:  # noqa: BLE001 - диагностика, причина важна
                print("  %-14s НЕДОСТУПЕН (%s)" % (s, e))
                bad += 1
        print("итого: %d серверов, проблемных: %d" % (len(KNOWN_SERVERS), bad))
        return 0

    if cmd == "tools" and len(argv) > 1:
        for t in tools(argv[1]):
            print("%-28s %s" % (t.get("name", "?"),
                                 (t.get("description", "") or "")[:90]))
        return 0

    if cmd == "list":
        for s in KNOWN_SERVERS:
            try:
                print("%-14s %d инструментов: %s"
                      % (s, len(tools(s)),
                         ", ".join(t.get("name", "?") for t in tools(s))))
            except Exception as e:  # noqa: BLE001
                print("%-14s НЕДОСТУПЕН (%s)" % (s, e))
        return 0

    if cmd == "call" and len(argv) > 2:
        args = _load_args(argv[3] if len(argv) > 3 else None)
        try:
            print(text_of(call(argv[1], argv[2], args)))
        except urllib.error.HTTPError as e:
            print("[ошибка] HTTP %s: %s" % (e.code, e.read(500).decode("utf-8", "replace")),
                  file=sys.stderr)
            return 1
        except Exception as e:  # noqa: BLE001
            print("[ошибка] %s: %s" % (type(e).__name__, e), file=sys.stderr)
            return 1
        return 0

    print(__doc__)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
