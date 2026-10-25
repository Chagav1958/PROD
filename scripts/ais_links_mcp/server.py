#!/usr/bin/env python3
"""
ais-links MCP server — связи объектов системы АИС из next4.db (AS-1892/NEXT4).

Источник: C:\\AIS\\AI\\Prod\\NEXT\\NEXT4\\data\\next4.db
  - AS_1892_DescribeAIS_Obj   — 10505 объектов (7877 SQL + 2628 PB)
  - AS_1892_DescribeAIS_Lnk   — 44010 связей, 16 типов (sql_used, pb_call, pb_inherit, ...)
  - AS_1892_DescribeAIS_ObjDescribe — 6757 описаний
  - AS_1892_DescribeAIS_DescSource  — 1392 источника описаний

Доступ:
  - Streamable HTTP: http://127.0.0.1:9000/mcp   (Cursor / Claude / ChatGPT / OpenCode)
  - stdio:           для mcp-proxy (OpenCode)

Запуск HTTP:  python http_server.py
"""
import os
import sqlite3
from pathlib import Path

from fastmcp import FastMCP

# Путь к next4.db. Ищем в нескольких типовых местах.
DB_PATH = os.environ.get(
    "NEXT4_DB",
    r"C:\AIS\AI\Prod\NEXT\NEXT4\data\next4.db",
)

# 16 типов связей (lnk_dep) и их человекочитаемые описания.
DEP_TYPES = {
    "sql_used":      "SQL использует таблицу",
    "sysdepends":    "системная зависимость Sybase (sysdepends)",
    "pb_call":       "PB вызывает функцию/окно",
    "pb_inherit":    "PB наследует (inherits from)",
    "sql_proc":      "SQL-процедура (CREATE PROCEDURE)",
    "pb_contains":   "PB содержит объект",
    "pb_dddw":       "PB DataWindow DropDown (DDDW)",
    "dyn_sql":       "динамический SQL",
    "pb_create":     "PB создаёт объект (CREATE)",
    "pb_sql":        "SQL внутри PB",
    "sql_trigger_on": "SQL-триггер на таблицу",
    "sql_has_trigger": "таблица имеет триггер",
    "fk_ref":        "foreign key (внешний ключ)",
    "data_sql":      "SQL по данным",
    "pb_menu":       "PB пункт меню",
    "sql_table_use": "SQL использует таблицу (уточнённый)",
}

mcp = FastMCP(
    "ais-links",
    instructions=(
        "Связи объектов системы АИС (PB/SQL) из next4.db. "
        "16 типов связей: sql_used, sysdepends, pb_call, pb_inherit, sql_proc, "
        "pb_contains, pb_dddw, dyn_sql, pb_create, pb_sql, sql_trigger_on, "
        "sql_has_trigger, fk_ref, data_sql, pb_menu, sql_table_use."
    ),
)


def _connect():
    """Открывает read-only соединение с next4.db."""
    if not os.path.exists(DB_PATH):
        raise FileNotFoundError(f"next4.db не найден: {DB_PATH}")
    conn = sqlite3.connect(f"file:{DB_PATH}?mode=ro", uri=True)
    conn.row_factory = sqlite3.Row
    return conn


def _link_row_to_dict(row):
    return {
        "from_obj": row["lnk_from_obj"],
        "from_kind": row["lnk_from_kind"],
        "to_obj": row["lnk_to_obj"],
        "to_kind": row["lnk_to_kind"],
        "dep": row["lnk_dep"],
        "dep_label": DEP_TYPES.get(row["lnk_dep"], row["lnk_dep"]),
        "context": row["lnk_ctx"],
        "location": row["lnk_loc"],
        "note": row["lnk_note"],
        "source": row["lnk_src"],
        "confidence": row["lnk_conf"],
    }


@mcp.tool()
def find_links(object_name: str, direction: str = "both", limit: int = 100) -> dict:
    """Возвращает связи объекта (исходящие и/или входящие) всех 16 типов.

    Args:
        object_name: имя объекта (PB или SQL, напр. 'w_sprw_all', 'usp_add_ais_basis_td').
        direction: 'out' (кого использует), 'in' (кто его использует), 'both' (по умолчанию).
        limit: максимум связей (по умолчанию 100).
    """
    conn = _connect()
    try:
        cond = []
        params = []
        if direction in ("out", "both"):
            cond.append("lnk_from_obj = ?")
            params.append(object_name)
        if direction in ("in", "both"):
            cond.append("lnk_to_obj = ?")
            params.append(object_name)
        if not cond:
            raise ValueError("direction должен быть 'out', 'in' или 'both'")

        where = " OR ".join(cond)
        rows = conn.execute(
            f"SELECT * FROM AS_1892_DescribeAIS_Lnk WHERE {where} "
            f"ORDER BY lnk_conf DESC, lnk_dep LIMIT ?",
            (*params, limit),
        ).fetchall()

        links = [_link_row_to_dict(r) for r in rows]
        return {
            "object": object_name,
            "direction": direction,
            "count": len(links),
            "links": links,
        }
    finally:
        conn.close()


