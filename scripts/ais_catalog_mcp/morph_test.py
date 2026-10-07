# -*- coding: utf-8 -*-
r"""Тест расширения запроса для русской морфологии FTS5 (AI-AGENTS, П3).

Сравнивает: сырой MATCH (старое поведение) и search_knowledge_rows (новое).
Запуск:  "C:\AIS\AI\Prod\scripts\ais_catalog_mcp\.venv\Scripts\python.exe" morph_test.py
Код возврата: 0 — ошибок нет, 1 — есть (регрессия или пустой результат там,
где раньше было совпадение).
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import server  # noqa: E402

conn = server.get_db()

CASES = [
    "сканирование",                # есть в тексте
    "сканирования",                # формы нет в тексте — целевая дыра
    "правило",
    "правила",                     # форма
    "каталог документации",        # два слова
    "команды",                     # формы нет
    "сканирование документации",   # слово + форма
    '"точная фраза"',              # сложный запрос — без изменений
    "сканирование OR команды",     # FTS-оператор — без изменений
    "CSharp",
    "код",                         # короткое слово — без изменений
    "PRECOMMITHOOK",               # латиница без пробелов
    "несуществующее слово здесь",  # шум — 0 и там, и там
]

fail = 0
for q in CASES:
    try:
        old_ids = [r["id"] for r in conn.execute(
            "SELECT k.id FROM knowledge k JOIN knowledge_fts fts ON k.id = fts.rowid "
            "WHERE knowledge_fts MATCH ? ORDER BY rank LIMIT 5", (q,)).fetchall()]
        old_err = ""
    except Exception as e:
        old_ids, old_err = [], "FTS-ошибка: %s" % e
    rows = server.search_knowledge_rows(conn, q, 5)
    new_ids = [r["id"] for r in rows]
    print("=" * 72)
    print("запрос   :", q)
    print("варианты :", server.query_variants_ru(q))
    print("было     :", len(old_ids), old_ids, old_err)
    print("стало    :", len(new_ids), new_ids)
    if old_ids and not new_ids:
        fail += 1
        print("ОШИБКА РЕГРЕССИИ: были результаты, стало пусто")
    if len(new_ids) > 5:
        fail += 1
        print("ОШИБКА: нарушен лимит")

print("=" * 72)
print("Морфология «сканирования»:", len(server.search_knowledge_rows(conn, "сканирования", 5)),
      "результат(ов)")
print("ИТОГ: ошибок =", fail)
sys.exit(1 if fail else 0)
