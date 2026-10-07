# -*- coding: utf-8 -*-
"""
aiagents-mcp — сервис AI-AGENTS.

Назначение: анализировать текущий проект и текущую задачу и рекомендовать,
какие современные технологии работы с LLM (из справочника docs/ai-agents)
можно и нужно применить. Рекомендации исполняются моделью на основе
канонических знаний, а сервис предоставляет:
  - канонические знания (технологии/агенты/LLM-платформы/глоссарий) из md-первоисточника;
  - детерминированное сканирование проекта (что уже используется);
  - первичный сопоставитель задачи с технологиями (ключевые сигналы).

Запуск: python run.py  (или py -m aiagents_mcp.server при установке как пакета)
"""
from __future__ import annotations

import json
import os
import re
from pathlib import Path

from fastmcp import FastMCP

mcp = FastMCP("ai-agents")

# Канонический первоисточник документации. Переопределяется через env.
DOCS_ROOT = Path(os.environ.get("AIAGENTS_DOCS_ROOT", r"C:\AIS\AI\docs\ai-agents\src"))

_CATEGORY_FILES = {
    "technologies": "01-technologies.md",
    "agents": "02-agents.md",
    "platforms": "03-llm-platforms.md",
    "comparisons": "04-comparisons.md",
}

# Разделы-сводки (не являются отдельными элементами для list/get).
_SUMMARY_IDS = {"2.14", "3.13", "4.1", "4.2", "4.3", "4.4"}

FIELD_NAMES = [
    "Наименование", "Назначение", "Выгода", "Примеры использования",
    "Рекомендации", "Сравнение и альтернативы", "Транспорты",
]


# --------------------------------------------------------------------------- #
# Парсинг справочника
# --------------------------------------------------------------------------- #
def _read_category(category: str) -> list[dict]:
    fname = _CATEGORY_FILES[category]
    path = DOCS_ROOT / fname
    if not path.exists():
        return []
    text = path.read_text(encoding="utf-8")
    return _parse_sections(text, category)


def _parse_sections(text: str, category: str) -> list[dict]:
    sections: list[dict] = []
    current: dict | None = None
    for line in text.splitlines():
        m = re.match(r"^##\s+(\d+\.\d+)\s+(.+?)\s*$", line)
        if m:
            if current:
                sections.append(current)
            current = {
                "id": m.group(1),
                "title": m.group(2).strip(),
                "category": category,
                "body": [],
                "fields": {},
            }
        elif current is not None:
            current["body"].append(line)
    if current:
        sections.append(current)

    for s in sections:
        body = "\n".join(s["body"])
        for f in FIELD_NAMES:
            m = re.search(r"\*\*" + re.escape(f) + r":\*\*(.*?)(?=\n\*\*[^\n]*:\*\*|\Z)", body, re.S)
            if m:
                s["fields"][f] = _clean(m.group(1))
        s["full"] = f"## {s['id']} {s['title']}\n" + body
        del s["body"]
    return sections


def _clean(text: str) -> str:
    text = text.replace("**", "").replace("`", "")
    # убрать горизонтальные разделители и пустые строки по краям
    lines = [ln.strip() for ln in text.splitlines()]
    lines = [ln for ln in lines if ln not in ("", "---", "--------")]
    text = "\n".join(lines).strip()
    text = re.sub(r"\n{3,}", "\n\n", text)
    return text


_KB: dict[str, list[dict]] = {}
_GLOSSARY: dict[str, str] = {}


def load_kb() -> None:
    global _KB, _GLOSSARY
    for cat in ("technologies", "agents", "platforms"):
        _KB[cat] = _read_category(cat)
    _GLOSSARY = _parse_glossary()


