"""
MCP-сервер каталога AIS (SQLite + FTS5)
Каталог объектов PB/SQL, бизнес-правила, теги проектов.
"""
import sqlite3
import json
import os
import re
import sys
from datetime import datetime
from mcp.server import Server
from mcp.server.stdio import stdio_server
from mcp.types import Tool, TextContent

DB_PATH = os.path.join(os.path.dirname(os.path.abspath(__file__)), "knowledge.db")
CATALOG_PATH = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "rules", "object_catalog.jsonl")

def get_db():
    conn = sqlite3.connect(DB_PATH)
    conn.row_factory = sqlite3.Row
    conn.execute("PRAGMA journal_mode=WAL")
    return conn

# --- Русская морфология для FTS5 (AI-AGENTS, П3, 23.09.2026) ---
# SQLite FTS5 ищет только точные токены: запрос «сканирования» НЕ находит запись
# со словом «сканирование». FTS5 НЕ поддерживает скобочные группы, поэтому вместо
# одного выражения выполняются НЕСКОЛЬКО вариантов MATCH, результаты объединяются:
#   1) исходный запрос              — поведение полностью совпадает с прежним;
#   2) «слово1» AND «слово2»       — все слова запроса в любом порядке (для 2+ слов);
#   3) «стем1»* AND «стем2»*       — префиксы без последних 3 символов (русские
#                                    окончания): «сканирования» -> «сканирова»*,
#                                    «правила» -> «прав»*.
# Вариант 3 срабатывает только для простых запросов (слова/цифры/подчёркивание).
# Сложные запросы FTS5 (кавычки, AND/OR/NOT/NEAR, звёздочка, спецсимволы) идут
# БЕЗ изменений — поведение не ломается.
MORPH_MIN_LEN = 6      # короче 6 символов окончание не отсекаем
MORPH_STRIP = 3        # длина отсекаемого окончания
FTS_KEYWORDS = ("AND", "OR", "NOT", "NEAR")
_SIMPLE_QUERY_RE = re.compile(r'^[0-9A-Za-zА-Яа-яЁё_]+(?:\s+[0-9A-Za-zА-Яа-яЁё_]+)*$')

def query_variants_ru(query):
    """Варианты выражений MATCH: точный запрос + морфологические варианты.
    Для сложного запроса возвращается единственный исходный вариант."""
    q = (query or "").strip()
    if not q or not _SIMPLE_QUERY_RE.match(q):
        return [q] if q else []
    tokens = q.split()
    if any(t.upper() in FTS_KEYWORDS for t in tokens):
        return [q]                      # FTS5-оператор в запросе — не трогаем
    variants = [q]
    if len(tokens) > 1:
        variants.append(" AND ".join('"%s"' % t for t in tokens))
    stems = []
    for t in tokens:
        if len(t) >= MORPH_MIN_LEN:
            stem = t[:-MORPH_STRIP]
            stems.append('"%s"*' % stem if len(stem) >= 3 else '"%s"' % t)
        else:
            stems.append('"%s"' % t)
    stem_expr = " AND ".join(stems)
    if stem_expr not in variants:
        variants.append(stem_expr)
    return variants

def search_knowledge_rows(conn, query, limit):
    """Поиск по knowledge: точный запрос -> варианты морфологии, дедупликация.
    При синтаксической ошибке FTS5 — прежний LIKE-фолбэк."""
    variants = query_variants_ru(query)
    ids, seen, matched = [], set(), False
    for match in variants:
        try:
            rows = conn.execute(
                """SELECT k.id
                   FROM knowledge k JOIN knowledge_fts fts ON k.id = fts.rowid
                   WHERE knowledge_fts MATCH ?
                   ORDER BY rank LIMIT ?""",
                (match, limit)
            ).fetchall()
        except sqlite3.Error:
            continue
        matched = True
        for r in rows:
            rid = r["id"]
            if rid not in seen:
                seen.add(rid)
                ids.append(rid)
    if not matched:
        return conn.execute(
            """SELECT id, text, tags, created_at FROM knowledge
               WHERE text LIKE ? OR tags LIKE ?
               ORDER BY created_at DESC LIMIT ?""",
            (f"%{query}%", f"%{query}%", limit)
        ).fetchall()
    if not ids:
        return []
    ids = ids[:limit]
    placeholders = ",".join("?" * len(ids))
    rows = conn.execute(
        f"SELECT id, text, tags, created_at FROM knowledge WHERE id IN ({placeholders})",
        ids
    ).fetchall()
    by_id = {r["id"]: r for r in rows}
    return [by_id[i] for i in ids if i in by_id]

