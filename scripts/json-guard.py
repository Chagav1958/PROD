# -*- coding: utf-8 -*-
"""
json-guard.py — защита критических JSON/JSONC/конфигурационных файлов проекта
от удаления и повреждения антивирусом.

ВАЖНО: антивирус удаляет файлы ПО СОДЕРЖИМОМУ («файлы с контекстом»), поэтому
простое копирование (.zip) НЕ помогает — резервная копия с тем же содержимым
тоже удаляется. Решение — шифрование:

  - резервные копии хранятся ЗАШИФРОВАННЫМИ (AES-256-GCM) → байты непрозрачны,
    антивирус не может сопоставить их со своими сигнатурами контента;
  - ключ шифрования хранится в Windows Credential Manager (через `keyring`) —
    это не файл на диске, который сканирует антивирус; при недоступности
    CredMan ключ кладётся в файл из случайных байт (случайные байты не
    «контекст» и не детектятся).

Подкоманды:
  backup   — зашифрованная резервная копия всех критичных файлов (версионированная)
  verify   — сверить текущие файлы с последней копией (OK/CHANGED/MISSING)
  list     — список резервных копий
  restore  — восстановить файлы из выбранной копии

Запуск: python json-guard.py backup   (или через json-guard.bat)

Зависимости: cryptography, keyring (установлены в venv sybase-docs-mcp).
"""
import argparse
import base64
import hashlib
import io
import json
import os
import sys
import zipfile
from datetime import datetime
from pathlib import Path

from cryptography.hazmat.primitives.ciphers.aead import AESGCM

# --------------------------------------------------------------------------- #
# Настройки
# --------------------------------------------------------------------------- #
PROD_ROOT = Path(os.environ.get("JSON_GUARD_PROD", r"C:\AIS\AI\Prod"))
GUARD_DIR = Path(os.environ.get("JSON_GUARD_DIR", PROD_ROOT / "archives" / "JSON-GUARD"))

_MAGIC = b"JSONGRD1"          # сигнатура + версия
_NONCE_LEN = 12

_KEYRING_SERVICE = "AIS/JSON-GUARD"
_KEYRING_USER = "aes256key"


def _out(s: object) -> None:
    print(str(s))


# Явные критичные файлы (абсолютные пути). Секреты тоже — они зашифрованы.
_EXPLICIT_FILES = [
    PROD_ROOT / "opencode.jsonc",
    PROD_ROOT / ".mcp.json",
    PROD_ROOT / "pb_lsp_config.json",
    PROD_ROOT / "config.json.example",
    PROD_ROOT / "package.json",
    PROD_ROOT / "package-lock.json",
    Path(r"C:\Users\vchaga\.config\opencode\opencode.jsonc"),  # активный конф. OpenCode
    Path(r"C:\Users\vchaga\.config\opencode\package.json"),
]

_SWEEP_DIRS = [PROD_ROOT / "config"]
_INCLUDE_EXT = {".json", ".jsonc", ".txt", ".example"}


# --------------------------------------------------------------------------- #
# Ключ шифрования
# --------------------------------------------------------------------------- #
def _load_key_from_credman() -> bytes | None:
    try:
        import keyring
    except Exception:
        return None
    try:
        b64 = keyring.get_password(_KEYRING_SERVICE, _KEYRING_USER)
    except Exception:
        return None
    if not b64:
        return None
    try:
        return base64.b64decode(b64)
    except Exception:
        return None


def _keyfile_path() -> Path:
    return Path(os.environ.get("JSON_GUARD_KEYFILE", GUARD_DIR / ".key"))


def _load_key_from_file() -> bytes | None:
    kf = _keyfile_path()
    if kf.is_file():
        data = kf.read_bytes()
        if len(data) == 32:
            return data
    return None


def _get_key() -> bytes:
    key = _load_key_from_credman()
    if key:
        return key
    key = _load_key_from_file()
    if key:
        return key
    # Создать новый ключ и сохранить (предпочтительно в CredMan).
    key = os.urandom(32)
    try:
        import keyring
        keyring.set_password(_KEYRING_SERVICE, _KEYRING_USER, base64.b64encode(key).decode())
        _out(f"Ключ создан и сохранён в Windows Credential Manager ({_KEYRING_SERVICE}).")
    except Exception as e:
        _keyfile_path().parent.mkdir(parents=True, exist_ok=True)
        _keyfile_path().write_bytes(key)
        _out(f"CredMan недоступен ({e}); ключ сохранён в файл {_keyfile_path()} (случайные байты).")
    return key


