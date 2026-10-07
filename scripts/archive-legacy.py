# -*- coding: utf-8 -*-
"""
archive-legacy.py — архивация устаревших скриптов (.ps1/.pyw/.spec) в безопасном
зашифрованном виде (AES-256-GCM, тот же ключ из Windows Credential Manager, что
и json-guard). Нужно, когда антивирус атакует скрипты: старые версии убираются
с диска, но сохраняются зашифрованными для истории.

Использование: python archive-legacy.py <относительный_путь> [<путь> ...]

Источник файлов — git (HEAD), т.е. устаревший скрипт, уже удалённый с диска,
восстанавливается из репозитория и шифруется.
"""
import base64
import io
import json
import os
import subprocess
import sys
import zipfile
from datetime import datetime
from pathlib import Path

from cryptography.hazmat.primitives.ciphers.aead import AESGCM

PROD = Path(os.environ.get("LEGACY_PROD", r"C:\AIS\AI\Prod"))
OUT_DIR = Path(os.environ.get("LEGACY_DIR", PROD / "archives" / "LEGACY"))

_MAGIC = b"JSONGRD1"
_KEYRING_SERVICE = "AIS/JSON-GUARD"
_KEYRING_USER = "aes256key"


def _get_key() -> bytes:
    try:
        import keyring
        b64 = keyring.get_password(_KEYRING_SERVICE, _KEYRING_USER)
    except Exception:
        b64 = None
    if b64:
        return base64.b64decode(b64)
    raise SystemExit("Ключ не найден в Credential Manager. Сначала выполните json-guard.py backup.")


def _git_show(rel: str) -> bytes | None:
    p = subprocess.run(
        ["git", "-C", str(PROD), "show", "HEAD:" + rel.replace("\\", "/")],
        capture_output=True,
    )
    if p.returncode != 0:
        return None
    return p.stdout


def main(paths: list[str]) -> int:
    if not paths:
        print("Укажите хотя бы один относительный путь. Пример: python archive-legacy.py scripts\\Show-LLMs.ps1")
        return 1
    key = _get_key()
    stamp = datetime.now().strftime("%Y%m%d_%H%M%S")
    OUT_DIR.mkdir(parents=True, exist_ok=True)

    names: list[str] = []
    buf = io.BytesIO()
    with zipfile.ZipFile(buf, "w", zipfile.ZIP_DEFLATED) as z:
        for rel in paths:
            rel = rel.replace("\\", "/").lstrip("./")
            data = _git_show(rel)
            if data is None:
                print(f"НЕ НАЙДЕН в git HEAD: {rel}")
                continue
            z.writestr(rel, data)
            names.append(rel)

    if not names:
        print("Нечего архивировать (ни один файл не найден в git).")
        return 1

    nonce = os.urandom(12)
    ct = AESGCM(key).encrypt(nonce, buf.getvalue(), _MAGIC)
    blob = _MAGIC + nonce + ct

    out = OUT_DIR / f"legacy_{stamp}.enc"
    out.write_bytes(blob)
    idx = {"created": datetime.now().isoformat(), "files": names}
    (OUT_DIR / f"legacy_{stamp}.index").write_text(
        json.dumps(idx, ensure_ascii=False, indent=2), encoding="utf-8"
    )

    print(f"Заархивировано (ЗАШИФРОВАНО) файлов: {len(names)}")
    for n in names:
        print(f"  - {n}")
    print(f"Архив: {out}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
