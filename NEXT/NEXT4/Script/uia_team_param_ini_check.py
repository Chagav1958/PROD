# -*- coding: utf-8 -*-
"""Проверка сервиса param.ini в N4.Rudiment.Team.

1. Запуск программы, ожидание загрузки данных.
2. Закрытие окна -> проверка, что место работы записано в param.ini (секции WORKPLACE*).
3. Правка param.ini: MainTab=3 ("Версионные копии"), VerSearchText=ParamINI-TEST.
4. Повторный запуск -> проверка, что место работы восстановлено ИЗ ФАЙЛА
   (выбрана вкладка 3, поле поиска содержит ParamINI-TEST).
5. Возврат param.ini к эталонному виду (дата обновления сохраняется).

Диагностика; не входит в сборку.
"""
import os
import re
import subprocess
import time

import comtypes
import comtypes.client

UIAutomationCore = comtypes.client.GetModule('UIAutomationCore.dll')
IUIAutomation = comtypes.client.CreateObject(
    '{FF48DBA4-60EF-4201-AA87-54103EEF594E}', interface=UIAutomationCore.IUIAutomation)

EXE = r'C:\AIS\Tools\N4.Rudiment.Team\N4.Rudiment.Team.exe'
INI = r'C:\AIS\Tools\N4.Rudiment.Team\param.ini'
PROC = 'N4.Rudiment.Team'


# ---------------- UIA ----------------
def pids(name):
    r = subprocess.run(['powershell', '-NoProfile', '-Command',
                        f'Get-Process {name} -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Id'],
                       capture_output=True, text=True)
    return [int(x.strip()) for x in r.stdout.strip().split('\n') if x.strip().isdigit()]


def kill_procs():
    for p in pids(PROC):
        subprocess.run(['powershell', '-NoProfile', '-Command',
                        f'Stop-Process -Id {p} -Force -ErrorAction SilentlyContinue'], capture_output=True)
    time.sleep(1.5)


def get_window():
    ids = pids(PROC)
    if not ids:
        return None
    root = IUIAutomation.GetRootElement()
    cond = IUIAutomation.CreatePropertyCondition(UIAutomationCore.UIA_ControlTypePropertyId,
                                                 UIAutomationCore.UIA_WindowControlTypeId)
    wins = root.FindAll(UIAutomationCore.TreeScope_Children, cond)
    for i in range(wins.Length):
        w = wins.GetElement(i)
        if w.CurrentProcessId in ids:
            return w
    return None


def find_aid(parent, aid):
    cond = IUIAutomation.CreatePropertyCondition(UIAutomationCore.UIA_AutomationIdPropertyId, aid)
    return parent.FindFirst(UIAutomationCore.TreeScope_Descendants, cond)


def text_of(el):
    try:
        return el.CurrentName or ''
    except Exception:
        return ''


def selected_tab_index(win):
    """Индекс выбранной вкладки главного TabControl (порядок в дереве UIA)."""
    tabs = find_aid(win, 'MainTabControl')
    if tabs is None:
        return None
    cond = IUIAutomation.CreatePropertyCondition(UIAutomationCore.UIA_ControlTypePropertyId,
                                                 UIAutomationCore.UIA_TabItemControlTypeId)
    items = tabs.FindAll(UIAutomationCore.TreeScope_Children, cond)
    for i in range(items.Length):
        el = items.GetElement(i)
        try:
            pat = el.GetCurrentPattern(UIAutomationCore.UIA_SelectionItemPatternId)
            if pat.QueryInterface(UIAutomationCore.IUIAutomationSelectionItemPattern).CurrentIsSelected:
                return i
        except Exception:
            pass
    return None


def box_value(win, aid):
    el = find_aid(win, aid)
    if el is None:
        return None
    try:
        pat = el.GetCurrentPattern(UIAutomationCore.UIA_ValuePatternId)
        return pat.QueryInterface(UIAutomationCore.IUIAutomationValuePattern).CurrentValue
    except Exception:
        return None


def close_window(win):
    try:
        pat = win.GetCurrentPattern(UIAutomationCore.UIA_WindowPatternId)
        pat.QueryInterface(UIAutomationCore.IUIAutomationWindowPattern).Close()
    except Exception:
        pass
    for _ in range(20):
        if not pids(PROC):
            return True
        time.sleep(0.5)
    return False


def launch_and_wait():
    subprocess.Popen([EXE], cwd=os.path.dirname(EXE))
    win = None
    for _ in range(45):
        time.sleep(2)
        win = get_window()
        if win is None:
            continue
        st = find_aid(win, 'StatusDetails')
        if st is not None and 'Загрузка завершена' in text_of(st):
            return win
    return win


# ---------------- param.ini ----------------
def read_ini(path):
    sections, cur = {}, None
    with open(path, encoding='utf-8-sig') as f:
        for raw in f:
            line = raw.strip()
            if not line or line.startswith(';') or line.startswith('#'):
                continue
            m = re.match(r'^\[(.+)\]$', line)
            if m:
                cur = m.group(1).strip()
                sections[cur] = {}
                continue
            if cur and '=' in line:
                k, v = line.split('=', 1)
                sections[cur][k.strip()] = v.strip()
    return sections