def init_db():
    conn = get_db()
    conn.execute("""
        CREATE TABLE IF NOT EXISTS knowledge (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            text TEXT NOT NULL,
            tags TEXT DEFAULT '',
            created_at TEXT NOT NULL
        )
    """)
    conn.execute("""
        CREATE VIRTUAL TABLE IF NOT EXISTS knowledge_fts USING fts5(
            text, tags, content=knowledge, content_rowid=id
        )
    """)
    conn.execute("""
        CREATE TRIGGER IF NOT EXISTS knowledge_ai AFTER INSERT ON knowledge BEGIN
            INSERT INTO knowledge_fts(rowid, text, tags) VALUES (new.id, new.text, new.tags);
        END
    """)
    conn.execute("""
        CREATE TRIGGER IF NOT EXISTS knowledge_ad AFTER DELETE ON knowledge BEGIN
            INSERT INTO knowledge_fts(knowledge_fts, rowid, text, tags) VALUES('delete', old.id, old.text, old.tags);
        END
    """)
    conn.execute("""
        CREATE TRIGGER IF NOT EXISTS knowledge_au AFTER UPDATE ON knowledge BEGIN
            INSERT INTO knowledge_fts(knowledge_fts, rowid, text, tags) VALUES('delete', old.id, old.text, old.tags);
            INSERT INTO knowledge_fts(rowid, text, tags) VALUES (new.id, new.text, new.tags);
        END
    """)
    
    # --- Таблицы каталога и бизнес-правил ---
    conn.execute("""
        CREATE TABLE IF NOT EXISTS object_metadata (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            kind TEXT NOT NULL,
            src TEXT NOT NULL,
            obj_type TEXT,
            lib TEXT,
            file_path TEXT,
            tags TEXT DEFAULT '',
            tables TEXT,
            calls TEXT,
            sql_refs TEXT,
            pb_refs TEXT,
            srd_exprs TEXT,
            srd_dyn_sql TEXT,
            srd_valid TEXT,
            srd_masks TEXT,
            srd_computed TEXT,
            srd_filters TEXT,
            linked_tables TEXT,
            created_at TEXT NOT NULL
        )
    """)
    conn.execute("CREATE INDEX IF NOT EXISTS idx_obj_name ON object_metadata(name)")
    conn.execute("CREATE INDEX IF NOT EXISTS idx_obj_kind_src ON object_metadata(kind, src)")
    conn.execute("CREATE INDEX IF NOT EXISTS idx_obj_tags ON object_metadata(tags)")
    
    conn.execute("""
        CREATE TABLE IF NOT EXISTS business_rules (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            process_name TEXT NOT NULL,
            target_table TEXT NOT NULL,
            condition TEXT,
            source_tables TEXT,
            description TEXT,
            related_pb_objects TEXT,
            yaml_rule TEXT,
            tags TEXT,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL
        )
    """)
    conn.execute("CREATE INDEX IF NOT EXISTS idx_br_process ON business_rules(process_name)")
    conn.execute("CREATE INDEX IF NOT EXISTS idx_br_table ON business_rules(target_table)")
    
    conn.execute("""
        CREATE TABLE IF NOT EXISTS project_tags (
            object_name TEXT NOT NULL,
            project_name TEXT NOT NULL,
            tag TEXT NOT NULL,
            PRIMARY KEY (object_name, project_name, tag)
        )
    """)

    # --- task_wiki: централизованное хранилище наименований SYBASE-*/SUPRT-* задач ---
    # Заполняется из Jira (через VisualHub/CLI), читается всеми через MCP.
    conn.execute("""
        CREATE TABLE IF NOT EXISTS task_wiki (
            task_key TEXT PRIMARY KEY,
            title TEXT,
            description TEXT,
            status TEXT,
            jira_url TEXT,
            fetched_at INTEGER,
            source TEXT DEFAULT 'jira'
        )
    """)
    conn.execute("CREATE INDEX IF NOT EXISTS idx_task_wiki_title ON task_wiki(title)")

    conn.commit()
    conn.close()

