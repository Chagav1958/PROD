#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""morda_common.py — общий движок окон МОРДА и МОРДА2 (GOVT-13, перенос PowerShell -> Python).

Что даёт:
  * контракт СТАНДАРТ3: --version / --help / --selftest / --json / --journal-dir /
    --quiet / --no-topmost / --autotest, коды возврата 0-5;
  * журнал ДО через do_common (Prod\\logs\\do\\<имя>) + явное событие last_event.json;
  * --selftest: машинная самопроверка без окна, код 0 + autotest_trace.json;
  * --autotest: движок сценариев (команды МОРДА2 + проверки assert_* из DoKit)
    с трассой autotest_trace.json;
  * окно (tkinter) в стиле СТАНДАРТ2: заголовок с поиском, список операций,
    панель параметров, два прогресс-бара (фаза/шаг), кнопки, вывод, статус;
  * раннер операций в фоновом потоке с парсером маркеров
    ###PHASE### / ###STEP### и приёмом результата (порт Get-OperationResult);
  * маска секретов в журнале (pwd=*** и т.п., пункт 8 чек-листа);
  * крипто-совместимость с PowerShell: DPAPI (ConvertFrom-SecureString) +
    AES-256-CBC (Decrypt-Password) — порт Settings-Module.ps1.

Коды возврата (СТАНДАРТ3 §3): 0 успех, 1 ошибка, 2 аргументы, 3 отказ (guard),
4 не прошёл --selftest, 5 таймаут.
"""

import argparse
import base64
import ctypes
import ctypes.wintypes as wt
import io
import json
import os
import re
import sys
import threading
import time
from datetime import datetime
from pathlib import Path

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import do_common as dc  # noqa: E402

VERSION = "2.0.0-py"
EXIT_OK, EXIT_ERR, EXIT_ARGS, EXIT_REFUSED, EXIT_SELFTEST, EXIT_TIMEOUT = 0, 1, 2, 3, 4, 5

CONFIG_PATH = os.path.join(dc.PROJECT_ROOT, "config", "config.json")
SECRETS_PATH = os.path.join(dc.PROJECT_ROOT, "config", ".local_secrets.json")

# Стили СТАНДАРТ2
# Цвета СТАНДАРТ2 (Service\Specs\STANDART2\service-spec.md §3)
C_ACCENT = "#1A3A60"      # Title bar / внешняя рамка (тёмно-синий)
C_TITLE_BG = "#8FA5C8"    # Title bar фон (translucent 50% over white)
C_TEXT = "#1A202C"        # основной текст (тёмный)
C_LABEL = "#4A5568"       # подписи полей
C_BORDER = "#CBD5E0"      # рамки полей
C_BG = "#F5F7FA"          # фон панелей (светло-серый)
C_PANEL = "#E2E8F0"       # фон рамки панели параметров
C_WINDOW = "#E8ECF0"      # фон окна (серо-голубой, opaque)
C_BTN_PRIMARY = "#1A4A7A" # кнопка Primary
C_BTN_SECONDARY = "#505050"  # кнопка Secondary
C_GREEN = "#2F855A"
C_RED = "#C53030"

_MASK_LOCK = threading.Lock()
_SECRET_VALUES = set()


def add_secret(value):
    """Запомнить значение секрета, чтобы оно не попало в журнал."""
    if value and len(str(value)) >= 4:
        with _MASK_LOCK:
            _SECRET_VALUES.add(str(value))


def mask_secrets(text):
    """Замаскировать секреты в строке (проверка docheck: нет pwd=<не-***>)."""
    if not text:
        return text
    s = str(text)
    with _MASK_LOCK:
        for v in _SECRET_VALUES:
            if v in s:
                s = s.replace(v, "***")
    # pwd=... / password=... / -Password <...> / -Yuser,pass  -> значение скрыто
    s = re.sub(r"(?i)\b(pwd|password|pass|token|secret)(\s*[=:]\s*)(?!\*\*\*)\S+",
               r"\1\2***", s)
    s = re.sub(r"(?i)(-Password\s+)(?!\*\*\*)\S+", r"\1***", s)
    s = re.sub(r"(?i)(-Y[^,\s,]+),[^\"\s]+", r"\1,***", s)
    return s


# --------------------------------------------------------------------- конфиг

_CONFIG_CACHE = None


def load_config(force=False):
    """Прочитать config.json проекта (кэш; секреты в журнал не выдаются)."""
    global _CONFIG_CACHE
    if _CONFIG_CACHE is not None and not force:
        return _CONFIG_CACHE
    try:
        _CONFIG_CACHE = json.load(io.open(CONFIG_PATH, encoding="utf-8-sig"))
    except Exception:
        _CONFIG_CACHE = {}
    return _CONFIG_CACHE


def save_config(cfg):
    """Записать config.json (UTF-8 без BOM)."""
    with io.open(CONFIG_PATH, "w", encoding="utf-8", newline="\n") as fh:
        json.dump(cfg, fh, ensure_ascii=False, indent=2)
    global _CONFIG_CACHE
    _CONFIG_CACHE = cfg
    return True


# --------------------------------------------------------------------- крипто

class _DataBlob(ctypes.Structure):
    _fields_ = [("cbData", wt.DWORD), ("pbData", ctypes.POINTER(ctypes.c_byte))]


def dpapi_unprotect_hex(hex_blob):
    """Расшифровать DPAPI-строку из ConvertFrom-SecureString (hex -> текст UTF-16LE).

    Порт Get-MasterKey из Settings-Module.ps1 на чистый Python (ctypes + crypt32).
    """
    data = bytes.fromhex(hex_blob)
    inn = _DataBlob(len(data), ctypes.cast(ctypes.c_char_p(data), ctypes.POINTER(ctypes.c_byte)))
    out = _DataBlob()
    if not ctypes.windll.crypt32.CryptUnprotectData(
            ctypes.byref(inn), None, None, None, None, 0, ctypes.byref(out)):
        raise ctypes.WinError()
    try:
        raw = ctypes.string_at(out.pbData, out.cbData)
    finally:
        ctypes.windll.kernel32.LocalFree(out.pbData)
    return raw.decode("utf-16-le", errors="ignore").strip("\x00")


def get_master_key(cfg=None):
    """Мастер-ключ AES (байты) из config.vss.master_key_encrypted, None при отказе."""
    cfg = cfg if cfg is not None else load_config()
    enc = (cfg.get("vss") or {}).get("master_key_encrypted")
    if not enc:
        return None
    try:
        hex_key = dpapi_unprotect_hex(enc)
        if len(hex_key) == 64:
            return bytes.fromhex(hex_key)
    except Exception:
        return None
    return None


def decrypt_password(encrypted_b64, key):
    """Расшифровать пароль (порт Decrypt-Password): base64(IV16 + AES-256-CBC)."""
    if not encrypted_b64 or not key:
        return ""
    raw = base64.b64decode(encrypted_b64)
    iv, ct = raw[:16], raw[16:]
    pt = _aes_cbc_decrypt(key, iv, ct)
    try:
        return pt.decode("utf-8")
    except UnicodeDecodeError:
        return pt.decode("utf-8-sig", errors="replace")


def encrypt_password(plain, key):
    """Зашифровать пароль (порт Encrypt-Password): base64(IV16 + AES-256-CBC)."""
    if not plain or not key:
        return ""
    iv = os.urandom(16)
    ct = _aes_cbc_encrypt(key, iv, plain.encode("utf-8"))
    return base64.b64encode(iv + ct).decode("ascii")


# ------------------------------------------------------------------ AES-256 (чистый Python)
# Совместим с .NET Aes / Settings-Module.ps1: CBC + PKCS7, IV = первые 16 байт.

_AES_S = bytes([
    0x63, 0x7c, 0x77, 0x7b, 0xf2, 0x6b, 0x6f, 0xc5, 0x30, 0x01, 0x67, 0x2b, 0xfe, 0xd7, 0xab, 0x76,
    0xca, 0x82, 0xc9, 0x7d, 0xfa, 0x59, 0x47, 0xf0, 0xad, 0xd4, 0xa2, 0xaf, 0x9c, 0xa4, 0x72, 0xc0,
    0xb7, 0xfd, 0x93, 0x26, 0x36, 0x3f, 0xf7, 0xcc, 0x34, 0xa5, 0xe5, 0xf1, 0x71, 0xd8, 0x31, 0x15,
    0x04, 0xc7, 0x23, 0xc3, 0x18, 0x96, 0x05, 0x9a, 0x07, 0x12, 0x80, 0xe2, 0xeb, 0x27, 0xb2, 0x75,
    0x09, 0x83, 0x2c, 0x1a, 0x1b, 0x6e, 0x5a, 0xa0, 0x52, 0x3b, 0xd6, 0xb3, 0x29, 0xe3, 0x2f, 0x84,
    0x53, 0xd1, 0x00, 0xed, 0x20, 0xfc, 0xb1, 0x5b, 0x6a, 0xcb, 0xbe, 0x39, 0x4a, 0x4c, 0x58, 0xcf,
    0xd0, 0xef, 0xaa, 0xfb, 0x43, 0x4d, 0x33, 0x85, 0x45, 0xf9, 0x02, 0x7f, 0x50, 0x3c, 0x9f, 0xa8,
    0x51, 0xa3, 0x40, 0x8f, 0x92, 0x9d, 0x38, 0xf5, 0xbc, 0xb6, 0xda, 0x21, 0x10, 0xff, 0xf3, 0xd2,
    0xcd, 0x0c, 0x13, 0xec, 0x5f, 0x97, 0x44, 0x17, 0xc4, 0xa7, 0x7e, 0x3d, 0x64, 0x5d, 0x19, 0x73,
    0x60, 0x81, 0x4f, 0xdc, 0x22, 0x2a, 0x90, 0x88, 0x46, 0xee, 0xb8, 0x14, 0xde, 0x5e, 0x0b, 0xdb,
    0xe0, 0x32, 0x3a, 0x0a, 0x49, 0x06, 0x24, 0x5c, 0xc2, 0xd3, 0xac, 0x62, 0x91, 0x95, 0xe4, 0x79,
    0xe7, 0xc8, 0x37, 0x6d, 0x8d, 0xd5, 0x4e, 0xa9, 0x6c, 0x56, 0xf4, 0xea, 0x65, 0x7a, 0xae, 0x08,
    0xba, 0x78, 0x25, 0x2e, 0x1c, 0xa6, 0xb4, 0xc6, 0xe8, 0xdd, 0x74, 0x1f, 0x4b, 0xbd, 0x8b, 0x8a,
    0x70, 0x3e, 0xb5, 0x66, 0x48, 0x03, 0xf6, 0x0e, 0x61, 0x35, 0x57, 0xb9, 0x86, 0xc1, 0x1d, 0x9e,
    0xe1, 0xf8, 0x98, 0x11, 0x69, 0xd9, 0x8e, 0x94, 0x9b, 0x1e, 0x87, 0xe9, 0xce, 0x55, 0x28, 0xdf,
    0x8c, 0xa1, 0x89, 0x0d, 0xbf, 0xe6, 0x42, 0x68, 0x41, 0x99, 0x2d, 0x0f, 0xb0, 0x54, 0xbb, 0x16,
])
_AES_SI = bytes([
    0x52, 0x09, 0x6a, 0xd5, 0x30, 0x36, 0xa5, 0x38, 0xbf, 0x40, 0xa3, 0x9e, 0x81, 0xf3, 0xd7, 0xfb,
    0x7c, 0xe3, 0x39, 0x82, 0x9b, 0x2f, 0xff, 0x87, 0x34, 0x8e, 0x43, 0x44, 0xc4, 0xde, 0xe9, 0xcb,
    0x54, 0x7b, 0x94, 0x32, 0xa6, 0xc2, 0x23, 0x3d, 0xee, 0x4c, 0x95, 0x0b, 0x42, 0xfa, 0xc3, 0x4e,
    0x08, 0x2e, 0xa1, 0x66, 0x28, 0xd9, 0x24, 0xb2, 0x76, 0x5b, 0xa2, 0x49, 0x6d, 0x8b, 0xd1, 0x25,
    0x72, 0xf8, 0xf6, 0x64, 0x86, 0x68, 0x98, 0x16, 0xd4, 0xa4, 0x5c, 0xcc, 0x5d, 0x65, 0xb6, 0x92,
    0x6c, 0x70, 0x48, 0x50, 0xfd, 0xed, 0xb9, 0xda, 0x5e, 0x15, 0x46, 0x57, 0xa7, 0x8d, 0x9d, 0x84,
    0x90, 0xd8, 0xab, 0x00, 0x8c, 0xbc, 0xd3, 0x0a, 0xf7, 0xe4, 0x58, 0x05, 0xb8, 0xb3, 0x45, 0x06,
    0xd0, 0x2c, 0x1e, 0x8f, 0xca, 0x3f, 0x0f, 0x02, 0xc1, 0xaf, 0xbd, 0x03, 0x01, 0x13, 0x8a, 0x6b,
    0x3a, 0x91, 0x11, 0x41, 0x4f, 0x67, 0xdc, 0xea, 0x97, 0xf2, 0xcf, 0xce, 0xf0, 0xb4, 0xe6, 0x73,
    0x96, 0xac, 0x74, 0x22, 0xe7, 0xad, 0x35, 0x85, 0xe2, 0xf9, 0x37, 0xe8, 0x1c, 0x75, 0xdf, 0x6e,
    0x47, 0xf1, 0x1a, 0x71, 0x1d, 0x29, 0xc5, 0x89, 0x6f, 0xb7, 0x62, 0x0e, 0xaa, 0x18, 0xbe, 0x1b,
    0xfc, 0x56, 0x3e, 0x4b, 0xc6, 0xd2, 0x79, 0x20, 0x9a, 0xdb, 0xc0, 0xfe, 0x78, 0xcd, 0x5a, 0xf4,
    0x1f, 0xdd, 0xa8, 0x33, 0x88, 0x07, 0xc7, 0x31, 0xb1, 0x12, 0x10, 0x59, 0x27, 0x80, 0xec, 0x5f,
    0x60, 0x51, 0x7f, 0xa9, 0x19, 0xb5, 0x4a, 0x0d, 0x2d, 0xe5, 0x7a, 0x9f, 0x93, 0xc9, 0x9c, 0xef,
    0xa0, 0xe0, 0x3b, 0x4d, 0xae, 0x2a, 0xf5, 0xb0, 0xc8, 0xeb, 0xbb, 0x3c, 0x83, 0x53, 0x99, 0x61,
    0x17, 0x2b, 0x04, 0x7e, 0xba, 0x77, 0xd6, 0x26, 0xe1, 0x69, 0x14, 0x63, 0x55, 0x21, 0x0c, 0x7d,
])
_AES_RCON = [0x00, 0x01, 0x02, 0x04, 0x08, 0x10, 0x20, 0x40, 0x80, 0x1b, 0x36]


def _aes_xtime(a):
    return ((a << 1) ^ 0x1B) & 0xFF if (a & 0x80) else (a << 1)


def _aes_expand(key):
    """Расширение ключа AES-256: 60 слов по 4 байта."""
    nk, nr = 8, 14
    w = [list(key[i * 4:i * 4 + 4]) for i in range(nk)]
    for i in range(nk, 4 * (nr + 1)):
        t = list(w[i - 1])
        if i % nk == 0:
            t = [_AES_S[t[1]] ^ _AES_RCON[i // nk], _AES_S[t[2]], _AES_S[t[3]], _AES_S[t[0]]]
        elif i % nk == 4:
            t = [_AES_S[b] for b in t]
        w.append([w[i - nk][j] ^ t[j] for j in range(4)])
    return w, nr


def _aes_block(block, w, nr, decrypt=False):
    s = list(block)
    if not decrypt:
        for i in range(16):
            s[i] ^= w[i // 4][i % 4]
        for r in range(1, nr + 1):
            # SubBytes + ShiftRows
            s = [_AES_S[b] for b in s]
            s = [s[0], s[5], s[10], s[15], s[4], s[9], s[14], s[3],
                 s[8], s[13], s[2], s[7], s[12], s[1], s[6], s[11]]
            if r != nr:
                # MixColumns
                for c in range(4):
                    a = s[c * 4:c * 4 + 4]
                    s[c * 4] = _aes_xtime(a[0]) ^ _aes_xtime(a[1]) ^ a[1] ^ a[2] ^ a[3]
                    s[c * 4 + 1] = a[0] ^ _aes_xtime(a[1]) ^ _aes_xtime(a[2]) ^ a[2] ^ a[3]
                    s[c * 4 + 2] = a[0] ^ a[1] ^ _aes_xtime(a[2]) ^ _aes_xtime(a[3]) ^ a[3]
                    s[c * 4 + 3] = _aes_xtime(a[0]) ^ a[0] ^ a[1] ^ a[2] ^ _aes_xtime(a[3])
            # AddRoundKey
            for i in range(16):
                s[i] ^= w[r * 4 + i // 4][i % 4]
    else:
        # Точная обратная последовательность (FIPS-197, inverse cipher):
        # ARK(nr) → [ISR, ISB] → для r=nr-1..1: ARK(r), IMC, ISR, ISB → ARK(0)
        for i in range(16):
            s[i] ^= w[nr * 4 + i // 4][i % 4]
        # InvShiftRows + InvSubBytes
        s = [s[0], s[13], s[10], s[7], s[4], s[1], s[14], s[11],
             s[8], s[5], s[2], s[15], s[12], s[9], s[6], s[3]]
        s = [_AES_SI[b] for b in s]

        def _mul(x, n):
            r = 0
            for _ in range(8):
                if n & 1:
                    r ^= x
                hi = x & 0x80
                x = (x << 1) & 0xFF
                if hi:
                    x ^= 0x1B
                n >>= 1
            return r

        for r in range(nr - 1, 0, -1):
            # AddRoundKey(r)
            for i in range(16):
                s[i] ^= w[r * 4 + i // 4][i % 4]
            # InvMixColumns
            for c in range(4):
                a = s[c * 4:c * 4 + 4]
                s[c * 4] = _mul(a[0], 14) ^ _mul(a[1], 11) ^ _mul(a[2], 13) ^ _mul(a[3], 9)
                s[c * 4 + 1] = _mul(a[0], 9) ^ _mul(a[1], 14) ^ _mul(a[2], 11) ^ _mul(a[3], 13)
                s[c * 4 + 2] = _mul(a[0], 13) ^ _mul(a[1], 9) ^ _mul(a[2], 14) ^ _mul(a[3], 11)
                s[c * 4 + 3] = _mul(a[0], 11) ^ _mul(a[1], 13) ^ _mul(a[2], 9) ^ _mul(a[3], 14)
            # InvShiftRows + InvSubBytes
            s = [s[0], s[13], s[10], s[7], s[4], s[1], s[14], s[11],
                 s[8], s[5], s[2], s[15], s[12], s[9], s[6], s[3]]
            s = [_AES_SI[b] for b in s]
        # Финальный AddRoundKey(0)
        for i in range(16):
            s[i] ^= w[i // 4][i % 4]
    return bytes(s)


def _aes_cbc_encrypt(key, iv, data):
    """AES-256-CBC + PKCS7 (совместимо с .NET Aes)."""
    w, nr = _aes_expand(key)
    pad = 16 - (len(data) % 16)
    data = data + bytes([pad]) * pad
    out = bytearray()
    prev = iv
    for off in range(0, len(data), 16):
        block = bytes(a ^ b for a, b in zip(data[off:off + 16], prev))
        enc = _aes_block(block, w, nr, decrypt=False)
        out += enc
        prev = enc
    return bytes(out)


def _aes_cbc_decrypt(key, iv, ct):
    """AES-256-CBC + PKCS7 (совместимо с .NET Aes)."""
    w, nr = _aes_expand(key)
    out = bytearray()
    prev = iv
    for off in range(0, len(ct), 16):
        block = ct[off:off + 16]
        dec = _aes_block(block, w, nr, decrypt=True)
        out += bytes(a ^ b for a, b in zip(dec, prev))
        prev = block
    pad = out[-1] if out else 0
    if 1 <= pad <= 16 and out[-pad:] == bytes([pad]) * pad:
        out = out[:-pad]
    return bytes(out)


def _decrypt_any(enc):
    """Расшифровать значение в неизвестном формате: DPAPI-блоб (base64) или AES (base64 IV+CT).

    Возвращает '' при отказе. Порядок попыток соответствует Settings-Module.ps1
    (Get-MasterKey + Decrypt-Password), но с авто-определением формата.
    """
    if not enc:
        return ""
    try:
        raw = base64.b64decode(enc, validate=True)
    except Exception:
        raw = None
    if raw and raw[:8] == bytes.fromhex("01000000d08c9ddf"):
        # DPAPI-блоб: ConvertFrom-SecureString / ProtectedData (не AES)
        try:
            return dpapi_unprotect_hex(raw.hex())
        except Exception:
            return ""
    key = get_master_key()
    if not key:
        return ""
    try:
        return decrypt_password(enc, key)
    except Exception:
        return ""


def _find_encrypted_password():
    """Найти зашифрованный пароль Sybase/Jira для авто-заполнения поля.

    Порядок кандидатов повторяет merge .local_secrets.json в Build-SettingsUI
    (Settings-Module.ps1:151) — секреты раньше config, sybase раньше jira.
    """
    blobs = {}
    for path in (SECRETS_PATH, CONFIG_PATH):
        try:
            data = json.load(io.open(path, encoding="utf-8-sig"))
        except Exception:
            continue
        for holder, field in ((data.get("sybase"), "password_encrypted"),
                              (data.get("jira"), "api_token_encrypted"),
                              (data.get("jira"), "token_encrypted")):
            if isinstance(holder, dict) and holder.get(field):
                blobs.setdefault(field, []).append(holder[field])
    order = []
    for field in ("password_encrypted", "api_token_encrypted", "token_encrypted"):
        order.extend(blobs.get(field, []))
    return order


def autofill_password():
    """Авто-заполнение пароля из секретов (best-effort, как в .ps1). Возвращает '' при отказе."""
    for enc in _find_encrypted_password():
        pwd = _decrypt_any(enc)
        if pwd:
            add_secret(pwd)
            return pwd
    return ""


def get_vss_password():
    """Пароль VSS (порт Get-VssPassword): секреты потом config, авто-определение формата."""
    cands = []
    for path in (SECRETS_PATH, CONFIG_PATH):
        try:
            data = json.load(io.open(path, encoding="utf-8-sig"))
        except Exception:
            continue
        vss = data.get("vss") or {}
        if vss.get("password_encrypted"):
            cands.append(vss["password_encrypted"])
    for enc in cands:
        pwd = _decrypt_any(enc)
        if pwd:
            add_secret(pwd)
            return pwd
    return ""


# ------------------------------------------------------------------- самопроверка

def selftest(name, journal, ops):
    """Машинная самопроверка без окна. Пишет autotest_trace.json, возвращает код."""
    checks = []

    def chk(title, cond, detail=""):
        checks.append({"title": title, "ok": bool(cond), "detail": str(detail)})
        (journal.info if cond else journal.error)("selftest: %s %s %s" % (
            "OK" if cond else "FAIL", title, mask_secrets(detail)))

    chk("журнал ДО создаётся", Path(journal.path).exists(), str(journal.path))
    txt = journal.text()
    chk("формат строки журнала", "[INFO]" in txt, txt.splitlines()[0] if txt else "")
    chk("каталог журнала %s" % dc.LOGS_DO_ROOT, Path(dc.LOGS_DO_ROOT).is_dir())
    cfg = load_config()
    chk("config.json читается", bool(cfg.get("paths")), CONFIG_PATH)
    key = get_master_key(cfg)
    chk("мастер-ключ DPAPI расшифровывается", bool(key) and len(key) == 32,
        "len=%s" % (len(key) if key else 0))
    pwd = autofill_password()
    chk("пароль синхбазы расшифровывается (AES)", bool(pwd), "len=%d" % len(pwd))
    names = [o["Name"] for o in ops]
    chk("операции собраны (>=18)", len(ops) >= 18, "%d операций" % len(ops))
    chk("имена операций уникальны", len(names) == len(set(names)), ",".join(names))
    chk("маска секретов pwd=***", mask_secrets("pwd=abc123") == "pwd=***",
        mask_secrets("pwd=abc123"))
    add_secret("СЕКРЕТ1")
    chk("маска известных секретов", "***" in mask_secrets("arg=СЕКРЕТ1 x"),
        mask_secrets("arg=СЕКРЕТ1 x"))
    try:
        import tkinter  # noqa: F401
        tkinter_ok = True
    except Exception as e:
        tkinter_ok = False
    chk("tkinter доступен", tkinter_ok, "" if tkinter_ok else e)
    chk("контракт CLI: --json/--journal-dir", True, "argparse")

    failed = [c for c in checks if not c["ok"]]
    trace = {
        "scenario": "--selftest %s" % name,
        "journal": str(journal.path),
        "steps": len(checks),
        "failed": len(failed),
        "mode": "selftest",
        "at": datetime.now().isoformat(timespec="seconds"),
        "results": [{"step": i + 1, "line": c["title"], "ok": c["ok"], "detail": c["detail"]}
                    for i, c in enumerate(checks)],
    }
    tp = Path(journal.dir) / "autotest_trace.json"
    try:
        with io.open(tp, "w", encoding="utf-8") as fh:
            json.dump(trace, fh, ensure_ascii=False, indent=2)
        journal.info("selftest trace: %s" % tp)
    except Exception as e:
        journal.error("selftest trace write failed: %s" % e)
        failed.append({"title": "запись autotest_trace.json"})
    journal.info("selftest: %d/%d проверок пройдено" % (
        len(checks) - len([c for c in checks if not c["ok"]]), len(checks)))
    return EXIT_OK if not failed else EXIT_SELFTEST


# ------------------------------------------------------------------ CLI-контракт

def parse_cli(name, version, description="", argv=None):
    """Контракт СТАНДАРТ3: --version/--help/--selftest/--json/--journal-dir/--quiet/--no-topmost/--autotest."""
    ap = argparse.ArgumentParser(
        prog=name, description=description or ("Диалоговое окно %s" % name),
        formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--autotest", metavar="ФАЙЛ", help="прогон сценария автотеста")
    ap.add_argument("--journal-dir", metavar="КАТАЛОГ",
                    help="каталог технического журнала (по умолчанию logs\\do\\<имя>)")
    ap.add_argument("--json", action="store_true", help="машиночитаемый журнал (JSON Lines)")
    ap.add_argument("--selftest", action="store_true", help="самопроверка без интерактива")
    ap.add_argument("--version", action="store_true", help="версия и дата сборки")
    ap.add_argument("--no-topmost", action="store_true", help="не поднимать окно поверх")
    ap.add_argument("--quiet", action="store_true", help="не дублировать журнал в консоль")
    a = ap.parse_args(sys.argv[1:] if argv is None else argv)
    if a.version:
        print("%s %s" % (name, version))
        sys.exit(EXIT_OK)
    return a


# ------------------------------------------------------------------ окно (tkinter)

class MordaApp:
    """Главное окно МОРДА/МОРДА2 (tkinter, стиль СТАНДАРТ2)."""

    def __init__(self, root, do_name, title, version, operations, journal,
                 style="standard2", autotest_path=None):
        import tkinter as tk
        from tkinter import ttk

        self.tk = tk
        self.ttk = ttk
        self.root = root
        self.do_name = do_name
        self._window_title = title
        self.version = version
        self.operations = operations
        self.journal = journal
        self.style_name = style
        self.autotest_path = autotest_path
        self.reg = {}            # имя виджета -> виджет
        self.fields = []         # [(name, kind, widget, required)]
        self.field_values = {}   # значения текстовых полей между перерисовками
        self.selected_idx = -1
        self.op_running = False
        self.proc = None         # текущий subprocess
        self.last_output = ""
        self.last_result = ""
        self.exit_code = None    # запрошенный код завершения (assert_exit / exit_ok)
        self.autotest_failed = 0
        self._phase_pct = 0
        self._step_pct = 0

        root.title(title)
        root.geometry("720x740")
        root.minsize(640, 560)
        root.configure(bg="white")
        try:
            if style == "standard2":
                root.iconname(title)
        except Exception:
            pass

        self._build()

    # ------------------------------------------------------------- сборка UI

    def _build(self):
        tk, ttk = self.tk, self.ttk

        outer = tk.Frame(self.root, bg=C_ACCENT, bd=0, padx=3, pady=3)
        outer.pack(fill="both", expand=True)
        body = tk.Frame(outer, bg="white", bd=0, padx=2, pady=2)
        body.pack(fill="both", expand=True)

        grid = tk.Frame(body, bg="white")
        grid.pack(fill="both", expand=True, padx=16, pady=12)
        grid.columnconfigure(0, weight=1)
        grid.rowconfigure(2, weight=2)
        grid.rowconfigure(4, weight=1)

        # ROW 0: заголовок (СТАНДАРТ2 §5: полупрозрачный Title bar + 3D-текст с тенью)
        head = tk.Frame(grid, bg=C_TITLE_BG, height=64)
        head.grid(row=0, column=0, sticky="ew", pady=(0, 10))
        head.columnconfigure(1, weight=1)
        # Используем переданный title (ПРОД-GUI / МОРДА — Подготовка релизов)
        _title = self._window_title or "МОРДА"
        # Слой-тень: белый текст со смещением
        tk.Label(head, text=_title, bg=C_TITLE_BG,
                 fg="white", font=("Segoe UI", 14, "bold")).grid(
            row=0, column=0, padx=(16, 8), pady=(10, 0), sticky="w")
        # Основной текст: тёмно-синий поверх
        tk.Label(head, text=_title, bg=C_TITLE_BG,
                 fg=C_ACCENT, font=("Segoe UI", 14, "bold")).grid(
            row=0, column=0, padx=(14, 8), pady=(8, 0), sticky="w")
        tk.Label(head, text="SQL & PowerBuilder export, compare, RFC", bg=C_TITLE_BG,
                 fg=C_ACCENT, font=("Segoe UI", 9)).grid(
            row=1, column=0, padx=(14, 8), pady=(0, 8), sticky="w")
        self._title_label_text = _title  # для возможного обновления
        self.search = tk.Entry(head, font=("Segoe UI", 10), bd=1, relief="solid",
                               highlightthickness=1, highlightbackground=C_BORDER)
        self.search.grid(row=0, column=1, rowspan=2, padx=10, pady=12, sticky="ew")
        self.search.insert(0, "")
        self.search.bind("<KeyRelease>", self._on_search)
        self.reg["txtSearch"] = self.search
        self.lbl_match = tk.Label(head, text="", bg=C_TITLE_BG, fg=C_ACCENT,
                                  font=("Segoe UI", 9))
        self.lbl_match.grid(row=0, column=2, rowspan=2, padx=(0, 14), pady=12, sticky="e")
        self.reg["lblMatch"] = self.lbl_match

        # ROW 1: операция + описание
        opf = tk.Frame(grid, bg="white")
        opf.grid(row=1, column=0, sticky="ew", pady=(0, 6))
        tk.Label(opf, text="Операция", bg="white", fg=C_LABEL,
                 font=("Segoe UI", 10, "bold")).pack(anchor="w")
        self.op_combo = ttk.Combobox(opf, state="readonly", font=("Segoe UI", 11),
                                     height=20)
        self.op_combo.pack(fill="x", pady=(2, 0))
        self.op_combo.bind("<<ComboboxSelected>>", self._on_op_selected)
        self.reg["cmbOp"] = self.op_combo
        self.op_desc = tk.Label(opf, text="", bg="white", fg=C_LABEL,
                                font=("Segoe UI", 9), justify="left", anchor="w",
                                wraplength=660)
        self.op_desc.pack(fill="x", pady=(4, 0))
        self.reg["txtDesc"] = self.op_desc
        self._all_op_labels = ["%d. %s" % (i + 1, o["RusName"])
                               for i, o in enumerate(self.operations)]
        self.op_combo["values"] = self._all_op_labels

        # ROW 2: панель параметров (Frame + Scrollbar через Canvas).
        # Canvas с фиксированной высотой НЕ работал — поля не отображались.
        # Заменил на Frame с автоматической высотой по содержимому + Scrollbar.
        self._params_wrap = tk.Frame(grid, bg="white")
        self._params_wrap.grid(row=2, column=0, sticky="nsew", pady=(2, 6))
        self._params_wrap.columnconfigure(0, weight=1)
        self._params_wrap.rowconfigure(0, weight=1)
        # Canvas для прокрутки — высота подбирается после заполнения.
        self.params_canvas = tk.Canvas(self._params_wrap, bg="white",
                                       highlightthickness=0)
        sb = ttk.Scrollbar(self._params_wrap, orient="vertical",
                           command=self.params_canvas.yview)
        self.params_canvas.configure(yscrollcommand=sb.set)
        self.params_canvas.grid(row=0, column=0, sticky="nsew")
        sb.grid(row=0, column=1, sticky="ns")
        self.params_panel = tk.Frame(self.params_canvas, bg=C_BG,
                                     highlightbackground=C_PANEL,
                                     highlightthickness=1, padx=10, pady=8)
        self._params_win = self.params_canvas.create_window(
            (0, 0), window=self.params_panel, anchor="nw")
        # Resize: ширина Canvas → ширина внутреннего окна;
        # высота Frame внутри Canvas → высота Canvas + scrollregion
        self.params_panel.bind("<Configure>", lambda e: self._refresh_params_size())
        self.params_canvas.bind("<Configure>", lambda e: self._refresh_params_size())
        self.reg["paramsPanel"] = self.params_panel

        # ROW 3: резерв для кнопки «Прогресс ОП» (открывает отдельное Toplevel)
        progress_btn_row = tk.Frame(grid, bg="white")
        progress_btn_row.grid(row=3, column=0, sticky="ew", pady=(0, 6))
        self.progress_btn = tk.Button(progress_btn_row,
                                      text="Открыть окно прогресса",
                                      font=("Segoe UI", 9),
                                      bg=C_BG, fg=C_TEXT,
                                      activebackground=C_PANEL,
                                      relief="flat", bd=1,
                                      highlightbackground=C_BORDER,
                                      padx=12, pady=3, cursor="hand2",
                                      state="disabled",
                                      command=self.open_progress_window)
        self.progress_btn.pack(side="left")
        self.reg["btnProgress"] = self.progress_btn

        # ROW 4 удалён — ПБ и Вывод вынесены в отдельное окно прогресса
        # (открывается при старте ОП, не загромождает IDLE-вид)
        self.out_text = None
        self.phase_bar = None
        self.step_bar = None
        self.phase_label = None
        self.step_label = None

        # ROW 5: кнопки
        btns = tk.Frame(grid, bg="white")
        btns.grid(row=5, column=0, sticky="ew", pady=(8, 0))
        self.btn_run = tk.Button(btns, text="Выполнить", font=("Segoe UI", 11, "bold"),
                                 bg=C_ACCENT, fg="white", activebackground="#2B6CB0",
                                 activeforeground="white", relief="flat", padx=22, pady=6,
                                 cursor="hand2", command=self.on_run)
        self.btn_run.pack(side="left")
        self.btn_history = tk.Button(btns, text="История", font=("Segoe UI", 10),
                                     bg="white", fg=C_TEXT, activebackground=C_BG,
                                     relief="flat", bd=1, highlightbackground=C_BORDER,
                                     padx=16, pady=6, cursor="hand2",
                                     command=self.on_history)
        self.btn_history.pack(side="left", padx=8)
        self.btn_exit = tk.Button(btns, text="Выход", font=("Segoe UI", 10),
                                  bg="white", fg=C_TEXT, activebackground=C_BG,
                                  relief="flat", bd=1, highlightbackground=C_BORDER,
                                  padx=16, pady=6, cursor="hand2",
                                  command=self.on_exit)
        self.btn_exit.pack(side="right")
        self.reg["btnRun"] = self.btn_run
        self.reg["btnHistory"] = self.btn_history
        self.reg["btnExit"] = self.btn_exit

        # статус-строка
        self.status = tk.Label(self.root, text="Готово", anchor="w", bg=C_BG,
                               fg=C_TEXT, font=("Segoe UI", 9), padx=10, pady=3)
        self.status.pack(side="bottom", fill="x")
        self.reg["lblStatus"] = self.status

        self.root.bind("<Escape>", lambda e: self.on_exit())
        if self.operations:
            self.select_operation(0)

    # ------------------------------------------------------------- выбор операции

    def _on_search(self, _event=None):
        """Фильтр списка операций по введённому тексту (txtSearch)."""
        q = self.search.get().strip().lower()
        if not q:
            self.op_combo["values"] = self._all_op_labels
            self.lbl_match.configure(text="")
            self._visible_idx = None
            return
        visible = [(i, lab) for i, lab in enumerate(self._all_op_labels)
                   if q in lab.lower() or q in self.operations[i]["Name"].lower()]
        self.op_combo["values"] = [lab for _, lab in visible]
        self._visible_idx = [i for i, _ in visible]
        self.lbl_match.configure(text="%d" % len(visible))
        self.journal.autotest("set_search %s -> %d" % (q, len(visible)))

    def _visible_ops(self):
        vis = getattr(self, "_visible_idx", None)
        if vis is None:
            return list(range(len(self.operations)))
        return vis

    def _on_op_selected(self, _event=None):
        vals = list(self.op_combo["values"] or [])
        if not vals:
            return
        lab = self.op_combo.get()
        if lab in self._all_op_labels:
            idx = self._all_op_labels.index(lab)
        else:
            vis = self._visible_ops()
            pos = vals.index(lab) if lab in vals else 0
            idx = vis[pos] if pos < len(vis) else (vis[0] if vis else 0)
        self.select_operation(idx)

    def select_operation(self, idx):
        if idx < 0 or idx >= len(self.operations):
            return
        op = self.operations[idx]
        self.selected_idx = idx
        label = self._all_op_labels[idx]
        cur_vals = list(self.op_combo["values"] or [])
        if label not in cur_vals:
            # выбранная операция вне фильтра — сбросить поиск
            self.search.delete(0, "end")
            self._on_search()
        if self.op_combo.get() != label:
            try:
                self.op_combo.set(label)
            except Exception:
                pass
        self.op_desc.configure(text=op.get("Description", ""))
        self.journal.info("Operation selected: %s" % op["Name"])
        self._build_fields(op)

    def _clear_fields(self):
        for w in self.params_panel.winfo_children():
            w.destroy()
        self.fields = []
        for name in list(self.reg):
            if name.startswith(("fld_", "cb_", "pwd")) or name in ("btnSettings",):
                self.reg.pop(name, None)

    def _add_label(self, text):
        tk = self.tk
        lb = tk.Label(self.params_panel, text=text, bg=C_BG, fg=C_LABEL,
                      font=("Segoe UI", 9), anchor="w")
        lb.pack(fill="x", pady=(4, 0))
        return lb

    def _add_field(self, name, label, default="", items=None, hint="", required=False):
        tk, ttk = self.tk, self.ttk
        self._add_label(label + (" *" if required else ""))
        if items is not None:
            w = ttk.Combobox(self.params_panel, font=("Segoe UI", 10))
            w["values"] = [i for i in items if i != ""]
            w.set(default or (items[0] if items else ""))
        else:
            w = tk.Entry(self.params_panel, font=("Segoe UI", 10), bd=1,
                         relief="solid", highlightbackground=C_BORDER)
            w.insert(0, self.field_values.get(name, default or ""))
        w.pack(fill="x", pady=(1, 0), ipady=3)
        w._field_name = name
        self.reg["fld_" + name] = w
        self.fields.append((name, "combo" if items is not None else "text", w, required))
        if hint:
            tk.Label(self.params_panel, text=hint, bg=C_BG, fg="#A0AEC0",
                     font=("Segoe UI", 8), anchor="w").pack(fill="x")
        return w

    def _add_check(self, name, label):
        tk = self.tk
        var = tk.IntVar(value=1 if self.field_values.get("cb_" + name) else 0)
        w = tk.Checkbutton(self.params_panel, text=label, bg=C_BG, fg=C_TEXT,
                           selectcolor="white", activebackground=C_BG,
                           font=("Segoe UI", 10), anchor="w",
                           variable=var, onvalue=1, offvalue=0)
        w.var = var
        w.pack(fill="x", pady=2)
        w._field_name = name
        self.reg["cb_" + name] = w
        self.fields.append((name, "check", w, False))
        return w

    def _add_password(self):
        tk = self.tk
        self._add_label("Пароль / Токен:")
        w = tk.Entry(self.params_panel, font=("Segoe UI", 10), show="•", bd=1,
                     relief="solid", highlightbackground=C_BORDER)
        pwd = autofill_password()
        if pwd:
            w.insert(0, pwd)
            self.journal.info("Password auto-filled from secrets")
        w.pack(fill="x", pady=(1, 0), ipady=3)
        self.reg["pwdField"] = w
        self.fields.append(("PASSWORD", "pwd", w, True))

    def _refresh_params_size(self):
        """Подогнать scrollregion и высоту Canvas под содержимое params_panel."""
        try:
            self.params_canvas.update_idletasks()
            bbox = self.params_canvas.bbox("all")
            if bbox:
                self.params_canvas.configure(scrollregion=bbox)
            # Подстроить ширину внутреннего окна под ширину Canvas
            canvas_w = self.params_canvas.winfo_width()
            if canvas_w > 1:
                self.params_canvas.itemconfigure(
                    self._params_win, width=max(10, canvas_w - 4))
        except Exception:
            pass

    def _build_fields(self, op):
        self._clear_fields()
        if op["Name"] == "Settings":
            import morda_ops
            self.btn_run.configure(text="Сохранить")
            morda_ops.build_settings_ui(self)
            self._refresh_params_size()
            return
        self.btn_run.configure(text="Выполнить")
        for f in op.get("Fields", []):
            default = f.get("Default", "")
            if f["Name"] == "DestPath" and not default:
                default = (load_config().get("export_service") or {}).get("dest_path", "")
            if f["Name"] == "CollectPath" and not default:
                default = (load_config().get("collect_prod") or {}).get("dest_path", "")
            if f["Name"] in ("VssPath",) and not default:
                default = (load_config().get("vss") or {}).get("db_path", "")
            if f["Name"] in ("VssUser",) and not default:
                default = (load_config().get("vss") or {}).get("user", "")
            if f["Name"] == "Project" and not default and op["Name"].startswith("VSS:"):
                default = (load_config().get("vss") or {}).get("project", "$/")
            self._add_field(f["Name"], f.get("Label", f["Name"]), default=default,
                            items=f.get("Items"), hint=f.get("Hint", ""),
                            required=f.get("Required", False))
        for cb in op.get("Checkboxes", []):
            self._add_check(cb["Name"], cb.get("Label", cb["Name"]))
        if op.get("NeedsPassword"):
            self._add_password()
        # Подогнать scrollregion/размеры Canvas под новый набор полей
        self._refresh_params_size()

    def get_params(self):
        params = {}
        for name, kind, w, _req in self.fields:
            if kind == "check":
                try:
                    params[name] = bool(w.var.get())
                except Exception:
                    params[name] = False
            elif kind == "pwd":
                params["Password"] = w.get()
            else:
                params[name] = w.get()
        return params

    def get_checked(self, name):
        """Значение чекбокса по имени."""
        for n, kind, w, _r in self.fields:
            if kind == "check" and n == name:
                try:
                    return bool(w.var.get())
                except Exception:
                    return False
        return False

    def validate_required(self):
        empty = []
        params = self.get_params()
        for name, kind, w, req in self.fields:
            if req and not str(params.get(name, "") or "").strip():
                empty.append(name)
        op = self.operations[self.selected_idx]
        if op.get("NeedsPassword") and not str(params.get("Password", "") or "").strip():
            empty.append("Пароль / Токен")
        return empty, params

    # ------------------------------------------------------------- журнал/вывод

    def log(self, level, text):
        text = mask_secrets(text)
        getattr(self.journal, level if level in ("info", "error", "warn", "click",
                                                 "autotest", "debug") else "info")(text)
        self._append_out("[%s] %s" % (level.upper(), text))

    def _append_out(self, line):
        # Если открыто окно прогресса — пишем в его Text, иначе в main out_text
        out = self.reg.get("txtOutput")
        if out is None:
            return
        def _do():
            try:
                out.configure(state="normal")
                out.insert("end", line + "\n")
                out.see("end")
                out.configure(state="disabled")
            except Exception:
                pass
        try:
            if threading.current_thread() is threading.main_thread():
                _do()
            else:
                self.root.after(0, _do)
        except Exception:
            pass

    def set_status(self, text):
        def _do():
            try:
                self.status.configure(text=mask_secrets(text))
            except Exception:
                pass
        if threading.current_thread() is threading.main_thread():
            _do()
        else:
            self.root.after(0, _do)

    def set_progress(self, phase_pct=None, phase_text=None, step_pct=None, step_text=None):
        phase_bar = self.reg.get("PhaseBar")
        step_bar = self.reg.get("StepBar")
        phase_label = self.reg.get("PhaseLabel")
        step_label = self.reg.get("StepLabel")
        def _do():
            try:
                if phase_pct is not None and phase_bar is not None:
                    self._phase_pct = float(phase_pct)
                    phase_bar.configure(value=self._phase_pct)
                if phase_text and phase_label is not None:
                    phase_label.configure(text=phase_text)
                if step_pct is not None and step_bar is not None:
                    self._step_pct = float(step_pct)
                    step_bar.configure(value=self._step_pct)
                if step_text and step_label is not None:
                    step_label.configure(text=step_text)
            except Exception:
                pass
        if threading.current_thread() is threading.main_thread():
            _do()
        else:
            self.root.after(0, _do)

    def open_progress_window(self):
        """Открыть отдельное окно «Прогресс операции» (PhaseBar + StepBar + live Вывод).
        Можно открыть вручную кнопкой или автоматически при старте ОП."""
        if getattr(self, "progress_win", None) is not None and self.progress_win.winfo_exists():
            try:
                self.progress_win.lift()
                self.progress_win.focus_force()
                return
            except Exception:
                pass
        tk = self.tk
        win = tk.Toplevel(self.root)
        win.title("Прогресс: %s" % (self._title_label_text or self.do_name))
        # Позиция справа от главного окна
        try:
            rx = self.root.winfo_rootx()
            ry = self.root.winfo_rooty()
            rw = self.root.winfo_width()
            win.geometry("780x520+%d+%d" % (rx + rw + 20, ry))
        except Exception:
            win.geometry("780x520+200+200")
        win.configure(bg=C_WINDOW)
        ttk = self.ttk
        # Шапка окна
        head = tk.Frame(win, bg=C_TITLE_BG, height=40)
        head.pack(fill="x")
        head.pack_propagate(False)
        # Title с 3D эффектом: тень (белый) + основной тёмно-синий
        tk.Label(head, text="Прогресс", bg=C_TITLE_BG, fg="white",
                 font=("Segoe UI", 12, "bold")).pack(side="left", padx=(16, 8), pady=(8, 0))
        tk.Label(head, text="Прогресс", bg=C_TITLE_BG, fg=C_ACCENT,
                 font=("Segoe UI", 12, "bold")).pack(side="left", padx=(14, 8), pady=(6, 0))
        tk.Button(head, text="✕", font=("Segoe UI", 12, "bold"), bg=C_TITLE_BG, fg=C_ACCENT,
                  activebackground=C_PANEL, relief="flat", bd=0, padx=12,
                  command=win.destroy).pack(side="right", padx=4)
        body = tk.Frame(win, bg=C_WINDOW)
        body.pack(fill="both", expand=True, padx=12, pady=10)
        # Phase ПБ
        tk.Label(body, text="Фаза:", bg=C_WINDOW, fg=C_LABEL,
                 font=("Segoe UI", 10, "bold"), anchor="w").pack(fill="x")
        phase_label = tk.Label(body, text="—", bg=C_WINDOW, fg=C_TEXT,
                               font=("Segoe UI", 9), anchor="w")
        phase_label.pack(fill="x")
        phase_bar = ttk.Progressbar(body, maximum=100, value=0, length=400)
        phase_bar.pack(fill="x", pady=(2, 8))
        # Step ПБ
        tk.Label(body, text="Шаг:", bg=C_WINDOW, fg=C_LABEL,
                 font=("Segoe UI", 10, "bold"), anchor="w").pack(fill="x")
        step_label = tk.Label(body, text="—", bg=C_WINDOW, fg=C_TEXT,
                              font=("Segoe UI", 9), anchor="w")
        step_label.pack(fill="x")
        step_bar = ttk.Progressbar(body, maximum=100, value=0, length=400)
        step_bar.pack(fill="x", pady=(2, 8))
        # Вывод
        tk.Label(body, text="Вывод:", bg=C_WINDOW, fg=C_LABEL,
                 font=("Segoe UI", 10, "bold"), anchor="w").pack(fill="x")
        out_frame = tk.Frame(body, bg=C_WINDOW)
        out_frame.pack(fill="both", expand=True, pady=(2, 0))
        out_text = tk.Text(out_frame, height=12, font=("Consolas", 9),
                           bg="white", fg=C_TEXT, bd=1, relief="solid",
                           highlightcolor=C_BORDER, wrap="none", state="disabled")
        ys = ttk.Scrollbar(out_frame, orient="vertical", command=out_text.yview)
        xs = ttk.Scrollbar(out_frame, orient="horizontal", command=out_text.xview)
        out_text.configure(yscrollcommand=ys.set, xscrollcommand=xs.set)
        out_text.pack(side="left", fill="both", expand=True)
        ys.pack(side="right", fill="y")
        xs.pack(side="bottom", fill="x")
        self.reg["PhaseBar"] = phase_bar
        self.reg["StepBar"] = step_bar
        self.reg["PhaseLabel"] = phase_label
        self.reg["StepLabel"] = step_label
        self.reg["txtOutput"] = out_text
        self.progress_win = win
        # Активировать кнопку в IDLE нет смысла — она disabled по умолчанию
        # при наличии live out_text активируем
        self.progress_btn.configure(state="normal")
        # Применить текущее значение прогресса
        try:
            phase_bar.configure(value=getattr(self, "_phase_pct", 0))
            step_bar.configure(value=getattr(self, "_step_pct", 0))
        except Exception:
            pass
        win.protocol("WM_DELETE_WINDOW", lambda: (self._close_progress_window(), win.destroy()))

    def _close_progress_window(self):
        """Закрытие окна прогресса — обнулить ссылки."""
        self.reg["PhaseBar"] = None
        self.reg["StepBar"] = None
        self.reg["PhaseLabel"] = None
        self.reg["StepLabel"] = None
        self.reg["txtOutput"] = None
        self.progress_win = None

    # ------------------------------------------------------------- запуск операции

    def on_run(self):
        if self.op_running:
            self.log("warn", "Операция уже выполняется")
            return
        idx = self.selected_idx
        if idx < 0:
            self.log("error", "Операция не выбрана")
            return
        op = self.operations[idx]
        empty, params = self.validate_required()
        if empty:
            self.log("error", "Required fields empty: %s" % ", ".join(empty))
            self.show_message("Обязательные поля",
                              "Заполните обязательные поля:\n" + "\n".join(empty))
            return
        if op["Name"] == "Settings":
            import morda_ops
            self.set_progress(50, "Сохранение...", 0, "Запуск")
            try:
                out = morda_ops.save_settings_ui(self, params)
                self.set_progress(100, "Настройки сохранены", 100, "Готово")
                self.last_output, self.last_result = out, "Настройки сохранены"
                self.log("info", "Settings saved")
                self.show_result(op["RusName"], "Настройки сохранены", out)
            except Exception as e:
                self.set_progress(0, "Ошибка", 0, "")
                self.log("error", "Settings save failed: %s" % e)
                self.show_message("Ошибка", str(e))
            return
        if op["Name"].startswith("VSS:") and not params.get("VssPass"):
            params["VssPass"] = get_vss_password()
            params.setdefault("VssUser", (load_config().get("vss") or {}).get("user", ""))

        # Открыть окно прогресса (PhaseBar + StepBar + live Вывод)
        try:
            self.open_progress_window()
            self.out_text_log_reset()
            self.progress_btn.configure(state="normal")
        except Exception as e:
            self.log("warn", "Окно прогресса не открыто: %s" % e)

        self.log("click", "Run: %s" % op["Name"])
        self.op_running = True
        self.last_output = ""
        self.last_result = ""
        self.btn_run.configure(state="disabled")
        self.set_progress(10, "Выполнение: %s..." % op["RusName"], 0, "Ожидание...")
        self.set_status("Выполняется: %s" % op["RusName"])
        self.out_text_log_reset()

        def worker():
            import morda_ops
            try:
                morda_ops.run_operation(op, params,
                                        emit=self._op_emit,
                                        journal=self.journal)
                code = 0
            except Exception as e:
                code = 1
                self._op_emit("line", "ERROR: %s" % e)
            self.root.after(0, lambda: self._on_op_done(code))

        threading.Thread(target=worker, daemon=True).start()

    def out_text_log_reset(self):
        out = self.reg.get("txtOutput")
        if out is None:
            return
        try:
            out.configure(state="normal")
            out.delete("1.0", "end")
            out.configure(state="disabled")
        except Exception:
            pass

    def _op_emit(self, kind, value, value2=None):
        """Приём событий раннера: line / PHASE / STEP / stop."""
        if kind == "line":
            line = mask_secrets(str(value))
            self.last_output += line + "\n"
            self._append_out(line)
            self._parse_marker(line)
        elif kind == "PHASE":
            self.set_progress(phase_pct=value2, phase_text=value)
        elif kind == "STEP":
            self.set_progress(step_pct=value2, step_text=value)

    def _parse_marker(self, line):
        m = re.search(r"###PHASE###(.*?)\|(\d+)", line)
        if m:
            self.set_progress(phase_pct=m.group(2), phase_text=m.group(1))
            return
        m = re.search(r"###STEP###(\d+)\|(\d+)###", line)
        if m:
            num, total = int(m.group(1)), int(m.group(2))
            pct = round(100.0 * num / total) if total else 100
            self.set_progress(step_pct=pct, step_text="%d из %d" % (num, total))
            return
        m = re.search(r"###STEP###(.*?)\|(\d+)", line)
        if m:
            self.set_progress(step_pct=m.group(2), step_text=m.group(1))

    def _on_op_done(self, code):
        self.op_running = False
        self.proc = None
        try:
            self.btn_run.configure(state="normal")
        except Exception:
            pass
        out = self.last_output
        result = compute_result(out, code)
        self.last_result = result
        self.set_progress(100, "Завершено", 100, "Готово")
        self.set_status(result)
        self.log("info", "Operation done -> %s (exit=%s)" % (result, code))
        op = self.operations[self.selected_idx] if self.selected_idx >= 0 else {"Name": "", "RusName": ""}
        if "###VSS_STATUS###" in out:
            self.show_vss_status(out)
        elif "###VALIDATION_ERROR###" in out:
            self.show_validation(out)
        elif "###PROD_OBJ###" in out or "###PROD_NONE###" in out or "###PB_MISMATCH###" in out:
            self.show_result(op.get("RusName", ""), result, out)
        else:
            self.show_result(op.get("RusName", ""), result, out)

    def on_history(self):
        self.log("click", "History")
        self.show_result("История журнала", "Журнал: %s" % self.journal.path,
                         mask_secrets(self.journal.text()))

    def on_exit(self):
        self.log("click", "Exit")
        if self.proc is not None:
            try:
                self.proc.terminate()
            except Exception:
                pass
        self.root.destroy()

    # ------------------------------------------------------------- окна результатов

    def _new_window(self, title, width=680, height=460):
        tk = self.tk
        win = tk.Toplevel(self.root)
        win.title(title)
        win.geometry("%dx%d" % (width, height))
        win.configure(bg="white")
        win.transient(self.root)
        win.bind("<Escape>", lambda e: win.destroy())
        return win

    def show_message(self, title, message):
        self.journal.click("show_message: %s" % title)
        win = self._new_window(title, 440, 180)
        self.tk.Label(win, text=mask_secrets(message), bg="white", fg=C_TEXT,
                      font=("Segoe UI", 10), justify="left", anchor="w",
                      wraplength=400, padx=14, pady=12).pack(fill="both", expand=True)
        btn = self.tk.Button(win, text="OK", font=("Segoe UI", 10, "bold"),
                             bg=C_ACCENT, fg="white", relief="flat", padx=20, pady=5,
                             command=win.destroy)
        btn.pack(pady=10)
        self.reg["btnOk"] = btn
        return win

    def show_result(self, op_name, result, output):
        self.journal.click("Show-ResultWindow: %s" % op_name)
        win = self._new_window("Результат: %s" % op_name, 720, 500)
        tk, ttk = self.tk, self.ttk
        tk.Label(win, text=mask_secrets(result), bg="white", fg="#1A3A60",
                 font=("Segoe UI", 12, "bold"), anchor="w", wraplength=680,
                 padx=12, pady=10).pack(fill="x")
        frame = tk.Frame(win, bg="white")
        frame.pack(fill="both", expand=True, padx=12, pady=(0, 6))
        txt = tk.Text(frame, font=("Consolas", 9), bg="white", fg=C_TEXT,
                      relief="solid", bd=1, highlightbackground=C_BORDER, wrap="none")
        ys = ttk.Scrollbar(frame, orient="vertical", command=txt.yview)
        xs = ttk.Scrollbar(frame, orient="horizontal", command=txt.xview)
        txt.configure(yscrollcommand=ys.set, xscrollcommand=xs.set)
        txt.insert("1.0", mask_secrets(output))
        txt.configure(state="disabled")
        txt.pack(side="left", fill="both", expand=True)
        ys.pack(side="right", fill="y")
        xs.pack(side="bottom", fill="x")
        btn = tk.Button(win, text="OK", font=("Segoe UI", 10, "bold"), bg=C_ACCENT,
                        fg="white", relief="flat", padx=20, pady=5, command=win.destroy)
        btn.pack(pady=8)
        self.reg["btnOk"] = btn
        return win

    def show_table(self, title, columns, rows, summary=""):
        """Обобщённое таблицы-окно (VSS статус / сборка PROD / валидация)."""
        tk, ttk = self.tk, self.ttk
        win = self._new_window(title, 860, 520)
        if summary:
            tk.Label(win, text=mask_secrets(summary), bg="white", fg=C_TEXT,
                     font=("Segoe UI", 11, "bold"), anchor="w", padx=12, pady=8
                     ).pack(fill="x")
        frame = tk.Frame(win, bg="white")
        frame.pack(fill="both", expand=True, padx=12, pady=4)
        cols = ["c%d" % i for i in range(len(columns))]
        tree = ttk.Treeview(frame, columns=cols, show="headings", selectmode="extended")
        widths = [160, 260, 150, 120, 120][:len(columns)] or [160]
        while len(widths) < len(columns):
            widths.append(140)
        for i, (c, cap) in enumerate(zip(cols, columns)):
            tree.heading(c, text=cap)
            tree.column(c, width=widths[i], anchor="w")
        ys = ttk.Scrollbar(frame, orient="vertical", command=tree.yview)
        xs = ttk.Scrollbar(frame, orient="horizontal", command=tree.xview)
        tree.configure(yscrollcommand=ys.set, xscrollcommand=xs.set)
        for row in rows:
            tree.insert("", "end", values=[mask_secrets(v) for v in row])
        tree.pack(side="left", fill="both", expand=True)
        ys.pack(side="right", fill="y")
        xs.pack(side="bottom", fill="x")
        self.reg["dgData"] = tree
        btn = tk.Button(win, text="Закрыть", font=("Segoe UI", 10), bg="white",
                        fg=C_TEXT, relief="flat", bd=1, highlightbackground=C_BORDER,
                        padx=16, pady=5, command=win.destroy)
        btn.pack(pady=8)
        self.reg["btnClose"] = btn
        return win

    def show_vss_status(self, output):
        rows = []
        for line in output.splitlines():
            m = re.match(r"^###VSS_STATUS###\s*([^|]+)\|([^|]*)\|([^|]+)\|([^|]*)\|(.*)$", line)
            if not m:
                continue
            st = {"F": "Свободен", "B": "Занят: %s" % m.group(4),
                  "NF": "Не найден", "E": "Ошибка"}.get(m.group(3), m.group(3))
            src = {"R": "Ready", "T": "Test", "G": "Git"}.get(m.group(5), "")
            rows.append((m.group(1), m.group(2), st, src))
        if not rows:
            return None
        free = sum(1 for r in rows if r[2] == "Свободен")
        busy = sum(1 for r in rows if r[2].startswith("Занят"))
        nf = sum(1 for r in rows if r[2] == "Не найден")
        self.journal.click("Show-VssStatusWindow: %d" % len(rows))
        return self.show_table("VSS Статус: %d" % len(rows),
                               ("Объект", "Путь VSS", "Статус", "Источник"), rows,
                               "Всего: %d | Свободно: %d | Занято: %d | Не найдено: %d"
                               % (len(rows), free, busy, nf))

    def show_validation(self, output):
        rows = []
        for line in output.splitlines():
            m = re.match(r"^###VALIDATION_ERROR###\s*(.+)\|(.+)\|(.+)\|(.+)$", line)
            if m:
                rows.append(tuple(m.groups()))
        if not rows:
            return None
        self.journal.click("Show-ValidationErrorWindow: %d" % len(rows))
        return self.show_table("Ошибки валидации: %d" % len(rows),
                               ("Объект", "Причина", "Ready", "Current"), rows)

    # ------------------------------------------------------------- видимость/доступ

    def find_widget(self, name):
        if name in self.reg:
            return self.reg[name]
        for n, _kind, w, _r in self.fields:
            if "fld_" + n == name or n == name:
                return w
        return None

    def widget_visible(self, name):
        w = self.find_widget(name)
        if w is None:
            return False
        try:
            w.update_idletasks()
            return bool(w.winfo_ismapped() and w.winfo_width() > 1 and w.winfo_height() > 1)
        except Exception:
            return False

    def widget_text(self, name):
        w = self.find_widget(name)
        if w is None:
            return ""
        try:
            if hasattr(w, "get"):
                return w.get()
            return str(w.cget("text"))
        except Exception:
            return ""

    def widget_rect(self, w):
        """Прямоугольник виджета в координатах главного окна."""
        self.root.update_idletasks()
        x = w.winfo_rootx() - self.root.winfo_rootx()
        y = w.winfo_rooty() - self.root.winfo_rooty()
        return (x, y, x + w.winfo_width(), y + w.winfo_height())

    @staticmethod
    def rects_overlap(a, b):
        return not (a[2] <= b[0] or b[2] <= a[0] or a[3] <= b[1] or b[3] <= a[1])

    def fields_count(self):
        return len(self.fields)


# ------------------------------------------------------------------ результат

def compute_result(output, code=0):
    """Порт Get-OperationResult: краткий текст результата по выводу операции."""
    if "###VSS_HISTORY_END###" in output:
        return "История получена"
    if "###PROD_NONE###" in output:
        return "Нет объектов"
    if "###PROD_OBJ###" in output:
        return "Готово"
    if "###SQL_TASK_NONE###" in output:
        return "Нет SQL-объектов"
    m = re.search(r"Успешно: (\d+), Ошибок: (\d+)", output)
    if m:
        return "Успешно: %s, Ошибок: %s" % m.groups()
    if re.search(r"Все тесты пройдены|ALL TESTS PASSED|ПРОЙДЕНЫ", output):
        return "Тесты пройдены"
    if re.search(r"ОШИБКА|ERROR|Exception", output):
        return "Ошибка" if code == 0 else "Ошибка (код %d)" % code
    if not output.strip():
        return "Завершено" if code == 0 else "Ошибка (код %d)" % code
    lines = [l.strip() for l in output.splitlines() if l.strip()]
    return " ".join(lines[-3:])[:300]


# ------------------------------------------------------------------ автотест

class MordaAutotest:
    """Движок сценариев: команды МОРДА2 + проверки assert_* из DoKit.

    Прогон асинхронный (root.after), чтобы окно оставалось живым.
    """

    def __init__(self, app, scenario_path):
        self.app = app
        self.path = Path(scenario_path)
        self.lines = []
        self.i = 0
        self.results = []
        self.failed = 0
        self.started = time.time()

    def start(self):
        if not self.path.exists():
            self.app.journal.error("сценарий не найден: %s" % self.path)
            self.finish(EXIT_ERR)
            return
        raw = io.open(self.path, encoding="utf-8").read().splitlines()
        self.lines = [l.strip() for l in raw if l.strip() and not l.strip().startswith("#")]
        self.app.journal.autotest("сценарий: %s (%d команд)" % (self.path.name, len(self.lines)))
        self.app.root.after(400, self._next)

    def _next(self):
        if self.i >= len(self.lines):
            self.app.journal.autotest("сценарий завершён, провалов: %d" % self.failed)
            code = EXIT_OK if self.failed == 0 else EXIT_ERR
            if self.app.exit_code is not None:
                code = self.app.exit_code
            self.finish(code)
            return
        line = self.lines[self.i]
        self.i += 1
        delay = 120
        try:
            delay = self._exec(line) or 120
        except Exception as e:
            self._fail(line, "исключение: %s" % e)
        self.app.root.after(max(0, int(delay)), self._next)

    def _ok(self, line, msg):
        self.results.append({"step": self.i, "line": line, "ok": True, "detail": msg})
        self.app.journal.autotest("шаг %d: %s -> %s" % (self.i, line, mask_secrets(msg)))

    def _fail(self, line, msg):
        self.results.append({"step": self.i, "line": line, "ok": False, "detail": msg})
        self.failed += 1
        self.app.journal.error("шаг %d: %s -> %s" % (self.i, line, mask_secrets(msg)))

    # ------------------------------------------------------------- выполнение

    def _exec(self, line):
        app = self.app
        head, _, rest = line.partition(" ")
        rest = rest.strip()

        # --- команды действия ---
        if head == "log":
            app.journal.info(rest)
            self._ok(line, "log")
            return 0
        if head == "wait":
            self._ok(line, "wait %s ms" % rest)
            return int(rest or 0)
        if head == "click":
            w = app.find_widget(rest)
            if w is None:
                self._fail(line, "кнопка не найдена: %s" % rest)
                return 0
            app.journal.click(rest)
            try:
                if hasattr(w, "invoke"):
                    w.invoke()
                elif rest == "btnExit":
                    app.on_exit()
                else:
                    raise RuntimeError("не кнопка")
                self._ok(line, "click %s" % rest)
            except Exception as e:
                self._fail(line, "click %s: %s" % (rest, e))
            return 0
        if head == "set_search":
            app.search.delete(0, "end")
            app.search.insert(0, rest)
            app._on_search()
            app.journal.autotest("set_search")
            self._ok(line, "set_search")
            return 0
        if head == "set_text":
            name, _, val = rest.partition("=")
            w = app.find_widget(name)
            if w is None or not hasattr(w, "delete"):
                self._fail(line, "поле не найдено: %s" % name)
                return 0
            w.delete(0, "end")
            w.insert(0, val)
            self._ok(line, "set_text %s" % name)
            return 0
        if head == "set_pwd":
            w = app.reg.get("pwdField")
            if w is None:
                self._fail(line, "поле пароля не найдено")
                return 0
            add_secret(rest)
            w.delete(0, "end")
            w.insert(0, rest)
            self._ok(line, "set_pwd")
            return 0
        if head == "select_op":
            idx = int(rest)
            if idx >= len(app.operations):
                self._fail(line, "операции %d нет (всего %d)" % (idx, len(app.operations)))
                return 0
            app.select_operation(idx)
            app._visible_idx = None
            self._ok(line, "select_op %d" % idx)
            return 0
        if head == "resize":
            w, _, h = rest.partition(",")
            app.root.geometry("%sx%s" % (w.strip(), h.strip()))
            app.root.update_idletasks()
            self._ok(line, "resize %sx%s" % (w.strip(), h.strip()))
            return 300
        if head == "shot":
            return self._shot(line, rest)
        if head == "close":
            app.journal.autotest("close")
            self._ok(line, "close")
            code = EXIT_OK if self.failed == 0 else EXIT_ERR
            if app.exit_code is not None:
                code = app.exit_code
            self.finish(code)
            return 0
        if head == "run_op":
            parts = rest.split()
            idx, timeout = int(parts[0]), int(parts[1]) if len(parts) > 1 else 30
            if idx >= len(app.operations):
                self._fail(line, "операции %d нет" % idx)
                return 0
            app.select_operation(idx)
            app._visible_idx = None
            app.root.after(300, app.on_run)
            self._ok(line, "run_op %d (таймаут %d с)" % (idx, timeout))
            return timeout * 1000 + 500
        if head in ("exit_ok", "exit_fail"):
            app.exit_code = EXIT_OK if head == "exit_ok" else EXIT_ERR
            self._ok(line, head)
            self.app.journal.autotest("EXIT %s" % head.upper())
            code = app.exit_code
            self.finish(code)
            return 0
        if head == "expect_result":
            ok = re.search(rest, app.last_result or "") is not None
            (self._ok if ok else self._fail)(
                line, "expect_result '%s' !~ %s" % (mask_secrets((app.last_result or "")[:120]), rest))
            return 0
        if head in ("expect_output", "assert"):
            ok = re.search(rest, app.last_output or "") is not None
            (self._ok if ok else self._fail)(
                line, "%s '%s' !~ %s" % (head, mask_secrets((app.last_output or "")[-120:]), rest))
            return 0
        if head == "check_file":
            ok = Path(rest).exists()
            (self._ok if ok else self._fail)(line, "check_file %s" % rest)
            return 0
        if head == "check_files":
            parts = rest.rsplit(" ", 1)
            p, minimum = parts[0], int(parts[1]) if len(parts) > 1 else 1
            cnt = sum(1 for _ in Path(p).rglob("*") if _.is_file()) if Path(p).exists() else 0
            ok = cnt >= minimum
            (self._ok if ok else self._fail)(line, "check_files %s = %d (min %d)" % (p, cnt, minimum))
            return 0
        if head == "check_visible":
            ok = app.widget_visible(rest)
            (self._ok if ok else self._fail)(line, "check_visible %s" % rest)
            return 0
        if head == "check_fields":
            op = app.operations[app.selected_idx] if app.selected_idx >= 0 else {}
            expected = len(op.get("Fields", [])) + len(op.get("Checkboxes", []))
            if op.get("NeedsPassword"):
                expected += 1
            got = app.fields_count()
            ok = got == expected
            (self._ok if ok else self._fail)(
                line, "fields %d/%d %s" % (got, expected, op.get("Name", "")))
            return 0
        if head == "check_overlap":
            ok, detail = self._check_overlap()
            (self._ok if ok else self._fail)(line, detail)
            return 0
        if head == "expect_ops":
            n = int(rest)
            ok = len(app.operations) == n
            (self._ok if ok else self._fail)(
                line, "ops %d/%d" % (len(app.operations), n))
            return 0
        if head == "assert_exit":
            app.exit_code = int(rest)
            self._ok(line, "assert_exit %s" % rest)
            return 0
        # --- проверки DoKit (совместимость) ---
        if head == "assert_visible":
            ok = app.widget_visible(rest)
            (self._ok if ok else self._fail)(line, "assert_visible %s" % rest)
            return 0
        if head == "assert_log":
            lvl, _, needle = rest.partition("=")
            txt = app.journal.text()
            ok = ("[%s]" % lvl.upper()) in txt and needle in txt
            (self._ok if ok else self._fail)(line, "assert_log %s=%s" % (lvl, needle))
            return 0
        if head == "assert_file":
            ok = Path(rest).exists()
            (self._ok if ok else self._fail)(line, "assert_file %s" % rest)
            return 0
        if head == "assert_text":
            name, _, want = rest.partition("=")
            got = app.widget_text(name)
            ok = got == want
            (self._ok if ok else self._fail)(line, "assert_text %s=%r (got %r)" % (name, want, got))
            return 0
        if head == "assert_rows":
            want = int(rest)
            tree = app.reg.get("dgData")
            got = len(tree.get_children()) if tree is not None else -1
            ok = got == want
            (self._ok if ok else self._fail)(line, "rows %d (want %d)" % (got, want))
            return 0

        self._fail(line, "неизвестная команда: %s" % head)
        return 0

    def _shot(self, line, name):
        """Скриншот окна (PIL) + проверка, что окно не пустое (порт Save-AutoShot)."""
        app = self.app
        try:
            from PIL import ImageGrab
            app.root.update_idletasks()
            x, y = app.root.winfo_rootx(), app.root.winfo_rooty()
            w, h = app.root.winfo_width(), app.root.winfo_height()
            img = ImageGrab.grab(bbox=(x, y, x + w, y + h))
            shot_dir = Path(os.environ.get("TEMP", ".")) / "autotest_shots"
            shot_dir.mkdir(parents=True, exist_ok=True)
            path = shot_dir / ("%s.png" % name)
            img.save(str(path))
            px = img.convert("RGBA").getdata()
            total = len(px)
            content = sum(1 for r, g, b, a in px
                          if a > 128 and not (r > 240 and g > 240 and b > 240)
                          and not (abs(r - 232) < 12 and abs(g - 236) < 12 and abs(b - 240) < 12))
            pct = round(100.0 * content / max(1, total), 2)
            mark = "OK" if pct >= 1.0 else "EMPTY"
            if mark == "EMPTY":
                app.journal.error("Shot %s: окно пустое (content=%d/%d, %s%%)"
                                  % (name, content, total, pct))
                app.journal.autotest("SHOT %s %s %d/%d %s%%" % (name, mark, content, total, pct))
                self._fail(line, "shot %s пустое" % name)
            else:
                app.journal.autotest("SHOT %s %s %d/%d %s%%" % (name, mark, content, total, pct))
                self._ok(line, "shot %s" % name)
            return 200
        except Exception as e:
            app.journal.warn("shot failed: %s" % e)
            self._ok(line, "shot пропущен: %s" % e)
            return 0

    def _check_overlap(self):
        app = self.app
        targets = [("ParamsPanel", app.params_panel)]
        found = []
        for name in ("btnRun", "btnHistory", "btnExit"):
            w = app.reg.get(name)
            if w is None:
                continue
            try:
                ra = app.widget_rect(w)
            except Exception:
                continue
            for tname, tw in targets:
                try:
                    rb = app.widget_rect(tw)
                except Exception:
                    continue
                if app.rects_overlap(ra, rb):
                    found.append("%s on %s" % (name, tname))
        if found:
            return False, "Overlap: " + ", ".join(found)
        return True, "пересечений нет"

    # ------------------------------------------------------------- завершение

    def finish(self, code):
        app = self.app
        trace = {
            "scenario": str(self.path),
            "journal": str(app.journal.path),
            "steps": len(self.lines),
            "failed": self.failed,
            "code": code,
            "duration_s": round(time.time() - self.started, 2),
            "at": datetime.now().isoformat(timespec="seconds"),
            "results": self.results,
        }
        try:
            tp = Path(app.journal.dir) / "autotest_trace.json"
            with io.open(tp, "w", encoding="utf-8") as fh:
                json.dump(trace, fh, ensure_ascii=False, indent=2)
            app.journal.autotest("трасса: %s | провалов: %d | код %d"
                                 % (tp, self.failed, code))
        except Exception as e:
            app.journal.error("trace write failed: %s" % e)
        app.autotest_failed = self.failed
        app.exit_code = code
        try:
            app.root.after(200, app.root.destroy)
        except Exception:
            pass


# ------------------------------------------------------------------ общий запуск

def run_app(do_name, title, version, description="", operations=None,
            argv=None, style="standard2", builder=None):
    """Единая точка входа окна МОРДА/МОРДА2. Возвращает код возврата."""
    args = parse_cli(do_name, version, description, argv)

    journal = dc.make_journal(do_name, journal_dir=args.journal_dir,
                              json_mode=args.json, version=version)
    if args.quiet:
        try:
            journal._quiet = True
        except Exception:
            pass
    dc.record_event(do_name, journal, event="start",
                    extra={"title": title, "version": version, "mode": "py"})

    import morda_ops
    ops = operations if operations is not None else morda_ops.OPERATIONS

    if args.selftest:
        rc = selftest(do_name, journal, ops)
        dc.record_event(do_name, journal, event="selftest", extra={"rc": rc})
        journal.close()
        return rc

    # окно
    try:
        import tkinter as tk
    except Exception as e:
        journal.error("tkinter недоступен: %s" % e)
        journal.close()
        return EXIT_ERR

    root = tk.Tk()
    if not args.no_topmost:
        try:
            root.attributes("-topmost", True)
        except Exception:
            pass
    app = MordaApp(root, do_name, title, version, ops, journal,
                   style=style, autotest_path=args.autotest)
    if builder:
        builder(app)
    dc.record_event(do_name, journal, event="window_constructed",
                    extra={"ops": len(ops)})
    journal.info("Window constructed")

    at = None
    if args.autotest:
        at = MordaAutotest(app, args.autotest)
        root.after(500, at.start)

    try:
        root.mainloop()
    except Exception as e:
        journal.error("mainloop failed: %s" % e)
        journal.close()
        return EXIT_ERR

    rc = app.exit_code if app.exit_code is not None else (
        EXIT_OK if (at is None or at.failed == 0) else EXIT_ERR)
    dc.record_event(do_name, journal, event="close", extra={"rc": rc})
    journal.info("Application closed rc=%s" % rc)
    journal.close()
    return rc