def write_ini(path, sections):
    order = ['VERSION', 'UPDATE', 'WORKPLACE', 'WORKPLACE_ALL', 'WORKPLACE_CONF',
             'WORKPLACE_UNCONF', 'WORKPLACE_VER', 'WORKPLACE_GRID']
    with open(path, 'w', encoding='utf-8', newline='\r\n') as f:
        for name in order:
            if name not in sections:
                continue
            f.write(f'[{name}]\n')
            for k, v in sections[name].items():
                f.write(f'{k}={v}\n')
            f.write('\n')


def main():
    failures = []

    # --- Шаг 1-2: запуск, закрытие, проверка записи ---
    print('== 1. Запуск программы и загрузка данных ==')
    kill_procs()
    win = launch_and_wait()
    if win is None:
        print('ИТОГ: FAIL - окно/данные не получены')
        return
    stats = find_aid(win, 'StatsText')
    print(f'   счётчик: {text_of(stats) if stats else "нет"}')
    print(f'   вкладка при запуске: {selected_tab_index(win)}')

    print('== 2. Закрытие окна -> запись места работы в param.ini ==')
    close_window(win)
    time.sleep(1.5)
    if not os.path.exists(INI):
        print('ИТОГ: FAIL - param.ini не создан')
        return
    ini = read_ini(INI)
    wp = ini.get('WORKPLACE', {})
    print(f"   [WORKPLACE] Date={wp.get('Date', '')!r} MainTab={wp.get('MainTab', '')!r}")
    print(f"   [WORKPLACE_GRID] SortMember={ini.get('WORKPLACE_GRID', {}).get('SortMember', '')!r}")
    if not wp.get('Date'):
        failures.append('в [WORKPLACE] не записана дата сохранения')
    if 'MainTab' not in wp:
        failures.append('в [WORKPLACE] нет параметра MainTab')
    if 'WORKPLACE_ALL' not in ini or 'WORKPLACE_UNCONF' not in ini:
        failures.append('нет секций WORKPLACE_ALL / WORKPLACE_UNCONF')

    # --- Шаг 3: правим param.ini (эмулируем «другое место работы») ---
    print('== 3. Правка param.ini: MainTab=3, VerSearchText=ParamINI-TEST ==')
    ini.setdefault('WORKPLACE', {})['Date'] = time.strftime('%Y-%m-%d %H:%M:%S')
    ini['WORKPLACE']['MainTab'] = '3'
    ini.setdefault('WORKPLACE_VER', {})['Date'] = time.strftime('%Y-%m-%d %H:%M:%S')
    ini['WORKPLACE_VER']['SearchText'] = 'ParamINI-TEST'
    write_ini(INI, ini)

    # --- Шаг 4: запуск -> восстановление из файла ---
    print('== 4. Повторный запуск: восстановление места работы из param.ini ==')
    win = launch_and_wait()
    if win is None:
        failures.append('повторный запуск: окно/данные не получены')
    else:
        idx = selected_tab_index(win)
        val = box_value(win, 'VerSearchBox')
        st = find_aid(win, 'StatusDetails')
        print(f'   вкладка после запуска: {idx} (ожидается 3)')
        print(f'   поле поиска «Версионные копии»: {val!r} (ожидается "ParamINI-TEST")')
        print(f'   статус: {text_of(st) if st else ""}')
        if idx != 3:
            failures.append(f'вкладка не восстановлена (получено {idx}, ожидалось 3)')
        if val != 'ParamINI-TEST':
            failures.append(f'поиск не восстановлен (получено {val!r})')
        if st is not None and 'восстановлено из param.ini' not in text_of(st):
            failures.append('в статусе нет отметки о восстановлении из param.ini')
        close_window(win)

    # --- Шаг 5: возврат файла к эталону (сохраняем дату обновления) ---
    print('== 5. Возврат param.ini к эталону (дата версии сохраняется) ==')
    ini = read_ini(INI)
    for name in ['WORKPLACE', 'WORKPLACE_ALL', 'WORKPLACE_CONF', 'WORKPLACE_UNCONF',
                 'WORKPLACE_VER', 'WORKPLACE_GRID']:
        if name in ini:
            ini[name]['Date'] = ''
    ini['WORKPLACE']['MainTab'] = '0'
    ini['WORKPLACE_VER']['SearchText'] = ''
    write_ini(INI, ini)
    fin = read_ini(INI)
    print(f"   [VERSION] Date={fin.get('VERSION', {}).get('Date', '')!r}")
    print(f"   [UPDATE]  Date={fin.get('UPDATE', {}).get('Date', '')!r}")

    print()
    if failures:
        print('ИТОГ: FAIL')
        for f in failures:
            print(f'  - {f}')
    else:
        print('ИТОГ: OK - запись и восстановление места работы через param.ini работают')


if __name__ == '__main__':
    main()