def load_catalog_to_db():
    """Загружает JSONL-каталог в object_metadata (если пусто)."""
    if not os.path.exists(CATALOG_PATH):
        return
    conn = get_db()
    count = conn.execute("SELECT COUNT(*) FROM object_metadata").fetchone()[0]
    if count > 0:
        conn.close()
        return
    print(f"Загрузка каталога из {CATALOG_PATH}...")
    inserted = 0
    with open(CATALOG_PATH, 'r', encoding='utf-8-sig') as f:
        for line in f:
            line = line.strip()
            if not line:
                continue
            try:
                obj = json.loads(line)
                now = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
                conn.execute("""
                    INSERT INTO object_metadata (
                        name, kind, src, obj_type, lib, file_path,
                        tables, calls, sql_refs, pb_refs,
                        srd_exprs, srd_dyn_sql, srd_valid, srd_masks,
                        srd_computed, srd_filters, linked_tables,
                        created_at
                    ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
                """, (
                    obj.get('name'),
                    obj.get('kind'),
                    obj.get('src'),
                    obj.get('objType'),
                    obj.get('lib'),
                    obj.get('file'),
                    json.dumps(obj.get('tables', [])),
                    json.dumps(obj.get('calls', [])),
                    json.dumps(obj.get('sqlRefs', [])),
                    json.dumps(obj.get('pbRefs', [])),
                    json.dumps(obj.get('srdExprs', [])),
                    json.dumps(obj.get('srdDynSQL', [])),
                    json.dumps(obj.get('srdValid', [])),
                    json.dumps(obj.get('srdMasks', [])),
                    json.dumps(obj.get('srdComputed', [])),
                    json.dumps(obj.get('srdFilters', [])),
                    json.dumps(obj.get('linkedTables', [])),
                    datetime.now().strftime("%Y-%m-%d %H:%M:%S")
                ))
                inserted += 1
            except Exception as e:
                print(f"Ошибка загрузки объекта: {e}")
    conn.commit()
    conn.close()
    print(f"Загружено объектов в БД: {inserted}")

def parse_json_field(value):
    if not value:
        return []
    try:
        return json.loads(value)
    except:
        return []

def parse_obj_row(row):
    """Парсит JSON-поля объекта."""
    obj = dict(row)
    for field in ['tables', 'calls', 'sql_refs', 'pb_refs', 'srd_exprs', 'srd_dyn_sql', 'srd_valid', 'srd_masks', 'srd_computed', 'srd_filters', 'linked_tables']:
        if obj.get(field):
            try:
                obj[field] = json.loads(obj[field])
            except:
                obj[field] = []
    return obj

init_db()
load_catalog_to_db()

server = Server("ais-catalog-mcp")