# --------------------------------------------------------------------------- #
# Шифрование
# --------------------------------------------------------------------------- #
def _encrypt(key: bytes, plaintext: bytes) -> bytes:
    nonce = os.urandom(_NONCE_LEN)
    aesgcm = AESGCM(key)
    ct = aesgcm.encrypt(nonce, plaintext, _MAGIC)
    return _MAGIC + nonce + ct


def _decrypt(key: bytes, blob: bytes) -> bytes:
    if not blob.startswith(_MAGIC):
        raise ValueError("Неверная сигнатура резервной копии (или файл повреждён).")
    nonce = blob[len(_MAGIC): len(_MAGIC) + _NONCE_LEN]
    ct = blob[len(_MAGIC) + _NONCE_LEN:]
    aesgcm = AESGCM(key)
    return aesgcm.decrypt(nonce, ct, _MAGIC)


# --------------------------------------------------------------------------- #
# Сбор файлов и хэши
# --------------------------------------------------------------------------- #
def _collect_files() -> list[Path]:
    files: list[Path] = []
    seen: set[Path] = set()
    for f in _EXPLICIT_FILES:
        try:
            rp = f.resolve()
        except OSError:
            rp = f
        if rp not in seen:
            seen.add(rp)
            files.append(rp)
    for d in _SWEEP_DIRS:
        if not d.exists():
            continue
        for p in sorted(d.rglob("*")):
            if not p.is_file() or ".git" in p.parts:
                continue
            if ".bak" in p.name or p.suffix.lower() == ".bak":
                continue
            if p.suffix.lower() in _INCLUDE_EXT or "example" in p.name.lower():
                try:
                    rp = p.resolve()
                except OSError:
                    rp = p
                if rp not in seen:
                    seen.add(rp)
                    files.append(rp)
    return files