@mcp.tool()
def get_object_info(object_name: str) -> dict:
    """Возвращает метаданные объекта: тип, библиотека, БД, описание, статус."""
    conn = _connect()
    try:
        row = conn.execute(
            "SELECT * FROM AS_1892_DescribeAIS_Obj WHERE obj_name = ? LIMIT 1",
            (object_name,),
        ).fetchone()
        if not row:
            return {"object": object_name, "found": False}

        # Описание объекта (если есть)
        desc_rows = conn.execute(
            "SELECT candidate, source_type, source_ref FROM AS_1892_DescribeAIS_ObjDescribe "
            "WHERE obj_name = ? ORDER BY chosen DESC, updated DESC LIMIT 3",
            (object_name,),
        ).fetchall()

        in_count = conn.execute(
            "SELECT COUNT(*) FROM AS_1892_DescribeAIS_Lnk WHERE lnk_to_obj = ?",
            (object_name,),
        ).fetchone()[0]
        out_count = conn.execute(
            "SELECT COUNT(*) FROM AS_1892_DescribeAIS_Lnk WHERE lnk_from_obj = ?",
            (object_name,),
        ).fetchone()[0]

        return {
            "object": object_name,
            "found": True,
            "kind": row["obj_kind"],
            "type": row["obj_type"],
            "lib": row["obj_lib"],
            "db": row["obj_db"],
            "status": row["obj_status"],
            "is_proxy": row["is_proxy"],
            "proxy_target": row["proxy_target"],
            "title": row["obj_title"],
            "descriptions": [dict(d) for d in desc_rows],
            "links_in": in_count,
            "links_out": out_count,
        }
    finally:
        conn.close()


@mcp.tool()
def links_stats() -> dict:
    """Статистика по типам связей и количеству объектов в next4.db."""
    conn = _connect()
    try:
        total_links = conn.execute(
            "SELECT COUNT(*) FROM AS_1892_DescribeAIS_Lnk"
        ).fetchone()[0]
        total_objs = conn.execute(
            "SELECT COUNT(*) FROM AS_1892_DescribeAIS_Obj"
        ).fetchone()[0]

        by_dep = conn.execute(
            "SELECT lnk_dep, COUNT(*) c FROM AS_1892_DescribeAIS_Lnk "
            "GROUP BY lnk_dep ORDER BY c DESC"
        ).fetchall()

        by_kind = conn.execute(
            "SELECT obj_kind, COUNT(*) c FROM AS_1892_DescribeAIS_Obj "
            "GROUP BY obj_kind ORDER BY c DESC"
        ).fetchall()

        return {
            "db": DB_PATH,
            "objects_total": total_objs,
            "links_total": total_links,
            "objects_by_kind": {r["obj_kind"]: r["c"] for r in by_kind},
            "links_by_type": {
                r["lnk_dep"]: {"count": r["c"], "label": DEP_TYPES.get(r["lnk_dep"], r["lnk_dep"])}
                for r in by_dep
            },
        }
    finally:
        conn.close()


@mcp.tool()
def search_objects(query: str, kind: str = "", limit: int = 20) -> dict:
    """Поиск объектов по подстроке имени (опционально фильтр по kind: PB/SQL).

    Args:
        query: подстрока имени объекта.
        kind: 'PB' или 'SQL' (пусто = все).
        limit: максимум результатов.
    """
    conn = _connect()
    try:
        sql = "SELECT obj_name, obj_kind, obj_type, obj_lib, obj_status FROM AS_1892_DescribeAIS_Obj WHERE obj_name LIKE ?"
        params = [f"%{query}%"]
        if kind:
            sql += " AND obj_kind = ?"
            params.append(kind)
        sql += " ORDER BY obj_name LIMIT ?"
        params.append(limit)
        rows = conn.execute(sql, params).fetchall()
        return {
            "query": query,
            "kind": kind,
            "count": len(rows),
            "results": [dict(r) for r in rows],
        }
    finally:
        conn.close()


@mcp.tool()
def get_neighbors(object_name: str, depth: int = 1, limit: int = 200) -> dict:
    """Возвращает соседей объекта (BFS по связям до заданной глубины).

    Args:
        object_name: стартовый объект.
        depth: глубина обхода (1 = прямые соседи, по умолчанию).
        limit: максимум узлов/связей.
    """
    conn = _connect()
    try:
        nodes = {object_name}
        edges = []
        frontier = {object_name}
        for _ in range(max(1, depth)):
            if not frontier:
                break
            placeholders = ",".join("?" * len(frontier))
            rows = conn.execute(
                f"SELECT * FROM AS_1892_DescribeAIS_Lnk WHERE lnk_from_obj IN ({placeholders}) "
                f"OR lnk_to_obj IN ({placeholders}) LIMIT ?",
                (*list(frontier), *list(frontier), limit),
            ).fetchall()
            next_frontier = set()
            for r in rows:
                f, t = r["lnk_from_obj"], r["lnk_to_obj"]
                if f in nodes or t in nodes:
                    edges.append(_link_row_to_dict(r))
                if f not in nodes:
                    nodes.add(f)
                    next_frontier.add(f)
                if t not in nodes:
                    nodes.add(t)
                    next_frontier.add(t)
            frontier = next_frontier
            if len(edges) >= limit:
                break

        return {
            "start": object_name,
            "depth": depth,
            "nodes": len(nodes),
            "edges": len(edges),
            "node_list": sorted(nodes),
            "links": edges[:limit],
        }
    finally:
        conn.close()


if __name__ == "__main__":
    # stdio-режим (для mcp-proxy / OpenCode через 8080)
    mcp.run(transport="stdio")
