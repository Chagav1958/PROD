# -*- coding: utf-8 -*-
"""UIA-проверка новой сборки Team (раунд «Обновить данные» + «Обновить ПО»).

1. Запуск C:\\AIS\\Tools\\N4.Rudiment.Team\\N4.Rudiment.Team.exe (локальная копия).
2. Авто-подключение по сохранённому паролю -> «Загрузка завершена».
3. Счётчик «Всего: N» в шапке (StatsText): ожидается 8586.
4. Кнопки BtnRefresh («Обновить данные») и BtnUpdateSoft («Обновить ПО») — Enabled.
5. Закрытие главного окна.
Диагностика; не входит в сборку.
"""
import os
import time
import subprocess
import comtypes
import comtypes.client

UIAutomationCore = comtypes.client.GetModule('UIAutomationCore.dll')
IUIAutomation = comtypes.client.CreateObject('{FF48DBA4-60EF-4201-AA87-54103EEF594E}', interface=UIAutomationCore.IUIAutomation)

EXE = r'C:\AIS\Tools\N4.Rudiment.Team\N4.Rudiment.Team.exe'
PROC = 'N4.Rudiment.Team'


def proc_pids(name):
    r = subprocess.run(['powershell', '-NoProfile', '-Command',
                        f'Get-Process {name} -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Id'],
                       capture_output=True, text=True)
    return [int(l.strip()) for l in r.stdout.strip().split('\n') if l.strip().isdigit()]


def get_window(pids):
    if not pids:
        return None
    root = IUIAutomation.GetRootElement()
    cond = IUIAutomation.CreatePropertyCondition(UIAutomationCore.UIA_ControlTypePropertyId,
                                                 UIAutomationCore.UIA_WindowControlTypeId)
    wins = root.FindAll(UIAutomationCore.TreeScope_Children, cond)
    for i in range(wins.Length):
        w = wins.GetElement(i)
        if w.CurrentProcessId in pids:
            return w
    return None


def find_aid(parent, aid):
    cond = IUIAutomation.CreatePropertyCondition(UIAutomationCore.UIA_AutomationIdPropertyId, aid)
    return parent.FindFirst(UIAutomationCore.TreeScope_Descendants, cond)


def get_text(el):
    try:
        return el.CurrentName or ''
    except Exception:
        return ''


def enabled(el):
    try:
        return bool(el.CurrentIsEnabled)
    except Exception:
        return None


def main():
    for p in proc_pids(PROC):
        subprocess.run(['powershell', '-NoProfile', '-Command', f'Stop-Process -Id {p} -Force -ErrorAction SilentlyContinue'],
                       capture_output=True)
    subprocess.Popen([EXE])
    win = None
    for i in range(40):
        time.sleep(2)
        win = get_window(proc_pids(PROC))
        if win is not None:
            break
    if win is None:
        print('ИТОГ: FAIL — окно не найдено')
        return

    st_el = find_aid(win, 'StatusDetails')
    stats_el = find_aid(win, 'StatsText')
    if st_el is not None and 'Загрузка завершена' in get_text(st_el):
        print(f"Статус: OK («{get_text(st_el)}»)")
    else:
        print(f"Статус: {'???' if st_el is None else f'«{get_text(st_el)}»'}")

    if stats_el is not None:
        print(f"Счётчик: «{get_text(stats_el)}»")
    else:
        print('Счётчик: НЕ НАЙДЕН')

    for aid, label in [('BtnRefresh', 'Обновить данные'), ('BtnUpdateSoft', 'Обновить ПО'),
                       ('BtnSave', 'Сохранить изменения')]:
        el = find_aid(win, aid)
        if el is None:
            print(f"Кнопка {label}: НЕ НАЙДЕНА")
        else:
            en = enabled(el)
            print(f"Кнопка {label}: Enabled={en}")

    # Для чистоты: кнопку «Обновить ПО» НЕ нажимаем (это отдельный сценарий обновления).
    try:
        wp = win.GetCurrentPattern(UIAutomationCore.UIA_WindowPatternId)
        wp.QueryInterface(UIAutomationCore.IUIAutomationWindowPattern).Close()
        print('Окно закрыто')
    except Exception as ex:
        print(f'Окно не закрылось: {ex}')


if __name__ == '__main__':
    main()