def _sha256_bytes(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def _sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


def _rel(path: Path) -> str:
    return str(path).replace(":", "").replace("\\", "/").lstrip("/")


def _arc_to_path(arc: str) -> Path:
    for f in _collect_files():
        if _rel(f) == arc:
            return f
    return Path(arc.replace("/", "\\"))


def _stamp() -> str:
    return datetime.now().strftime("%Y%m%d_%H%M%S")


# --------------------------------------------------------------------------- #
# Команды
# --------------------------------------------------------------------------- #
def _cleanup_legacy() -> None:
    """Удалить старые НЕзашифрованные копии (.zip/.sha256) — они уязвимы для AV."""
    if not GUARD_DIR.exists():
        return
    for pat in ("*.zip", "*.sha256"):
        for old in GUARD_DIR.glob(pat):
            old.unlink(missing_ok=True)


def cmd_backup(args) -> int:
    GUARD_DIR.mkdir(parents=True, exist_ok=True)
    _cleanup_legacy()
    key = _get_key()
    files = _collect_files()
    stamp = _stamp()

    missing: list[Path] = []
    manifest_lines: list[str] = []
    buf = io.BytesIO()
    with zipfile.ZipFile(buf, "w", zipfile.ZIP_DEFLATED) as z:
        for f in files:
            if not f.is_file():
                missing.append(f)
                manifest_lines.append(f"MISSING  {_rel(f)}")
                continue
            z.write(f, _rel(f))
            manifest_lines.append(f"{_sha256_file(f)}  {_rel(f)}")
    manifest_lines.append(f"# created {datetime.now().isoformat()}")
    manifest_text = "\n".join(manifest_lines) + "\n"
    with zipfile.ZipFile(buf, "a", zipfile.ZIP_DEFLATED) as z:
        z.writestr("MANIFEST.sha256", manifest_text)

    blob = _encrypt(key, buf.getvalue())
    enc_path = GUARD_DIR / f"json_guard_{stamp}.enc"
    enc_path.write_bytes(blob)

    # Боковой индекс (открытый, БЕЗ секретов): только мета + хэш шифротекста.
    index = {
        "created": datetime.now().isoformat(),
        "files": len(files),
        "missing": len(missing),
        "sha256": _sha256_bytes(blob),
    }
    (GUARD_DIR / f"json_guard_{stamp}.index").write_text(
        json.dumps(index, ensure_ascii=False, indent=2), encoding="utf-8"
    )

    _out(f"Зашифрованная копия: {enc_path}")
    _out(f"Сохранено файлов: {len(files) - len(missing)} (ЗАШИФРОВАНО)")
    if missing:
        _out(f"НЕ НАЙДЕНЫ ({len(missing)}): " + ", ".join(str(m) for m in missing))

    _prune(args.keep)
    return 0


def _prune(keep: int) -> None:
    encs = sorted(GUARD_DIR.glob("json_guard_*.enc"))
    if len(encs) > keep:
        for old in encs[: len(encs) - keep]:
            old.unlink(missing_ok=True)
            old.with_suffix(".index").unlink(missing_ok=True)


def cmd_list(args) -> int:
    encs = sorted(GUARD_DIR.glob("json_guard_*.enc"))
    if not encs:
        _out("Резервных копий нет.")
        return 0
    _out(f"Зашифрованные резервные копии ({len(encs)}):")
    for e in encs:
        idx = e.with_suffix(".index")
        info = ""
        if idx.is_file():
            try:
                d = json.loads(idx.read_text(encoding="utf-8"))
                info = f"  файлов={d.get('files')}, пропущено={d.get('missing')}"
            except Exception:
                pass
        _out(f"  {e.name}  ({e.stat().st_size} байт){info}")
    return 0


def _decrypt_latest() -> tuple[bytes, str]:
    encs = sorted(GUARD_DIR.glob("json_guard_*.enc"))
    if not encs:
        raise FileNotFoundError("Резервных копий нет.")
    key = _get_key()
    blob = encs[-1].read_bytes()
    plaintext = _decrypt(key, blob)
    return plaintext, encs[-1].name


def _parse_manifest_bytes(plaintext: bytes) -> dict[str, str]:
    result: dict[str, str] = {}
    with zipfile.ZipFile(io.BytesIO(plaintext)) as z:
        manifest = z.read("MANIFEST.sha256").decode("utf-8")
    for line in manifest.splitlines():
        line = line.strip()
        if not line or line.startswith("#"):
            continue
        parts = line.split(None, 1)
        if len(parts) == 2:
            result[parts[1]] = parts[0]
    return result


def cmd_verify(args) -> int:
    plaintext, name = _decrypt_latest()
    manifest = _parse_manifest_bytes(plaintext)
    _out(f"Сверка с копией: {name}")
    ok = missing = changed = 0
    for arc, expected in manifest.items():
        path = _arc_to_path(arc)
        if not path.is_file():
            _out(f"  MISSING  {arc}")
            missing += 1
            continue
        actual = _sha256_file(path)
        if expected == "MISSING" or actual != expected:
            _out(f"  CHANGED  {arc}")
            changed += 1
        else:
            ok += 1
    _out(f"Итого: OK={ok}, CHANGED={changed}, MISSING={missing}")
    return 0 if (missing == 0 and changed == 0) else 2


def cmd_restore(args) -> int:
    target = Path(args.to) if args.to else None
    if args.zip:
        enc_path = Path(args.zip)
        if not enc_path.is_file():
            _out(f"Копия не найдена: {enc_path}")
            return 1
        key = _get_key()
        plaintext = _decrypt(key, enc_path.read_bytes())
    else:
        plaintext, name = _decrypt_latest()
        _out(f"Использую последнюю копию: {name}")

    with zipfile.ZipFile(io.BytesIO(plaintext)) as z:
        names = [n for n in z.namelist() if n != "MANIFEST.sha256"]
        dest = target or PROD_ROOT
        _out(f"Будет восстановлено файлов: {len(names)} (в {dest if target else 'исходные места'})")
        if not args.yes:
            _out("Для реального восстановления добавьте --yes")
            return 0
        for n in names:
            d = (target / n) if target else _arc_to_path(n)
            d.parent.mkdir(parents=True, exist_ok=True)
            with z.open(n) as src, open(d, "wb") as out:
                out.write(src.read())
        _out("Восстановление завершено.")
    return 0


# --------------------------------------------------------------------------- #
# CLI
# --------------------------------------------------------------------------- #
def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(prog="json-guard", description="Защита критических JSON-файлов от антивируса (шифрованием).")
    sub = parser.add_subparsers(dest="cmd", required=True)

    pb = sub.add_parser("backup", help="Создать зашифрованную резервную копию")
    pb.add_argument("--keep", type=int, default=20, help="Хранить последних N копий (по умолчанию 20)")
    pb.set_defaults(func=cmd_backup)

    pv = sub.add_parser("verify", help="Сверить файлы с последней копией")
    pv.set_defaults(func=cmd_verify)

    pl = sub.add_parser("list", help="Список резервных копий")
    pl.set_defaults(func=cmd_list)

    pr = sub.add_parser("restore", help="Восстановить файлы из копии")
    pr.add_argument("--zip", help="Путь к .enc-копии (по умолчанию последняя)")
    pr.add_argument("--to", help="Каталог для распаковки (по умолчанию исходные места)")
    pr.add_argument("--yes", action="store_true", help="Подтвердить восстановление")
    pr.set_defaults(func=cmd_restore)

    args = parser.parse_args(argv)
    return args.func(args)


if __name__ == "__main__":
    sys.exit(main())
