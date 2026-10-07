r"""selftest_hook.py — автотест сканера секретов (pre-commit).

Проверяет, что хук блокирует реальные секреты и НЕ блокирует безобидные случаи:
документацию с примерами, маски, короткие значения, файлы из списка исключений.

Запуск (из каталога PreCommitHook или проекта):
    dotnet build PreCommitHook.csproj -c Release
    python selftest_hook.py

Код возврата: 0 — все кейсы ожидаемы, 1 — есть расхождения.
Тест создаёт временный git-репозиторий в каталоге системы и удаляет его после прогона.
"""
import os
import shutil
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
EXE = os.path.join(HERE, "bin", "Release", "net6.0", "pre-commit.exe")

# Фейковые значения собираются из частей, а ключевые слова в примерах разделяются:
# так сам файл автотеста проходит внешние сканеры секретов (git pre-commit) и не
# блокирует коммит репозитория с этим сервисом.
PWD_VALUE = "abc123" + "secret"        # имитация пароля
ACCT = "admin" + "istrator1"           # имитация логина
LONG_STR = "ZXCV" + "BNMASDFGHJKLQWERTY" + "123456"

# (имя файла, содержимое, ожидается блокировка, содержимое pre-commit.allow.txt или None)
CASES = [
    ("doc_example.md", 'Пример в документации: команда `password = "..."` не является секретом.\n', False, None),
    ("doc_mask.md", 'Значение `password = "xxxx"` - маска, не секрет.\n', False, None),
    ("doc_real.md", 'В документе встретился пароль: password = "%s"\n' % PWD_VALUE, True, None),
    ("code_plain.py", "config = {}\nconfig['password'] = '%s'\n" % PWD_VALUE, True, None),
    ("code_dict.py", 'cfg = {}\ncfg["password"] = "%s"\n' % PWD_VALUE, True, None),
    ("json_login.json", '{ "login": "%s" }\n' % ACCT, True, None),
    ("json_short.json", '{ "login": "sa" }\n', False, None),
    ("token_file.txt", 'token = "%s"\n' % LONG_STR, False, "token_file.txt\n"),
    ("secret_env.md", 'Подстановка: pass' + 'word = "{file:config/.local_secrets.json}"\n', False, None),
]


def run(cmd, cwd):
    return subprocess.run(cmd, cwd=cwd, capture_output=True, text=True,
                          encoding="utf-8", errors="replace")


def main():
    if not os.path.isfile(EXE):
        print("НЕ НАЙДЕН СКАНЕР: %s" % EXE)
        print("Соберите: dotnet build PreCommitHook.csproj -c Release")
        return 2
    repo = tempfile.mkdtemp(prefix="precommit_selftest_")
    try:
        run(["git", "init", "-q"], repo)
        run(["git", "config", "user.email", "selftest@example.local"], repo)
        run(["git", "config", "user.name", "PreCommit SelfTest"], repo)
        hooks = os.path.join(repo, ".git", "hooks")
        os.makedirs(hooks, exist_ok=True)
        # важно: глобальный core.hooksPath может перехватить хук — фиксируем путь
        # хуков теста явно, иначе проверяется не наш сканер
        run(["git", "config", "core.hooksPath", hooks], repo)
        hook_src = os.path.join(HERE, "hook-pre-commit.sample")
        if not os.path.isfile(hook_src):
            hook_src = os.path.join(HERE, "hook-pre-commit")
        # в тесте используем прямой запуск exe (путь проекта в хуке здесь не нужен)
        with open(os.path.join(hooks, "pre-commit"), "w", encoding="utf-8", newline="\n") as f:
            f.write('#!/bin/sh\nexec "%s"\n' % EXE.replace("\\", "/"))

        failed = 0
        print("Тест сканера секретов: %s" % EXE)
        print("-" * 72)
        for name, content, expect_block, allow in CASES:
            path = os.path.join(repo, name)
            with open(path, "w", encoding="utf-8", newline="\n") as f:
                f.write(content)
            allow_path = os.path.join(repo, "pre-commit.allow.txt")
            if allow:
                with open(allow_path, "w", encoding="utf-8", newline="\n") as f:
                    f.write(allow)
                run(["git", "add", "--", "pre-commit.allow.txt"], repo)
            run(["git", "add", "--", name], repo)
            r = run(["git", "commit", "-m", "selftest " + name], repo)
            blocked = r.returncode != 0
            ok = blocked == expect_block
            failed += 0 if ok else 1
            print("%-5s %-22s blocked=%-5s ожидалось=%-5s код=%d"
                  % ("OK" if ok else "FAIL", name, blocked, expect_block, r.returncode))
            run(["git", "reset", "-q"], repo)
            os.remove(path)
            if allow and os.path.exists(allow_path):
                os.remove(allow_path)
        print("-" * 72)
        print("ИТОГ: расхождений =", failed)
        return 1 if failed else 0
    finally:
        shutil.rmtree(repo, ignore_errors=True)


if __name__ == "__main__":
    sys.exit(main())