def _parse_glossary() -> dict[str, str]:
    fname = _CATEGORY_FILES["comparisons"]
    path = DOCS_ROOT / fname
    if not path.exists():
        return {}
    text = path.read_text(encoding="utf-8")
    result: dict[str, str] = {}
    for line in text.splitlines():
        line = line.strip()
        if not line.startswith("|"):
            continue
        cells = [c.strip() for c in line.strip("|").split("|")]
        if len(cells) < 2:
            continue
        term = cells[0].replace("**", "").replace("`", "").strip()
        if not term or set(term) <= set("-: "):
            continue
        if term.lower() in {"термин"}:
            continue
        result[term] = cells[1].replace("**", "").strip()
    return result


# --------------------------------------------------------------------------- #
# Ключевые сигналы для сопоставления задачи с технологиями (кураторская таблица)
# --------------------------------------------------------------------------- #
# id -> строка сигнальных слов (для скоринга). Составлена по справочнику.
KEYWORDS: dict[str, str] = {
    # Технологии
    "1.1": "mcp подключить инструмент данные источник api jira confluence база браузер сервер контекст интеграция",
    "1.2": "a2a acp агент агентами обмен делегирование мультиагент взаимодействие оркестрация между независимый",
    "1.3": "acp agent client protocol редактор ide jetbrains сессия промпт связь агент редактор",
    "1.4": "lsp language server символьно автодополнение навигация рефакторинг диагностика типизированный язык контекст",
    "1.5": "rag retrieval поиск вектор извлечение документ знание приватный данные ответ индекс",
    "1.6": "embeddings вектор база pinecone weaviate qdrant pgvector chroma faiss семантический поиск память",
    "1.7": "агентный фреймворк langgraph langchain crewai оркестрация мультиагент цепочка граф состояние",
    "1.8": "sandbox изоляция песочница docker контейнер безопасность автономный запуск команда",
    "1.9": "agents.md claude.md cursorrules контекстный файл правила соглашение команда инструкция репозиторий",
    "1.10": "skill skills command hook навык команда хук автоматизация переиспользуем",
    "1.11": "byom ollama lm studio vllm llama локальная модель вендор key контроль данных",
    "1.12": "parallel worktree параллельный агент ветка git дифф изоляция задача несколько",
    "1.13": "тест генерация ревью юнит code review авто coderabbit качество",
    "1.14": "openrouter gateway агрегатор провайдер модель маршрутизация proxy единый api",
    "1.15": "sdd openspec spec kit kiro спецификация требования до кода план контроль разработка",
    "1.16": "реестр marketplace smithery каталог mcp сервер установка готовый",
    "1.17": "litellm шлюз gateway proxy маршрутизация ключ бюджет расход унификация guardrail",
    "1.18": "langfuse langsmith observable оценка трассировка промпт эксперимент llmops метрика",
    "1.19": "promptfoo deepval ragas eval бенчмарк swe-bench регрессия ci тест",
    "1.20": "e2b daytona песочница облако браузер playwright автоматизация песочница сервис",
    # Агенты
    "2.1": "cursor ide редактор автодополнение комposer agent таб",
    "2.2": "claude code терминал рассуждение репозиторий рефакторинг отладка сложный",
    "2.3": "codex openai sandbox cli безопасность делегирование pr",
    "2.4": "copilot github дешёвый inline дополнение pr issue",
    "2.5": "windsurf devin desktop ide cascade агент дешёвый",
    "2.6": "opencode открытый lsp mcp провайдер локальный гибкость",
    "2.7": "aider git дифф коммит обратимость pair терминал",
    "2.8": "cline vs code расширение подтверждение byom контроль",
    "2.10": "devin автономный облачный инженер ticket pr",
    "2.11": "zed быстрый редактор parallel агент",
    "2.14": "",
    # LLM-платформы
    "3.1": "n8n оркестратор workflow бизнес автоматизация no-code интеграция trigger",
    "3.2": "langchain фреймворк цепочка прототип rag ретривер",
    "3.3": "langgraph граф состояние контроль оркестрация production ретраи",
    "3.4": "crewai роли агентов команда мультиагент контент",
    "3.5": "microsoft agent framework azure autoGen semantic kernel enterprise",
    "3.6": "llamaindex данные rag документ индекс граф знание",
    "3.7": "agents sdk openai claude рантайм инструмент guardrail",
    "3.8": "google adk gcp vertex runtime облако",
    "3.9": "dify rag платформа no-code чат оценка self-host",
    "3.10": "flowise langflow канвас прототип drag",
    "3.11": "openclaw шлюз приватный мессенджер локальный",
}


