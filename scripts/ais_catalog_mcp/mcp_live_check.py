# -*- coding: utf-8 -*-
"""Проверка ЖИВОГО MCP-сервера ais-catalog через настоящий JSON-RPC протокол (stdio).

Зачем: привязка инструментов сессии может устареть, а проверить нужно реальный код
работающего сервера. Скрипт поднимает СВОЙ экземпляр server.py, проходит initialize
и вызывает tools/call — это та же кодовая база, что работает в проде.
"""
import json
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
PY = os.path.join(HERE, ".venv", "Scripts", "python.exe")
SRV = os.path.join(HERE, "server.py")

QUERIES = [
    ("сканирования", "форма, которой нет в тексте — целевая дыра"),
    ("сканирование", "точная форма — не должна сломаться"),
    ("правила", "форма от «правило»"),
    ("каталог документации", "два слова (AND)"),
    ("сканирование OR команды", "сложный FTS-запрос — без изменений"),
]

proc = subprocess.Popen([PY, "-u", SRV], stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                        stderr=subprocess.PIPE, text=True, encoding="utf-8", bufsize=1)


def send(msg):
    proc.stdin.write(json.dumps(msg, ensure_ascii=False) + "\n")
    proc.stdin.flush()


def read_response(want_id, note=""):
    while True:
        line = proc.stdout.readline()
        if not line:
            raise RuntimeError("сервер закрыл stdout " + note)
        line = line.strip()
        if not line:
            continue
        data = json.loads(line)
        if data.get("id") == want_id:
            return data


try:
    send({"jsonrpc": "2.0", "id": 1, "method": "initialize",
          "params": {"protocolVersion": "2024-11-05", "capabilities": {},
                     "clientInfo": {"name": "live-check", "version": "1.0"}}})
    init = read_response(1, "(ожидается initialize)")
    print("Сервер инициализирован:",
          json.dumps(init.get("result", {}).get("serverInfo", {}), ensure_ascii=False))
    send({"jsonrpc": "2.0", "method": "notifications/initialized"})

    rid = 2
    for query, note in QUERIES:
        send({"jsonrpc": "2.0", "id": rid, "method": "tools/call",
              "params": {"name": "search_knowledge", "arguments": {"query": query, "limit": 5}}})
        resp = read_response(rid)
        rid += 1
        data = json.loads(resp["result"]["content"][0]["text"])
        print("-" * 70)
        print("запрос  :", query, "(%s)" % note)
        print("варианты:", data.get("variants"))
        print("найдено :", data["count"], "-> id", [r["id"] for r in data["results"]])
finally:
    try:
        proc.stdin.close()
    except Exception:
        pass
    proc.terminate()
    try:
        err = (proc.stderr.read() or "")[-400:]
    except Exception:
        err = ""
    if err.strip():
        print("STDERR сервера:", err)
