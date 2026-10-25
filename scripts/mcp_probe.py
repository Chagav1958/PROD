# -*- coding: utf-8 -*-
r"""mcp_probe.py — проверка живости MCP-серверов через локальный шлюз.

Зачем: при сбое (сервер не отвечает, 503, служба шлюза упала) обычный вызов
инструмента в сессии даёт «Unknown tool» и не объясняет причину. Этот скрипт
проверяет серверы напрямую по протоколу MCP через шлюз
http://127.0.0.1:8080/mcp/<имя> и печатает: отвечает ли сервер, сколько у него
инструментов, а для ais-catalog — ещё и живую проверку морфологии FTS5.

Запуск:
    python C:\AIS\AI\Prod\scripts\mcp_probe.py
    (или лаунчер C:\AIS\AI\Prod\scripts\mcp_probe.bat)

Код возврата: 0 — все серверы отвечают, 1 — есть недоступные.
Ничего не изменяет: только чтение (initialize, tools/list, один search_knowledge).
"""
import json
import sys
import urllib.error
import urllib.request

BASE = "http://127.0.0.1:8080/mcp"
SERVERS = ["ais-catalog", "ais-objects", "opencode-mcp", "rules-mcp",
           "sybase-docs", "ai-agents", "ews", "atlassian", "konflikt",
           "ais-links", "katalog-mcp"]

_n = [0]


def rpc(server, method, params=None, sid=None, notify=False):
    _n[0] += 1
    body = {"jsonrpc": "2.0", "method": method}
    if not notify:
        body["id"] = _n[0]
    if params is not None:
        body["params"] = params
    req = urllib.request.Request("%s/%s" % (BASE, server),
                                 data=json.dumps(body).encode("utf-8"), method="POST")
    req.add_header("Content-Type", "application/json")
    req.add_header("Accept", "application/json, text/event-stream")
    if sid:
        req.add_header("Mcp-Session-Id", sid)
    with urllib.request.urlopen(req, timeout=120) as r:
        raw = r.read().decode("utf-8", "replace")
        sid2 = r.headers.get("Mcp-Session-Id") or sid
        ctype = r.headers.get("Content-Type", "")
    if not raw.strip():
        return None, sid2
    obj = None
    if "text/event-stream" in ctype or raw.lstrip().startswith(("event:", "data:")):
        for line in raw.splitlines():
            if line.startswith("data:"):
                try:
                    obj = json.loads(line[5:].strip())
                except ValueError:
                    pass
    else:
        obj = json.loads(raw)
    return obj, sid2


def probe(server):
    try:
        init, sid = rpc(server, "initialize", {
            "protocolVersion": "2024-11-05", "capabilities": {},
            "clientInfo": {"name": "mcp-probe", "version": "1.0"}})
        info = (init or {}).get("result", {}).get("serverInfo", {})
        rpc(server, "notifications/initialized", {}, sid=sid, notify=True)
        tools, sid = rpc(server, "tools/list", {}, sid=sid)
        names = [t["name"] for t in (tools or {}).get("result", {}).get("tools", [])]
        return {"server": server, "ok": True, "name": info.get("name"),
                "version": info.get("version"), "tools": len(names), "sample": names[:3],
                "sid": sid}
    except urllib.error.HTTPError as e:
        detail = ""
        try:
            detail = json.loads(e.read().decode("utf-8", "replace"))["error"]["message"]
        except Exception:
            pass
        return {"server": server, "ok": False,
                "error": "HTTP %s %s%s" % (e.code, e.reason, (" — " + detail) if detail else "")}
    except Exception as e:
        return {"server": server, "ok": False, "error": "%s: %s" % (type(e).__name__, e)}


def main():
    print("ПРОВЕРКА MCP-СЕРВЕРОВ через шлюз %s" % BASE)
    print("=" * 78)
    results = [probe(s) for s in SERVERS]
    for r in results:
        if r["ok"]:
            print("OK     %-14s %-26s v%-8s инструментов: %-3d %s"
                  % (r["server"], r["name"] or "?", r["version"] or "?", r["tools"],
                     ", ".join(r["sample"])))
        else:
            print("ОШИБКА %-14s %s" % (r["server"], r["error"]))
    bad = [r["server"] for r in results if not r["ok"]]
    print("=" * 78)
    print("итого: успешно %d из %d%s"
          % (len(results) - len(bad), len(results),
             ("" if not bad else "; недоступны: " + ", ".join(bad))))
    if not bad:
        print()
        print("Живая проверка search_knowledge (морфология FTS5):")
        try:
            init, sid = rpc("ais-catalog", "initialize", {
                "protocolVersion": "2024-11-05", "capabilities": {},
                "clientInfo": {"name": "mcp-probe", "version": "1.0"}})
            rpc("ais-catalog", "notifications/initialized", {}, sid=sid, notify=True)
            for q in ("сканирования", "сканирование", "правила"):
                res, sid = rpc("ais-catalog", "tools/call",
                               {"name": "search_knowledge",
                                "arguments": {"query": q, "limit": 5}}, sid=sid)
                payload = json.loads(res["result"]["content"][0]["text"])
                print("  %-14s варианты=%s найдено=%d id=%s"
                      % (q, payload.get("variants"), payload["count"],
                         [r["id"] for r in payload["results"]]))
        except Exception as e:
            print("  не удалось: %s: %s" % (type(e).__name__, e))
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