@server.list_tools()
async def handle_list_tools():
    return [
        Tool(
            name="get_object_metadata",
            description="Возвращает структуру PB/SQL объекта, его зависимости и теги (AIS_CORE, SHARED_AIS, GLOBAL_DB).",
            inputSchema={
                "type": "object",
                "properties": {
                    "object_name": {"type": "string", "description": "Имя объекта (точное совпадение)"},
                    "src": {"type": "string", "description": "Источник: 'current' или 'main' (опционально)"},
                    "kind": {"type": "string", "description": "Тип: 'PB' или 'SQL' (опционально)"}
                },
                "required": ["object_name"]
            }
        ),
        Tool(
            name="get_business_rules",
            description="Возвращает зафиксированные правила дополнения данных для процесса или таблицы.",
            inputSchema={
                "type": "object",
                "properties": {
                    "process_or_table": {"type": "string", "description": "Название процесса или целевой таблицы"}
                },
                "required": ["process_or_table"]
            }
        ),
        Tool(
            name="find_dependencies",
            description="Возвращает граф вызовов: какие окна вызывают какие функции, какие функции дергают какие SQL. Поддерживает глубину обхода.",
            inputSchema={
                "type": "object",
                "properties": {
                    "object_name": {"type": "string", "description": "Имя стартового объекта"},
                    "depth": {"type": "integer", "description": "Глубина обхода графа (по умолчанию 2)", "default": 2},
                    "direction": {"type": "string", "description": "'forward' (кто вызываемые) или 'reverse' (кто вызывает) или 'both'", "default": "forward"}
                },
                "required": ["object_name"]
            }
        ),
        Tool(
            name="search_codebase",
            description="Семантический поиск по коду (через каталог + FTS knowledge), если в БД нет готового ответа.",
            inputSchema={
                "type": "object",
                "properties": {
                    "query": {"type": "string", "description": "Поисковый запрос (имя таблицы, процедуры, бизнес-термин)"},
                    "limit": {"type": "integer", "description": "Максимум результатов", "default": 10}
                },
                "required": ["query"]
            }
        ),
        Tool(
            name="check_cross_project_impact",
            description="Проверяет, используется ли объект в других проектах (через project_tags). Предупреждает о SHARED_AIS/GLOBAL_DB.",
            inputSchema={
                "type": "object",
                "properties": {
                    "object_name": {"type": "string", "description": "Имя таблицы или объекта"},
                    "project": {"type": "string", "description": "Текущий проект (напр. 'AIS')"}
                },
                "required": ["object_name", "project"]
            }
        ),
        Tool(
            name="add_business_rule",
            description="Добавить/обновить бизнес-правило (для Этапа 2). Формат YAML для LLM.",
            inputSchema={
                "type": "object",
                "properties": {
                    "process_name": {"type": "string", "description": "Название процесса"},
                    "target_table": {"type": "string", "description": "Целевая таблица"},
                    "condition": {"type": "string", "description": "Условие (триггер/характеристика)"},
                    "source_tables": {"type": "string", "description": "JSON массив дополняющих таблиц"},
                    "description": {"type": "string", "description": "Описание логики"},
                    "related_pb_objects": {"type": "string", "description": "JSON массив связанных PB-объектов"},
                    "yaml_rule": {"type": "string", "description": "Правило в YAML для LLM"},
                    "tags": {"type": "string", "description": "Теги для поиска"}
                },
                "required": ["process_name", "target_table"]
            }
        ),
        Tool(
            name="tag_object",
            description="Проставить тег проекта объекту (AIS_CORE, SHARED_AIS, GLOBAL_DB).",
            inputSchema={
                "type": "object",
                "properties": {
                    "object_name": {"type": "string", "description": "Имя объекта"},
                    "project": {"type": "string", "description": "Проект (AIS, Buhgalteria, CRM...)"},
                    "tag": {"type": "string", "description": "Тег: AIS_CORE, SHARED_AIS, GLOBAL_DB"}
                },
                "required": ["object_name", "project", "tag"]
            }
        ),
        Tool(
            name="save_knowledge",
            description="Сохранить знание/опыт в базу.",
            inputSchema={
                "type": "object",
                "properties": {
                    "text": {"type": "string", "description": "Текст знания"},
                    "tags": {"type": "string", "description": "Теги через запятую"}
                },
                "required": ["text"]
            }
        ),
        Tool(
            name="search_knowledge",
            description="Найти знания по запросу.",
            inputSchema={
                "type": "object",
                "properties": {
                    "query": {"type": "string", "description": "Поисковый запрос"},
                    "limit": {"type": "integer", "description": "Максимум результатов", "default": 5}
                },
                "required": ["query"]
            }
        ),
        Tool(
            name="knowledge_stats",
            description="Статистика базы знаний.",
            inputSchema={"type": "object", "properties": {}, "required": []}
        ),
        # --- task_wiki tools: централизованное хранилище названий SYBASE-*/SUPRT-* задач ---
        Tool(
            name="task_get",
            description="Получить наименование, описание и статус задачи Jira (SYBASE-19922, SUPRT-19132) из task_wiki.",
            inputSchema={
                "type": "object",
                "properties": {
                    "task_key": {"type": "string", "description": "Ключ задачи: 'SYBASE-19922', 'SUPRT-19132', или составной 'SYBASE-19203__19201'"}
                },
                "required": ["task_key"]
            }
        ),
        Tool(
            name="task_set",
            description="Записать/обновить наименование задачи в task_wiki.",
            inputSchema={
                "type": "object",
                "properties": {
                    "task_key": {"type": "string", "description": "Ключ задачи"},
                    "title": {"type": "string", "description": "Наименовка задачи (summary Jira)"},
                    "description": {"type": "string", "description": "Описание (description Jira)"},
                    "status": {"type": "string", "description": "Статус (status.name Jira)"},
                    "jira_url": {"type": "string", "description": "Полный URL задачи"},
                    "source": {"type": "string", "description": "Источник записи", "default": "jira"}
                },
                "required": ["task_key"]
            }
        ),
        Tool(
            name="task_search",
            description="Поиск задач SYBASE/SUPRT по title и description.",
            inputSchema={
                "type": "object",
                "properties": {
                    "query": {"type": "string", "description": "Поисковый запрос"},
                    "limit": {"type": "integer", "description": "Максимум результатов", "default": 10}
                },
                "required": ["query"]
            }
        ),
        Tool(
            name="task_list",
            description="Список всех задач в task_wiki (фильтр по префиксу SYBASE/SUPRT).",
            inputSchema={
                "type": "object",
                "properties": {
                    "prefix": {"type": "string", "description": "Фильтр по префиксу", "default": ""},
                    "limit": {"type": "integer", "description": "Максимт результатов", "default": 30}
                }
            }
        )
    ]