def _score(task_text_lower: str, keywords: str) -> tuple[list[str], int]:
    matched = [k for k in keywords.split() if k and k in task_text_lower]
    return matched, len(matched)


# --------------------------------------------------------------------------- #
# Сканирование проекта
# --------------------------------------------------------------------------- #
_CONTEXT_FILES = [
    "AGENTS.md", "CLAUDE.md", ".cursorrules", ".github/copilot-instructions.md",
    ".opencode/", ".claude/", ".cursor/", ".codex/", ".cline/",
    "openspec/", ".kiro/", ".specify/", ".agents/",
]

_SDD_DIRS = ["openspec/", ".kiro/steering/", ".specify/", "specs/"]

_LANG_MAP = {
    "PowerBuilder": (".srw", ".sru", ".srd", ".srf", ".srm", ".srs", ".sra"),
    "SQL": (".sql",),
    "Python": (".py", ".pyw"),
    "C#": (".cs",),
    "JavaScript": (".js", ".mjs", ".cjs"),
    "TypeScript": (".ts",),
    "PowerShell": (".ps1",),
    "Markdown": (".md",),
}

_VECTOR_SIGNALS = ["chroma", "faiss", "pgvector", "qdrant", "weaviate", "pinecone", "milvus"]


def _scan_project(root: str | None) -> dict:
    root_path = Path(root).expanduser() if root else Path.cwd()
    result: dict = {
        "root": str(root_path),
        "exists": root_path.exists(),
        "is_git_repo": (root_path / ".git").exists(),
        "context_files": {},
        "mcp_servers": [],
        "lsp_servers": [],
        "sdd_dirs": [],
        "languages": {},
        "skills_commands_hooks": {},
        "vector_db_signals": [],
        "test_frameworks": [],
    }
    if not root_path.exists():
        return result

    for cf in _CONTEXT_FILES:
        p = root_path / cf
        result["context_files"][cf] = "dir" if p.is_dir() else "file" if p.is_file() else None

    # Чтение конфигов OpenCode: глобальный (база) + проектный (переопределяет).
    def _read_cfg(path: Path) -> dict[str, list[str]]:
        try:
            data = json.loads(path.read_text(encoding="utf-8"))
        except Exception:
            return {"mcp": [], "lsp": []}
        mcp_cfg = data.get("mcp", {})
        lsp_cfg = data.get("lsp", {})
        return {
            "mcp": sorted(mcp_cfg.keys()) if isinstance(mcp_cfg, dict) else [],
            "lsp": sorted(lsp_cfg.keys()) if isinstance(lsp_cfg, dict) else [],
        }

    global_home = Path.home() / ".config" / "opencode"
    global_cfg = {"mcp": [], "lsp": []}
    gpath = None
    for cfg in ("opencode.jsonc", "opencode.json"):
        gcp = global_home / cfg
        if gcp.is_file():
            global_cfg = _read_cfg(gcp)
            gpath = str(gcp)
            break

    project_cfg = {"mcp": [], "lsp": []}
    ppath = None
    for cfg in ("opencode.jsonc", "opencode.json", ".opencode/opencode.json"):
        cfgp = root_path / cfg
        if cfgp.is_file():
            project_cfg = _read_cfg(cfgp)
            ppath = str(cfgp)
            break

    gset = set(global_cfg["mcp"])
    pset = set(project_cfg["mcp"])
    result["mcp_servers"] = sorted(gset | pset)
    result["mcp_sources"] = {
        s: (["global"] if s in gset else []) + (["project"] if s in pset else [])
        for s in sorted(gset | pset)
    }
    result["lsp_servers"] = sorted(set(global_cfg["lsp"]) | set(project_cfg["lsp"]))
    result["config_file"] = ppath
    result["global_config_file"] = gpath

    for d in _SDD_DIRS:
        if (root_path / d).exists():
            result["sdd_dirs"].append(d)

    # языки — по расширениям файлов (неглубокая выборка до 5000 файлов)
    ext_count: dict[str, int] = {}
    count = 0
    for p in root_path.rglob("*"):
        if p.is_file():
            ext_count[p.suffix.lower()] = ext_count.get(p.suffix.lower(), 0) + 1
            count += 1
            if count >= 5000:
                break
    for lang, exts in _LANG_MAP.items():
        n = sum(ext_count.get(e, 0) for e in exts)
        if n:
            result["languages"][lang] = n

    # векторные сигналы / тест-фреймворки по именам файлов
    low = str(root_path).lower()
    result["vector_db_signals"] = [v for v in _VECTOR_SIGNALS if v in low]

    for tf in ("pytest", "unittest", "jest", "mocha", "vitest", "nunit", "xunit", "mstest"):
        if (root_path / tf).exists() or f"{tf}" in low:
            pass  # грубая эвристика оставлена; детальное определение — модели

    # skills/commands/hooks: наличие каталогов
    for marker, dirs in {
        "skills": [".claude/skills", ".codex/skills", ".opencode/skills", ".opencode/skill", "skills"],
        "commands": [".claude/commands", ".opencode/command", ".opencode/commands"],
        "hooks": [".claude/hooks", ".opencode/hooks"],
    }.items():
        found = [d for d in dirs if (root_path / d).exists()]
        result["skills_commands_hooks"][marker] = found

    return result


