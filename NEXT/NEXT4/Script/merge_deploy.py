# merge_deploy.py — Э6 AS-1892: инъекция [CONFLUENCE] в рабочие param.ini
# и раскладка нового дистрибутива N4.Rudiment.Team в 4 папки.
# Запуск: python C:\AIS\AI\Prod\NEXT\NEXT4\Script\merge_deploy.py
#
# ВАЖНО (Bug 30.09.2026, exe не стартовал): для WPF single-file ОБЯЗАТЕЛЕН флаг
#   dotnet publish ... -p:PublishSingleFile=true -p:IncludeNativeLibrariesForSelfExtract=true
# Без него нативные WPF-библиотеки (wpfgfx_cor3.dll, PresentationNative_cor3.dll,
# D3DCompiler_47_cor3.dll, PenImc_cor3.dll, vcruntime140_cor3.dll) остаются ОТДЕЛЬНЫМИ
# файлами рядом с exe, и раскладка одного exe без них = молчаливый отказ запуска.
# Не использовать -p:IncludeAllContentForSelfExtract=true — он встраивает и
# appsettings.json, который программа читает с диска рядом с exe.
import io, os, shutil, sys

SRC = r'C:\AIS\AI\Prod\NEXT\NEXT4\Script\N4.Rudiment.Team\publish'
DOC = r'C:\AIS\AI\Prod\NEXT\NEXT4\Describe\INSTRUCTION.md'
TARGETS = [
    r'\\servdev\Software\AI\AS-1892',
    r'Z:\AI\AS-1892',
    r'C:\AIS\Tools\N4.Rudiment.Team',
    r'C:\AIS\AI\Prod\NEXT\NEXT4\Script\N4.Rudiment.Team\publish',  # эталон
]
FILES = ['N4.Rudiment.Team.exe', 'N4.Rudiment.Team.pdb', 'appsettings.json', 'INSTRUCTION.md']
CONF_SECTION = "\n[CONFLUENCE]\n" \
    "; Сервис wiki (вкладка «🛰 Wiki», задача AS-1892): страница «Таблицы для системы AIS».\n" \
    "; Url — адрес wiki без /rest/...; PageId — id страницы Confluence; User — логин API (Basic auth).\n" \
    "; Пароль НЕ хранится здесь: читается из %USERPROFILE%\\.ais-secrets\\opencode\\confluence_password.txt (вне git).\n" \
    "Url=https://wiki.renins.com\nPageId=985143066\nUser=\n"


def ensure_confluence(path):
    if not os.path.exists(path):
        return 'нет файла'
    text = io.open(path, encoding='utf-8').read()
    if '[CONFLUENCE]' in text:
        return 'уже есть'
    with io.open(path, 'w', encoding='utf-8', newline='\n') as f:
        f.write(text.rstrip('\n') + '\n' + CONF_SECTION)
    return 'секция добавлена'


def main():
    # 1) .md по правилу — UTF-8 с BOM
    with io.open(DOC, encoding='utf-8-sig', newline='\n') as f:
        pass  # не существует ещё? нет — читаем обычным способом ниже
    doc = io.open(DOC, encoding='utf-8').read()
    with io.open(DOC, 'w', encoding='utf-8-sig', newline='\n') as f:
        f.write(doc)
    print('BOM добавлен к INSTRUCTION.md')

    # 2) инъекция [CONFLUENCE] в param.ini
    for t in TARGETS:
        p = os.path.join(t, 'param.ini')
        print('param.ini ' + t + ': ' + ensure_confluence(p))

    # 3) копирование комплекта
    for t in TARGETS:
        if not os.path.isdir(t):
            print('НЕТ ПАПКИ: ' + t)
            continue
        for fn in FILES:
            s = os.path.join(SRC, fn) if fn != 'INSTRUCTION.md' else DOC
            if not os.path.exists(s):
                print('  нет источника: ' + s)
                continue
            try:
                shutil.copy2(s, os.path.join(t, fn))
            except Exception as ex:
                print('  ОШИБКА копирования ' + fn + ' в ' + t + ': ' + str(ex))
        print('скопировано в ' + t)
    return 0


if __name__ == '__main__':
    sys.exit(main())