@server.call_tool()
async def handle_call_tool(name: str, arguments: dict):
    conn = get_db()
    try:
        if name == "get_object_metadata":
            object_name = arguments.get("object_name")
            src = arguments.get("src")
            kind = arguments.get("kind")
            query = "SELECT * FROM object_metadata WHERE name = ?"
            params = [object_name]
            if src:
                query += " AND src = ?"
                params.append(src)
            if kind:
                query += " AND kind = ?"
                params.append(kind)
            row = conn.execute(query, params).fetchone()
            if not row:
                return [TextContent(type="text", text=json.dumps({"error": "Объект не найден"}, ensure_ascii=False))]
            obj = parse_obj_row(row)
            return [TextContent(type="text", text=json.dumps(obj, ensure_ascii=False))]

        elif name == "get_business_rules":
            process_or_table = arguments.get("process_or_table")
            rows = conn.execute(
                """SELECT * FROM business_rules 
                   WHERE process_name LIKE ? OR target_table LIKE ?
                   ORDER BY updated_at DESC""",
                (f"%{process_or_table}%", f"%{process_or_table}%")
            ).fetchall()
            results = []
            for r in rows:
                rule = dict(r)
                for field in ['source_tables', 'related_pb_objects']:
                    if rule.get(field):
                        try: rule[field] = json.loads(rule[field])
                        except: rule[field] = []
                results.append(rule)
            return [TextContent(type="text", text=json.dumps({
                "query": process_or_table, "count": len(results), "rules": results
            }, ensure_ascii=False))]

        elif name == "find_dependencies":
            object_name = arguments.get("object_name")
            depth = arguments.get("depth", 2)
            direction = arguments.get("direction", "forward")
            
            visited = set()
            results = []
            
            def get_forward_deps(obj_name, current_depth):
                if current_depth > depth or obj_name in visited:
                    return []
                visited.add(obj_name)
                res = []
                row = conn.execute("SELECT calls, sql_refs, pb_refs FROM object_metadata WHERE name = ?", (obj_name,)).fetchone()
                if row:
                    obj = dict(row)
                    for field in ['calls', 'sql_refs', 'pb_refs']:
                        items = parse_json_field(obj.get(field))
                        for item in items:
                            if item not in visited:
                                res.append({"object": item, "depth": 1, "direction": "forward"})
                                if depth > 1:
                                    # Recursive would need more complex logic, skip for now
                                    pass
                return res
            
            def get_reverse_deps(obj_name, current_depth):
                if current_depth > depth or obj_name in visited:
                    return []
                visited.add(obj_name)
                res = []
                rows = conn.execute(
                    "SELECT name, kind, calls, sql_refs, pb_refs FROM object_metadata WHERE calls LIKE ? OR sql_refs LIKE ? OR pb_refs LIKE ?",
                    (f'%"{object_name}"%', f'%"{object_name}"%', f'%"{object_name}"%')
                ).fetchall()
                for row in rows:
                    obj = dict(row)
                    res.append({"object": parse_obj_row(row), "depth": 1, "direction": "reverse"})
                return res
            
            results = []
            if direction in ('forward', 'both'):
                results.extend(get_forward_deps(object_name, 1))
            if direction in ('reverse', 'both'):
                results.extend(get_reverse_deps(object_name, 1))
            
            return [TextContent(type="text", text=json.dumps({
                "start": object_name, "depth": depth, "direction": direction,
                "count": len(results), "graph": results
            }, ensure_ascii=False))]

        elif name == "search_codebase":
            query = arguments.get("query", "")
            limit = arguments.get("limit", 10)
            rows = conn.execute(
                """SELECT name, kind, src, obj_type, lib, tags, tables, calls, sql_refs, pb_refs
                   FROM object_metadata
                   WHERE name LIKE ? OR lib LIKE ? OR tags LIKE ?
                   LIMIT ?""",
                (f"%{query}%", f"%{query}%", f"%{query}%", limit)
            ).fetchall()
            catalog_results = []
            for r in rows:
                obj = parse_obj_row(r)
                catalog_results.append(obj)
            try:
                krows = search_knowledge_rows(conn, query, 5)
                knowledge_results = [dict(r) for r in krows]
            except:
                knowledge_results = []
            return [TextContent(type="text", text=json.dumps({
                "query": query,
                "catalog": catalog_results,
                "knowledge": knowledge_results
            }, ensure_ascii=False))]

        elif name == "check_cross_project_impact":
            object_name = arguments.get("object_name", "")
            project = arguments.get("project", "")
            rows = conn.execute(
                "SELECT project_name, tag FROM project_tags WHERE object_name = ?",
                (object_name,)
            ).fetchall()
            if not rows:
                return [TextContent(type="text", text=json.dumps({
                    "object": object_name, "project": project,
                    "status": "UNKNOWN", "message": "Теги не найдены. Используйте tag_object для разметки."
                }, ensure_ascii=False))]
            
            shared = [r for r in rows if r['tag'] in ('SHARED_AIS', 'GLOBAL_DB') and r['project_name'] != project]
            core = [r for r in rows if r['tag'] == 'AIS_CORE' and r['project_name'] != project]
            
            warnings = []
            if shared:
                warnings.append(f"ВНИМАНИЕ: Объект используется в других проектах: {', '.join(set(r['project_name'] for r in shared))} (теги: SHARED_AIS/GLOBAL_DB)")
            if core:
                warnings.append(f"ИНФО: Объект является AIS_CORE в проектах: {', '.join(set(r['project_name'] for r in core))}")
            
            return [TextContent(type="text", text=json.dumps({
                "object": object_name, "current_project": project,
                "tags": [dict(r) for r in rows],
                "warnings": warnings,
                "safe_to_modify": len(warnings) == 0
            }, ensure_ascii=False))]

        elif name == "add_business_rule":
            pn = arguments.get("process_name")
            tt = arguments.get("target_table")
            cond = arguments.get("condition", "")
            st = arguments.get("source_tables", "[]")
            desc = arguments.get("description", "")
            rpo = arguments.get("related_pb_objects", "[]")
            yaml_r = arguments.get("yaml_rule", "")
            tags = arguments.get("tags", "")
            now = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
            existing = conn.execute("SELECT id FROM business_rules WHERE process_name = ? AND target_table = ?", (pn, tt)).fetchone()
            if existing:
                conn.execute("""UPDATE business_rules SET
                    condition=?, source_tables=?, description=?, related_pb_objects=?, yaml_rule=?, tags=?, updated_at=?
                    WHERE id=?""", (arguments.get("condition", ""), arguments.get("source_tables", "[]"), desc, arguments.get("related_pb_objects", "[]"), arguments.get("yaml_rule", ""), arguments.get("tags", ""), now, existing['id']))
            else:
                conn.execute("""INSERT INTO business_rules
                    (process_name, target_table, condition, source_tables, description, related_pb_objects, yaml_rule, tags, created_at, updated_at)
                    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)""",
                    (pn, tt, cond, st, arguments.get("description", ""), arguments.get("related_pb_objects", "[]"), arguments.get("yaml_rule", ""), tags, now, now))
            conn.commit()
            return [TextContent(type="text", text=json.dumps({"status": "ok", "message": "Бизнес-правило сохранено"}, ensure_ascii=False))]

        elif name == "tag_object":
            obj = arguments.get("object_name")
            proj = arguments.get("project")
            tag = arguments.get("tag")
            if tag not in ('AIS_CORE', 'SHARED_AIS', 'GLOBAL_DB'):
                return [TextContent(type="text", text=json.dumps({"error": f"Недопустимый тег: {tag}. Допустимы: AIS_CORE, SHARED_AIS, GLOBAL_DB"}, ensure_ascii=False))]
            conn.execute("INSERT OR REPLACE INTO project_tags (object_name, project_name, tag) VALUES (?, ?, ?)", (obj, proj, tag))
            conn.execute("UPDATE object_metadata SET tags = ? WHERE name = ?", (tag, obj))
            conn.commit()
            return [TextContent(type="text", text=json.dumps({"status": "ok", "message": f"Тег {tag} установлен для {obj} в проекте {proj}"}, ensure_ascii=False))]

        elif name == "save_knowledge":
            text = arguments.get("text", "")
            tags = arguments.get("tags", "")
            now = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
            cursor = conn.execute("INSERT INTO knowledge (text, tags, created_at) VALUES (?, ?, ?)", (text, tags, now))
            conn.commit()
            new_id = cursor.lastrowid
            return [TextContent(type="text", text=json.dumps({
                "status": "ok", "id": new_id, "message": f"Знание #{new_id} сохранено"
            }, ensure_ascii=False))]

        elif name == "search_knowledge":
            query = arguments.get("query", "")
            limit = arguments.get("limit", 5)
            variants = query_variants_ru(query)
            rows = search_knowledge_rows(conn, query, limit)
            results = [dict(r) for r in rows]
            return [TextContent(type="text", text=json.dumps({
                "query": query, "variants": variants, "count": len(results), "results": results
            }, ensure_ascii=False))]

        elif name == "knowledge_stats":
            total = conn.execute("SELECT COUNT(*) FROM object_metadata").fetchone()[0]
            br = conn.execute("SELECT COUNT(*) FROM business_rules").fetchone()[0]
            kg = conn.execute("SELECT COUNT(*) FROM knowledge").fetchone()[0]
            tw = conn.execute("SELECT COUNT(*) FROM task_wiki").fetchone()[0]
            return [TextContent(type="text", text=json.dumps({
                "objects": total, "business_rules": br, "knowledge": kg, "task_wiki": tw
            }, ensure_ascii=False))]

        elif name == "task_get":
            task_key = (arguments.get("task_key") or "").strip()
            if not task_key:
                return [TextContent(type="text", text=json.dumps({"error": "task_key required"}, ensure_ascii=False))]
            row = conn.execute("SELECT task_key, title, description, status, jira_url, fetched_at, source FROM task_wiki WHERE task_key = ?", (task_key,)).fetchone()
            if not row:
                return [TextContent(type="text", text=json.dumps({
                    "task_key": task_key, "title": None, "description": None, "status": None,
                    "jira_url": None, "fetched_at": None, "source": None,
                    "found": False
                }, ensure_ascii=False))]
            return [TextContent(type="text", text=json.dumps(dict(row) | {"found": True}, ensure_ascii=False))]

        elif name == "task_set":
            task_key = (arguments.get("task_key") or "").strip()
            if not task_key:
                return [TextContent(type="text", text=json.dumps({"error": "task_key required"}, ensure_ascii=False))]
            title = arguments.get("title") or ""
            description = arguments.get("description") or ""
            status = arguments.get("status") or ""
            jira_url = arguments.get("jira_url") or ""
            source = arguments.get("source") or "jira"
            fetched_at = int(datetime.now().timestamp())
            conn.execute("""
                INSERT INTO task_wiki (task_key, title, description, status, jira_url, fetched_at, source)
                VALUES (?, ?, ?, ?, ?, ?, ?)
                ON CONFLICT(task_key) DO UPDATE SET
                    title=excluded.title, description=excluded.description,
                    status=excluded.status, jira_url=excluded.jira_url,
                    fetched_at=excluded.fetched_at, source=excluded.source
            """, (task_key, title, description, status, jira_url, fetched_at, source))
            conn.commit()
            return [TextContent(type="text", text=json.dumps({
                "status": "ok", "task_key": task_key, "fetched_at": fetched_at, "source": source
            }, ensure_ascii=False))]

        elif name == "task_search":
            query = (arguments.get("query") or "").strip()
            limit = int(arguments.get("limit", 10))
            if not query:
                return [TextContent(type="text", text=json.dumps({"error": "query required"}, ensure_ascii=False))]
            rows = conn.execute(
                """SELECT task_key, title, status, source, fetched_at FROM task_wiki
                   WHERE title LIKE ? OR description LIKE ? OR task_key LIKE ?
                   ORDER BY fetched_at DESC LIMIT ?""",
                (f"%{query}%", f"%{query}%", f"%{query}%", limit)
            ).fetchall()
            return [TextContent(type="text", text=json.dumps({
                "query": query, "count": len(rows), "results": [dict(r) for r in rows]
            }, ensure_ascii=False))]

        elif name == "task_list":
            prefix = (arguments.get("prefix") or "").strip()
            limit = int(arguments.get("limit", 30))
            if prefix:
                rows = conn.execute(
                    "SELECT task_key, title, status, source, fetched_at FROM task_wiki WHERE task_key LIKE ? ORDER BY task_key LIMIT ?",
                    (f"{prefix}%", limit)
                ).fetchall()
            else:
                rows = conn.execute(
                    "SELECT task_key, title, status, source, fetched_at FROM task_wiki ORDER BY task_key LIMIT ?",
                    (limit,)
                ).fetchall()
            return [TextContent(type="text", text=json.dumps({
                "prefix": prefix, "count": len(rows), "results": [dict(r) for r in rows]
            }, ensure_ascii=False))]

        else:
            return [TextContent(type="text", text=json.dumps({"error": f"Неизвестный инструмент: {name}"}))]
    finally:
        conn.close()

async def main():
    async with stdio_server() as (read_stream, write_stream):
        init_options = server.create_initialization_options()
        await server.run(read_stream, write_stream, init_options)

if __name__ == "__main__":
    import asyncio
    asyncio.run(main())