# -*- coding: utf-8 -*-
"""
snapshot.py — R6 (спека C:\\AIS\\AI\\Problem\\SPEC_KES_JSON_DELETIONS.md).

Зашифрованный снапшот производных JSON-каталогов (по умолчанию — кэш описаний
Katalog). Схема та же, что у json-guard/archive-legacy: AES-256-GCM, ключ в
Windows Credential Manager (служба AIS/JSON-GUARD). Открытая копия бессмысленна:
KES удаляет файлы ПО СОДЕРЖИМОМУ, поэтому только шифрование.

Снапшот делается ДО массовых операций (R6): `katalog update --full` вызывает
это скрипты автоматически (AvMonitor.RunSnapshot).

Использование:
  python snapshot.py                          # снапшот кэша descriptions
  python snapshot.py --src <каталог>          # снапшот своего каталога
  python snapshot.py --list                   # список снапшотов
  python snapshot.py --restore <enc> [--dest <каталог>] [--yes]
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

PROD = Path(os.environ.get("AIS_PROD", r"C:\AIS\AI\Prod"))
OUT_DIR = Path(os.environ.get("SNAPSHOT_DIR", PROD / "archives" / "SNAPSHOT"))
DEFAULT_SRC = PROD / "services" / "Katalog" / "data" / "descriptions"
KEYRING_SERVICE = "AIS/JSON-GUARD"
KEYRING_USER = "aes256key"
MAGIC = b"JSONGRD1"
KEEP = 10


def get_key() -> bytes:
    try:
        import keyring
        b64 = keyring.get_password(KEYRING_SERVICE, KEYRING_USER)
    except Exception:
        b64 = None
    if b64:
        return base64.b64decode(b64)
    # fallback — файл случайных байт (тот же, что у json-guard)
    kf = OUT_DIR / ".key"
    if not kf.exists():
        OUT_DIR.mkdir(parents=True, exist_ok=True)
        kf.write_bytes(os.urandom(32))
    data = kf.read_bytes()
    if len(data) >= 32:
        return data[:32]
    return hashlib.sha256(data).digest()


def encrypt(key: bytes, blob: bytes) -> bytes:
    nonce = os.urandom(12)
    return MAGIC + nonce + AESGCM(key).encrypt(nonce, blob, MAGIC)


def decrypt(key: bytes, blob: bytes) -> bytes:
    if blob[:len(MAGIC)] != MAGIC:
        raise ValueError("не похоже на снапшот json-guard (нет магии JSONGRD1)")
    n = len(MAGIC)
    return AESGCM(key).decrypt(blob[n:n + 12], blob[n + 12:], MAGIC)


def build_zip(src: Path) -> tuple[bytes, int]:
    buf = io.BytesIO()
    count = 0
    with zipfile.ZipFile(buf, "w", zipfile.ZIP_DEFLATED) as z:
        for f in sorted(src.rglob("*")):
            if f.is_file():
                z.write(f, f.relative_to(src).as_posix())
                count += 1
    return buf.getvalue(), count


def prune():
    outs = sorted(OUT_DIR.glob("snap_*.enc"))
    for old in outs[:-KEEP]:
        old.unlink(missing_ok=True)
        Path(str(old)[:-4] + ".index").unlink(missing_ok=True)


def do_snapshot(src: Path, key: bytes) -> int:
    if not src.is_dir():
        print(f"Каталог не найден: {src}")
        return 1
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    stamp = datetime.now().strftime("%Y%m%d_%H%M%S")
    zip_bytes, count = build_zip(src)
    enc = encrypt(key, zip_bytes)

    out = OUT_DIR / f"snap_{src.name}_{stamp}.enc"
    out.write_bytes(enc)
    idx = {
        "created": datetime.now().isoformat(timespec="seconds"),
        "src": str(src),
        "files": count,
        "sha256": hashlib.sha256(zip_bytes).hexdigest(),
    }
    (OUT_DIR / (out.stem + ".index")).write_text(
        json.dumps(idx, ensure_ascii=False, indent=2), encoding="utf-8")

    # R5: verify-after-write — немедленная контрольная расшифровка
    back = decrypt(key, out.read_bytes())
    ok = hashlib.sha256(back).hexdigest() == idx["sha256"]
    print(f"Снапшот: {out}")
    print(f"  файлов: {count}, байт(zip): {len(zip_bytes)}")
    print("  VERIFY " + ("OK" if ok else "FAILED"))
    prune()
    return 0 if ok else 2


def do_list(key: bytes) -> int:
    if not OUT_DIR.is_dir():
        print("Снапшотов нет.")
        return 0
    for f in sorted(OUT_DIR.glob("snap_*.enc")):
        line = ""
        ix = Path(str(f)[:-4] + ".index")
        if ix.exists():
            try:
                m = json.loads(ix.read_text(encoding="utf-8"))
                line = f"  файлов={m.get('files')}  src={m.get('src')}"
            except ValueError:
                pass
        print(f"{f.name}  ({f.stat().st_size} байт){line}")
    return 0


def do_restore(enc_path: Path, dest: Path | None, key: bytes, yes: bool) -> int:
    if not enc_path.is_file():
        print(f"Файл не найден: {enc_path}")
        return 1
    zip_bytes = decrypt(key, enc_path.read_bytes())
    with zipfile.ZipFile(io.BytesIO(zip_bytes)) as z:
        names = [n for n in z.namelist() if n != "__manifest__.json"]
        target = dest
        if target is None:
            # источник берём из .index рядом
            ix = Path(str(enc_path)[:-4] + ".index")
            if not ix.exists():
                print("Нет .index — укажите --dest явно.")
                return 1
            target = Path(json.loads(ix.read_text(encoding="utf-8"))["src"])
        if not yes:
            ans = input(f"Восстановить {len(names)} файлов в {target}? [y/N] ")
            if ans.strip().lower() not in ("y", "yes", "д", "да"):
                print("Отменено.")
                return 1
        target.mkdir(parents=True, exist_ok=True)
        for n in names:
            p = target / n
            p.parent.mkdir(parents=True, exist_ok=True)
            p.write_bytes(z.read(n))
    # R5: verify-after-write
    missing = [n for n in names if not (target / n).is_file()]
    print(f"Восстановлено: {len(names) - len(missing)}/{len(names)} в {target}")
    if missing:
        for n in missing[:10]:
            print(f"  НЕ восстановлен: {n}")
        return 2
    print("VERIFY OK")
    return 0


def main():
    ap = argparse.ArgumentParser(description="Зашифрованный снапшот JSON-каталога (R6)")
    ap.add_argument("--src", default=str(DEFAULT_SRC), help="каталог для снапшота")
    ap.add_argument("--list", action="store_true", help="список снапшотов")
    ap.add_argument("--restore", metavar="ENC", help="файл .enc для восстановления")
    ap.add_argument("--dest", help="куда восстанавливать (по умолчанию — источник из .index)")
    ap.add_argument("--yes", action="store_true", help="без подтверждения")
    args = ap.parse_args()

    key = get_key()
    if args.list:
        return do_list(key)
    if args.restore:
        return do_restore(Path(args.restore), Path(args.dest) if args.dest else None,
                          key, args.yes)
    return do_snapshot(Path(args.src), key)


if __name__ == "__main__":
    sys.exit(main())
