# -*- coding: utf-8 -*-
r"""
trigger-audit.py — R2/R5 (спека C:\AIS\AI\Problem\SPEC_KES_JSON_DELETIONS.md).

Аудит и одноразовая перезапись производных JSON-описаний Katalog: находит
триггер-токены KES (HEUR:Trojan.PowerShell.Obfus.b) и заменяет их на плейсхолдер
«см. исходник» + поле Source, чтобы эвристика не удаляла файлы.

Правила ТЕ же, что в C# DescriptionCache.Sanitize:
  - единый список токенов: C:\\AIS\\AI\\Prod\\config\\trigger_tokens.txt;
  - токен из одних латинских букв => целое слово (\\b...\\b), иначе — литеральный;
  - регистр не важен.

R5 (verify-after-write): после записи файл перечитывается, парсится и
перепроверяется; до 3 попыток.

Использование:
  python trigger-audit.py                # аудит (только отчёт, dry-run)
  python trigger-audit.py --write        # перезаписать грязные файлы
  python trigger-audit.py --dir <папка>  # свой каталог (по умолчанию descriptions)
"""
import argparse
import json
import re
import sys
from pathlib import Path

PROD = Path(__import__("os").environ.get("AIS_PROD", r"C:\AIS\AI\Prod"))
TOKENS_FILE = Path(__import__("os").environ.get(
    "KATALOG_TOKENS", str(PROD / "config" / "trigger_tokens.txt")))
DEFAULT_DIR = PROD / "services" / "Katalog" / "data" / "descriptions"
MARK = "«см. исходник»"

FALLBACK_TOKENS = [
    "Start-Process", "-WindowStyle", "hidden", "IEX", "FromBase64String",
    "-EncodedCommand", "-ExecutionPolicy", "Bypass", "WScript.Shell",
    "New-Object Net.WebClient", "DownloadString", "-nop", "-w hidden",
    "Invoke-Expression", "amsi",
]


def load_patterns(tokens_path: Path):
    tokens = []
    try:
        for raw in tokens_path.read_text(encoding="utf-8-sig").splitlines():
            t = raw.strip()
            if t and not t.startswith("#"):
                tokens.append(t)
    except OSError:
        pass
    if not tokens:
        tokens = list(FALLBACK_TOKENS)
    pats = []
    for t in tokens:
        esc = re.escape(t)
        # то же правило, что в C#: только латинские буквы => целое слово
        word = bool(t) and t.isascii() and t.isalpha()
        pats.append(re.compile(r"\b" + esc + r"\b" if word else esc, re.I))
    return tokens, pats


def sanitize(obj, pats, source=""):
    """Рекурсивно заменяет триггер-токены во всех строках (источник — поле Source)."""
    if isinstance(obj, str):
        for rx in pats:
            obj = rx.sub(MARK + (": " + source if source else ""), obj)
        return obj
    if isinstance(obj, dict):
        src = obj.get("Source") if isinstance(obj.get("Source"), str) else source
        return {k: sanitize(v, pats, src) for k, v in obj.items()}
    if isinstance(obj, list):
        return [sanitize(v, pats, source) for v in obj]
    return obj


def has_triggers(obj, pats):
    if isinstance(obj, str):
        return any(rx.search(obj) for rx in pats)
    if isinstance(obj, dict):
        return any(has_triggers(v, pats) for v in obj.values())
    if isinstance(obj, list):
        return any(has_triggers(v, pats) for v in obj)
    return False


def dump(obj):
    # формат в точности как System.Text.Json WriteIndented: 2 пробела, UTF-8 без BOM
    return json.dumps(obj, ensure_ascii=False, indent=2)


def write_verified(path: Path, text: str, pats) -> bool:
    # R5: verify-after-write до 3 попыток
    for attempt in range(1, 4):
        path.write_text(text, encoding="utf-8")
        try:
            back = path.read_text(encoding="utf-8")
            parsed = json.loads(back)
            if not has_triggers(parsed, pats):
                return True
        except (OSError, ValueError):
            pass
        print(f"  [AV-DELETION] {path.name} (попытка {attempt}/3)")
    return False


def main():
    ap = argparse.ArgumentParser(description="Аудит/перезапись триггер-токенов KES в JSON")
    ap.add_argument("--dir", default=str(DEFAULT_DIR), help="каталог с JSON")
    ap.add_argument("--write", action="store_true", help="перезаписать грязные файлы")
    ap.add_argument("--tokens", default=str(TOKENS_FILE), help="файл со списком токенов")
    args = ap.parse_args()

    tokens, pats = load_patterns(Path(args.tokens))
    root = Path(args.dir)
    if not root.is_dir():
        print(f"Каталог не найден: {root}")
        return 1

    files = sorted(root.rglob("*.json"))
    dirty, written, failed, broken = [], 0, 0, 0

    for f in files:
        try:
            data = json.loads(f.read_text(encoding="utf-8-sig"))
        except (OSError, ValueError):
            broken += 1
            continue
        if not has_triggers(data, pats):
            continue
        dirty.append(f)
        if args.write:
            cleaned = sanitize(data, pats)
            if write_verified(f, dump(cleaned), pats):
                written += 1
            else:
                failed += 1

    mode = "ПЕРЕЗАПИСЬ" if args.write else "АУДИТ (dry-run, без изменений)"
    print(f"[{mode}] каталог: {root}")
    print(f"  файлов проверено: {len(files)}")
    print(f"  с триггер-токенами: {len(dirty)}")
    if broken:
        print(f"  не разобрались (битый JSON): {broken}")
    if args.write:
        print(f"  перезаписано и проверено: {written}")
        if failed:
            print(f"  НЕ удержались (AV): {failed}")
            for f in dirty[:10]:
                print(f"    {f}")
        # контрольный повторный аудит после перезаписи
        left = 0
        for f in dirty:
            try:
                if has_triggers(json.loads(f.read_text(encoding="utf-8-sig")), pats):
                    left += 1
            except (OSError, ValueError):
                left += 1
        print(f"  осталось грязных после перезаписи: {left}")
        if failed or left:
            return 2
    else:
        for f in dirty[:40]:
            print(f"    {f}")
        if len(dirty) > 40:
            print(f"    ... и ещё {len(dirty) - 40}")
        print("  Запустите с --write, чтобы применить фильтр R2.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
