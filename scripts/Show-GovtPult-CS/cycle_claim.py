# -*- coding: utf-8 -*-
"""Принудительный запуск недельного цикла службы: занятие юнита в Konflikt.

Назначение
----------
Кнопка «ЗАПУСТИТЬ ЦИКЛ» в табе службы (Разведка / Аналитика) вызывает этот
хелпер. Хелпер объявляет (заявляет) недельный цикл службы через механизм
координации Konflikt: занимает юнит (kf_claim). Если юнита ещё нет — Konflikt
создаёт его автоматически при занятии (claim:auto), поэтому команда работает
и на «чистой» доске.

Использование
-------------
    python cycle_claim.py <unit> [--project prod] [--actor govtpult]
                                 [--ttl 120] [--json]

Примеры:
    python cycle_claim.py razvedka_weekly
    python cycle_claim.py analitika_weekly --project prod

Результат
---------
Печатает JSON: ok, unit, project, actor, registered, claim, ts.
Дополнительно дописывает строку в журнал циклов
C:\\AIS\\AI\\Service\\docs\\recon\\cycle-log.jsonl (событие "claim").

Код возврата
------------
    0 — цикл заявлен (юнит занят или продлён);
    2 — отказ координации (юнит выполнен/занят другим) либо внутренняя ошибка.
"""
from __future__ import annotations

import argparse
import datetime
import json
import os
import sys

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8")

KONFLIKT_DIR = os.environ.get("KONFLIKT_DIR", r"C:\AIS\AI\Konflikt")
RECON_DIR = os.environ.get("GOVTPULT_RECON_DIR", r"C:\AIS\AI\Service\docs\recon")
LOG_FILE = os.path.join(RECON_DIR, "cycle-log.jsonl")

DEFAULT_ACTOR = "govtpult"
DEFAULT_SCOPE = [
    r"C:\AIS\AI\Prod\scripts\Show-GovtPult-CS\**",
    r"C:\AIS\AI\Service\docs\recon\**",
]


def append_log(rec: dict) -> None:
    """Дописать событие в журнал циклов (cycle-log.jsonl). Ошибки журнала не критичны."""
    try:
        os.makedirs(RECON_DIR, exist_ok=True)
        with open(LOG_FILE, "a", encoding="utf-8") as f:
            f.write(json.dumps(rec, ensure_ascii=False) + "\n")
    except Exception:
        pass


def build_parser() -> argparse.ArgumentParser:
    p = argparse.ArgumentParser(
        prog="cycle_claim.py",
        description="Запуск недельного цикла службы: занятие юнита Konflikt (kf_claim)")
    p.add_argument("unit", help="идентификатор юнита, напр. razvedka_weekly")
    p.add_argument("--project", default="prod", help="проект доски (по умолчанию prod)")
    p.add_argument("--actor", default=DEFAULT_ACTOR,
                   help="актор координации (по умолчанию govtpult)")
    p.add_argument("--ttl", type=float, default=120.0,
                   help="TTL актора в минутах (по умолчанию 120)")
    p.add_argument("--json", action="store_true", help="только JSON (совместимость)")
    return p


def main(argv=None) -> int:
    args = build_parser().parse_args(argv)
    ts = datetime.datetime.now().strftime("%Y-%m-%d %H:%M:%S")

    if KONFLIKT_DIR not in sys.path:
        sys.path.insert(0, KONFLIKT_DIR)
    try:
        from konflikt_core import Konflikt  # noqa: E402
    except Exception as ex:  # pragma: no cover - защита от отсутствия контура
        out = {"ok": False, "unit": args.unit, "project": args.project,
               "actor": args.actor, "ts": ts,
               "error": "не удалось загрузить konflikt_core: %s" % ex}
        print(json.dumps(out, ensure_ascii=False, indent=2))
        return 2

    k = Konflikt()
    reg = k.register(args.actor, [args.project], DEFAULT_SCOPE, ttl_min=args.ttl,
                     note="GOVT-пульт: запуск недельного цикла службы")
    claim = k.claim(args.project, args.unit, args.actor)

    ok = bool(claim.get("ok"))
    out = {
        "ok": ok,
        "unit": args.unit,
        "project": args.project,
        "actor": args.actor,
        "ts": ts,
        "registered": bool(reg.get("ok")),
        "claim": claim,
    }
    append_log({
        "ts": ts,
        "unit": args.unit,
        "event": "claim",
        "actor": args.actor,
        "ok": ok,
        "status": claim.get("status") or claim.get("error") or "",
        "message": claim.get("message", ""),
    })
    print(json.dumps(out, ensure_ascii=False, indent=2))
    return 0 if ok else 2


if __name__ == "__main__":
    sys.exit(main())