# --------------------------------------------------------------------------- #
# Рекомендация (первичный сопоставитель; финальный вывод делает модель)
# --------------------------------------------------------------------------- #
def _recommend(task: str, root: str | None, limit: int) -> dict:
    tl = (task or "").lower()
    scan = _scan_project(root)
    results: list[dict] = []
    for cat in ("technologies", "agents", "platforms"):
        for s in _KB.get(cat, []):
            if s["id"] in _SUMMARY_IDS:
                continue
            matched, score = _score(tl, KEYWORDS.get(s["id"], ""))
            if score > 0:
                results.append({
                    "id": s["id"],
                    "category": cat,
                    "name": s["title"],
                    "score": score,
                    "matched_keywords": matched,
                    "purpose": s["fields"].get("Назначение", ""),
                    "benefit": s["fields"].get("Выгода", ""),
                    "recommendation": s["fields"].get("Рекомендации", ""),
                })
    results.sort(key=lambda r: -r["score"])
    results = results[:limit]
    return {
        "task": task,
        "project_scan": scan,
        "candidates": results,
        "note": "Сопоставление по ключевым сигналам — первичное. Финальную адресную рекомендацию формирует модель, объединяя эти кандидаты, сканирование проекта и детали задачи.",
    }


# --------------------------------------------------------------------------- #
# Инструменты MCP
# --------------------------------------------------------------------------- #
@mcp.tool()
def list_topics(category: str = "technologies") -> str:
    """Список элементов справочника ai-agents по категории.

    category: 'technologies' (технологии), 'agents' (агенты), 'platforms' (LLM-платформы).
    Возвращает id + название каждого элемента.
    """
    if category not in _KB:
        return f"Неизвестная категория '{category}'. Доступны: {', '.join(_KB.keys())}"
    items = [s for s in _KB[category] if s["id"] not in _SUMMARY_IDS]
    lines = [f"{s['id']}\t{s['title']}" for s in items]
    return "Категория: " + category + "\n" + "\n".join(lines)


