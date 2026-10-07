# -*- coding: utf-8 -*-
"""Диагностика и безопасная очистка осиротевших процессов MCP (AI-AGENTS, 23.09.2026).

ПРИЧИНА УТЕЧКИ. Процесс opencode-cli.exe живёт долго (наблюдалось: с 19:06) и при
переподключении GUI не завершает ранее запущенные дочерние MCP-процессы. Накапливаются
«поколения» одного и того же сервера: 23.09.2026 обнаружено 5 поколений и 87 процессов
Python. Побочный эффект — вызовы идут к старому процессу, и правки в коде MCP-сервера
не применяются (проверено: новый server.py, а ответ приходит по старому коду).

РЕЖИМЫ.
  без параметров         отчёт: поколения процессов MCP по CLI-хостам, ничего не меняет;
  --cleanup              оставляет только новейшее поколение каждого сервера;
  --yes                  обязательное подтверждение для --cleanup (без него ничего не убивается).

БЕЗОПАСНОСТЬ. Никогда не трогает av_monitor.py (наблюдатель KES, R7/R8), процессы
не-MCP, CLI-хосты, PowerShell/cmd и сам текущий процесс. Убийство выполняется
taskkill /T (вместе с дочерними процессами-парными запусками venv).

ПРИМЕРЫ.
  python mcp_process_gc.py                    отчёт
  python mcp_process_gc.py --cleanup --yes    очистить старые поколения
"""
import argparse
import datetime
import json
import subprocess
import sys

MCP_MARKERS = (
    "aiagents_mcp", "ais_catalog_mcp", "ais_objects_mcp", "opencode_mcp",
    "rules-mcp", "sybase_mcp", "ews-mcp", "atlassian-mcp", "Konflikt\\mcp_server.py",
)
NEVER_TOUCH = ("av_monitor", "powershell", "pwsh", "conhost", "cmd.exe", "mcp_process_gc")
CLI_NAMES = ("opencode-cli.exe",)


def list_processes():
    """Список процессов Windows: pid, ppid, имя, время старта, командная строка."""
    ps = ("Get-CimInstance Win32_Process | Select-Object ProcessId,ParentProcessId,Name,"
          "@{n='Start';e={$_.CreationDate.ToString('yyyy-MM-dd HH:mm:ss')}},CommandLine | "
          "ConvertTo-Json -Compress -Depth 3")
    out = subprocess.run(["powershell", "-NoLogo", "-Command", ps],
                         capture_output=True, text=True, encoding="utf-8", errors="replace")
    if out.returncode != 0:
        print("Не удалось получить список процессов:", (out.stderr or "")[:400])
        sys.exit(2)
    try:
        data = json.loads(out.stdout)
    except json.JSONDecodeError as e:
        print("Не разобран JSON списка процессов:", e)
        sys.exit(2)
    return data if isinstance(data, list) else [data]


def is_mcp(cmdline):
    if not cmdline:
        return False
    low = cmdline.lower()
    if any(n in low for n in NEVER_TOUCH):
        return False
    return any(m.lower() in low for m in MCP_MARKERS)


def identity(cmdline, name):
    """Идентификатор сервера: последний токен командной строки (путь к .py/.exe)."""
    if cmdline:
        token = cmdline.replace('"', " ").split()[-1]
        if token:
            return token.lower()
    return name.lower()


def collect():
    """Группировка: сервер -> поколения (старые -> новое)."""
    procs = list_processes()
    cli_pids = {p["ProcessId"] for p in procs if (p.get("Name") or "") in CLI_NAMES}
    groups = {}
    for p in procs:
        if p.get("ParentProcessId") not in cli_pids:
            continue                      # прямое поколение CLI — остальное не наше
        if not is_mcp(p.get("CommandLine")):
            continue
        key = identity(p.get("CommandLine"), p.get("Name"))
        groups.setdefault(key, []).append(p)
    for key in groups:
        groups[key].sort(key=lambda p: p.get("Start") or "")
    return groups, cli_pids


def report(groups):
    total, orphans = 0, 0
    print("=" * 74)
    print("Поколения процессов MCP (родитель = opencode-cli.exe)")
    print("=" * 74)
    for key in sorted(groups):
        gens = groups[key]
        newest = gens[-1]
        name = key.replace("\\", "/").rsplit("/", 1)[-1]
        print("СЕРВЕР: %-28s поколений: %d" % (name, len(gens)))
        for g in gens:
            mark = "ОСТАВИТЬ" if g is newest else "ЛИШНИЙ"
            print("    %-8s pid=%-6s старт=%s" % (mark, g["ProcessId"], g.get("Start")))
        total += len(gens)
        orphans += len(gens) - 1
    print("-" * 74)
    print("ВСЕГО MCP-процессов: %d; лишних (старые поколения): %d" % (total, orphans))
    if orphans:
        print("Очистка: python mcp_process_gc.py --cleanup --yes")
    return orphans


def cleanup(groups, confirmed):
    stale = [p for gens in groups.values() for p in gens[:-1]]
    if not stale:
        print("Лишних поколений нет — чистить нечего.")
        return 0
    if not confirmed:
        print("Найдено лишних процессов: %d. Для очистки добавьте --yes" % len(stale))
        return 1
    killed, failed = 0, 0
    for p in stale:
        pid = p["ProcessId"]
        if (p.get("Name") or "") in CLI_NAMES or any(n in (p.get("CommandLine") or "").lower()
                                                      for n in NEVER_TOUCH):
            failed += 1
            continue
        res = subprocess.run(["taskkill", "/PID", str(pid), "/F", "/T"],
                             capture_output=True, text=True, encoding="utf-8", errors="replace")
        if res.returncode == 0:
            killed += 1
            print("УБИТ pid=%s (%s, старт %s)" % (pid, (p.get("Name") or "")[:24], p.get("Start")))
        else:
            failed += 1
            print("НЕ УБИТ pid=%s: %s" % (pid, (res.stdout or res.stderr or "").strip()[:120]))
    print("-" * 74)
    print("Убито: %d, пропущено/ошибок: %d, время: %s"
          % (killed, failed, datetime.datetime.now().strftime("%H:%M:%S")))
    return 0 if failed == 0 else 1


def main():
    ap = argparse.ArgumentParser(description="Диагностика/очистка поколений процессов MCP")
    ap.add_argument("--cleanup", action="store_true", help="оставить только новейшие поколения")
    ap.add_argument("--yes", action="store_true", help="подтверждение очистки")
    args = ap.parse_args()
    groups, _ = collect()
    if not groups:
        print("MCP-процессы не найдены (возможно, OpenCode не запущен).")
        return 0
    orphans = report(groups)
    if args.cleanup:
        return cleanup(groups, args.yes)
    return 0 if orphans == 0 else 0


if __name__ == "__main__":
    sys.exit(main())