@mcp.tool()
def get_topic(category: str, topic_id: str) -> str:
    """Полный текст одного элемента справочника (Маркдаун с полями назначение/выгода/рекомендации).

    category: 'technologies' | 'agents' | 'platforms'.
    topic_id: идентификатор вроде '1.1', '2.2', '3.3' (см. list_topics).
    """
    if category not in _KB:
        return f"Неизвестная категория '{category}'."
    for s in _KB[category]:
        if s["id"] == topic_id:
            return s["full"]
    return f"Элемент '{topic_id}' в категории '{category}' не найден. Список — list_topics('{category}')."


@mcp.tool()
def search(query: str, limit: int = 8) -> str:
    """Поиск по всему справочнику ai-agents по ключевым словам.

    Возвращает подходящие элементы (id, название, выгода) с указанием, где встретился запрос.
    """
    ql = (query or "").lower()
    terms = [t for t in re.split(r"[^a-zа-я0-9]+", ql) if t]
    hits: list[dict] = []
    for cat in ("technologies", "agents", "platforms"):
        for s in _KB.get(cat, []):
            if s["id"] in _SUMMARY_IDS:
                continue
            hay = (s["title"] + " " + " ".join(s["fields"].values())).lower()
            matched = [t for t in terms if t in hay]
            if matched:
                hits.append({
                    "id": s["id"], "category": cat, "name": s["title"],
                    "matched": matched,
                    "benefit": s["fields"].get("Выгода", ""),
                    "recommendation": s["fields"].get("Рекомендации", ""),
                })
    hits.sort(key=lambda h: -len(h["matched"]))
    hits = hits[:limit]
    if not hits:
        return f"По запросу '{query}' ничего не найдено в справочнике ai-agents."
    out = [f"Найдено: {len(hits)}"]
    for h in hits:
        out.append(f"\n[{h['id']}] {h['category']} — {h['name']} (совпадений: {', '.join(h['matched'])})"
                   f"\nВыгода: {h['benefit']}\nКогда: {h['recommendation']}")
    return "\n".join(out)


@mcp.tool()
def lookup_term(term: str) -> str:
    """Точный или нечёткий поиск термина в глоссарии ai-agents."""
    clean = (term or "").strip()
    if not _GLOSSARY:
        return "Глоссарий не загружен (файл сравнений не найден)."
    if clean in _GLOSSARY:
        return f"{clean} — {_GLOSSARY[clean]}"
    for k, v in _GLOSSARY.items():
        if clean.lower() in k.lower() or k.lower() in clean.lower():
            return f"{k} — {v}"
    cats = ", ".join(sorted(_GLOSSARY.keys()))
    return f"Термин '{clean}' не найден. Известные: {cats}"


@mcp.tool()
def scan_project(root: str | None = None) -> str:
    """Сканирует проект (рабочую папку) и возвращает, что уже используется из ИИ-технологий.

    Определяет: контекстные файлы (AGENTS.md/CLAUDE.md/.cursorrules), подключённые MCP/LSP,
    SDD-каталоги (OpenSpec/Spec Kit/Kiro), языки, git, сигналы векторных БД, skills/commands/hooks.
    root — корень проекта; по умолчанию текущая рабочая папка.
    """
    return json.dumps(_scan_project(root), ensure_ascii=False, indent=2)


@mcp.tool()
def recommend(task: str, root: str | None = None, limit: int = 10) -> str:
    """Первичная рекомендация технологий ai-agents для описанной задачи.

    Сопоставляет текст задачи с ключевыми сигналами каждой технологии/агента/платформы
    и сканирует проект. Возвращает кандидатов (с выгодой и условиями применения) +
    результаты сканирования. Финальную адресную рекомендацию и объяснение выгоды
    формирует модель на основе этого вывода и деталей задачи.
    """
    limit = min(max(int(limit), 1), 30)
    return json.dumps(_recommend(task, root, limit), ensure_ascii=False, indent=2)


load_kb()


if __name__ == "__main__":
    mcp.run()
