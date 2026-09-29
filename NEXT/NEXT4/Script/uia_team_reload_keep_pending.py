# -*- coding: utf-8 -*-
"""UIA-тест: ручная правка НЕ теряется при обновлении данных (повторное подключение).

Сценарий:
1. Запуск Team, подключение.
2. Вкладка «Все объекты»: переключить CheckBox «Согласовано» 1-й строки (TogglePattern)
   -> StatusDetails содержит «не сохранено».
3. Повторное нажатие BtnTestConn (обновление информации об объектах).
4. Вкладка «Все объекты»: CheckBox 1-й строки остался включённым (правка не потеряна).
5. Закрытие окна -> вопрос -> «Нет» (БД не изменяем).
Диагностика; не входит в сборку.
"""
import os
import time
import subprocess
import comtypes
import comtypes.client

UIAutomationCore = comtypes.client.GetModule('UIAutomationCore.dll')
IUIAutomation = comtypes.client.CreateObject('{FF48DBA4-60EF-4201-AA87-54103EEF594E}', interface=UIAutomationCore.IUIAutomation)


def proc_pid(name):
    r = subprocess.run(['powershell', '-NoProfile', '-Command',
                        f'Get-Process {name} -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Id'],
                       capture_output=True, text=True)
    return [int(l.strip()) for l in r.stdout.strip().split('\n') if l.strip().isdigit()]


def get_window(proc):
    pids = proc_pid(proc)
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


def find_by_aid(parent, aid):
    cond = IUIAutomation.CreatePropertyCondition(UIAutomationCore.UIA_AutomationIdPropertyId, aid)
    return parent.FindFirst(UIAutomationCore.TreeScope_Descendants, cond)


def set_value(el, value):
    try:
        vp = el.GetCurrentPattern(UIAutomationCore.UIA_ValuePatternId)
        vp.QueryInterface(UIAutomationCore.IUIAutomationValuePattern).SetValue(value)
        return True
    except Exception:
        return False


def select_tab(win, name):
    tab_cond = IUIAutomation.CreatePropertyCondition(UIAutomationCore.UIA_ControlTypePropertyId,
                                                     UIAutomationCore.UIA_TabItemControlTypeId)
    tabs = win.FindAll(UIAutomationCore.TreeScope_Descendants, tab_cond)
    for i in range(tabs.Length):
        t = tabs.GetElement(i)
        if t.CurrentName.strip() == name:
            sp = t.GetCurrentPattern(UIAutomationCore.UIA_SelectionItemPatternId)
            sp.QueryInterface(UIAutomationCore.IUIAutomationSelectionItemPattern).Select()
            print(f"tab '{name}' selected")
            time.sleep(1.0)
            return True
    print(f"tab '{name}' MISSING")
    return False


def close_dialogs(proc, main_win, names_to_close=('Подключение установлено',)):
    closed = False
    pids = proc_pid(proc)
    root = IUIAutomation.GetRootElement()
    cond = IUIAutomation.CreatePropertyCondition(UIAutomationCore.UIA_ControlTypePropertyId,
                                                 UIAutomationCore.UIA_WindowControlTypeId)
    wins = root.FindAll(UIAutomationCore.TreeScope_Children, cond)
    for i in range(wins.Length):
        w = wins.GetElement(i)
        if w.CurrentProcessId in pids and w != main_win:
            name = w.CurrentName or ''
            if any(n in name for n in names_to_close):
                print(f"DIALOG: '{name}' -> OK")
                btn_cond = IUIAutomation.CreatePropertyCondition(UIAutomationCore.UIA_ControlTypePropertyId,
                                                                 UIAutomationCore.UIA_ButtonControlTypeId)
                bts = w.FindAll(UIAutomationCore.TreeScope_Descendants, btn_cond)
                for k in range(bts.Length):
                    bb = bts.GetElement(k)
                    if bb.CurrentName in ('OK', 'ОК'):
                        try:
                            ip = bb.GetCurrentPattern(UIAutomationCore.UIA_InvokePatternId)
                            ip.QueryInterface(UIAutomationCore.IUIAutomationInvokePattern).Invoke()
                            closed = True
                            time.sleep(0.8)
                        except Exception as ex:
                            print(f"  close err {ex}")
                        break
    return closed


def get_status(win):
    st = find_by_aid(win, 'StatusDetails')
    if st:
        try:
            return st.CurrentName or ''
        except Exception:
            pass
    return ''


def connect(win):
    st = get_status(win)
    if 'Загрузка завершена' in st or 'Подключение установлено' in st:
        print("уже подключены")
        return True
    select_tab(win, 'Параметры')
    pwd = os.environ.get('ODBC_PWD', '')
    for aid, val in [('TbServer', 'galaxy'), ('TbDatabase', 'golden'),
                     ('TbLogin', 'vchaga'), ('PbPassword', pwd)]:
        el = find_by_aid(win, aid)
        if el is not None:
            set_value(el, val)
    btn = find_by_aid(win, 'BtnTestConn')
    invoke(btn, "BtnTestConn")
    time.sleep(6)
    close_dialogs('N4.Rudiment.Team', win)
    time.sleep(1.0)
    st = get_status(win)
    print(f"[после подключения] StatusDetails = '{st}'")
    return 'Загрузка завершена' in st or 'Подключение установлено' in st


def invoke(el, label):
    ip = el.GetCurrentPattern(UIAutomationCore.UIA_InvokePatternId)
    ip.QueryInterface(UIAutomationCore.IUIAutomationInvokePattern).Invoke()
    print(f"{label}: Invoked")
    time.sleep(1.2)


def toggle_first_checkbox(win, label):
    """Найти 1-ю строку AllGrid и вернуть (state_after, checkbox_el или None)."""
    select_tab(win, 'Все объекты')
    grid = find_by_aid(win, 'AllGrid')
    if grid is None:
        print("AllGrid MISSING"); return None, None
    di_cond = IUIAutomation.CreatePropertyCondition(UIAutomationCore.UIA_ControlTypePropertyId,
                                                    UIAutomationCore.UIA_DataItemControlTypeId)
    items = grid.FindAll(UIAutomationCore.TreeScope_Descendants, di_cond)
    print(f"[{label}] DataItems в AllGrid: {items.Length}")
    if items.Length == 0:
        return None, None
    row = items.GetElement(0)
    cb_cond = IUIAutomation.CreatePropertyCondition(UIAutomationCore.UIA_ControlTypePropertyId,
                                                    UIAutomationCore.UIA_CheckBoxControlTypeId)
    cbs = row.FindAll(UIAutomationCore.TreeScope_Descendants, cb_cond)
    for i in range(cbs.Length):
        cb = cbs.GetElement(i)
        try:
            tp = cb.GetCurrentPattern(UIAutomationCore.UIA_TogglePatternId)
            p = tp.QueryInterface(UIAutomationCore.IUIAutomationTogglePattern)
            return p.CurrentToggleState, cb
        except Exception as ex:
            print(f"  cb err: {ex}")
    return None, None


def main():
    proc = 'N4.Rudiment.Team'
    if not proc_pid(proc):
        subprocess.Popen([r'\\servdev\Software\AI\AS-1892\N4.Rudiment.Team.exe'])
        time.sleep(16)
    win = get_window(proc)
    if win is None:
        print("WINDOW NOT FOUND"); return
    print(f"WINDOW: {win.CurrentName}")
    try:
        hwnd = win.CurrentNativeWindowHandle
        ctypes = __import__('ctypes')
        ctypes.windll.user32.SetForegroundWindow(hwnd)
        time.sleep(0.5)
    except Exception as ex:
        print(f"activate err: {ex}")

    ok_conn = connect(win)
    print("CONNECTED:", ok_conn)

    # 1. Правка: Toggle CheckBox 1-й строки
    state_before, cb = toggle_first_checkbox(win, 'до правки')
    if cb is None:
        print("CheckBox не найден"); return
    print("ToggleState до правки:", state_before)
    tp = cb.GetCurrentPattern(UIAutomationCore.UIA_TogglePatternId)
    p = tp.QueryInterface(UIAutomationCore.IUIAutomationTogglePattern)
    p.Toggle()
    print("CheckBox Toggled")
    time.sleep(1.5)
    st = get_status(win)
    print(f"[после правки] StatusDetails = '{st}'")
    ok_dirty = 'не сохранено' in st

    state_after_edit, _ = toggle_first_checkbox(win, 'после правки (контроль)')
    print("ToggleState после правки:", state_after_edit)

    # 2. Повторное подключение = обновление информации об объектах
    select_tab(win, 'Параметры')
    btn = find_by_aid(win, 'BtnTestConn')
    invoke(btn, "BtnTestConn (повторно = обновление данных)")
    time.sleep(7)
    close_dialogs(proc, win)
    time.sleep(1.0)
    st = get_status(win)
    # убираем непечатные символы для консоли cp1251
    safe_st = st.encode('cp1251', errors='ignore').decode('cp1251')
    print(f"[после перезагрузки] StatusDetails = '{safe_st}'")

    # 3. Правка должна сохраниться: CheckBox 1-й строки всё ещё изменён
    state_reload, cb2 = toggle_first_checkbox(win, 'после перезагрузки')
    print("ToggleState после перезагрузки:", state_reload)
    ok_kept = state_reload is not None and state_reload == state_after_edit and state_reload != state_before
    print("ПРАВКА СОХРАНЕНА ПОСЛЕ ПЕРЕЗАГРУЗКИ:", ok_kept)
    # статус «не сохранено» сохранился?
    st2 = get_status(win)
    safe_st2 = st2.encode('cp1251', errors='ignore').decode('cp1251')
    ok_dirty2 = 'не сохранено' in st2
    print("StatusDetails всё ещё «не сохранено»:", ok_dirty2)

    # 4. Закрытие -> вопрос -> «Нет»
    try:
        wp = win.GetCurrentPattern(UIAutomationCore.UIA_WindowPatternId)
        wp.QueryInterface(UIAutomationCore.IUIAutomationWindowPattern).Close()
        print("window Close requested")
    except Exception as ex:
        print(f"close win err: {ex}")
    time.sleep(1.5)
    found = False
    for attempt in range(10):
        root = IUIAutomation.GetRootElement()
        cond = IUIAutomation.CreatePropertyCondition(UIAutomationCore.UIA_ControlTypePropertyId,
                                                     UIAutomationCore.UIA_WindowControlTypeId)
        wins = root.FindAll(UIAutomationCore.TreeScope_Children, cond)
        for i in range(wins.Length):
            w = wins.GetElement(i)
            name = w.CurrentName or ''
            if w.CurrentProcessId in proc_pid(proc) and 'N4.Rudiment' in name and w != win:
                txt_cond = IUIAutomation.CreatePropertyCondition(UIAutomationCore.UIA_ControlTypePropertyId,
                                                                 UIAutomationCore.UIA_TextControlTypeId)
                txs = w.FindAll(UIAutomationCore.TreeScope_Descendants, txt_cond)
                joined = ' '.join(txs.GetElement(k).CurrentName or '' for k in range(txs.Length))
                print(f"DIALOG: '{name}' | TEXT: {joined[:300]}")
                if 'несохранённые изменения' in joined or 'несохраненные изменения' in joined.lower() or 'Сохранить' in joined:
                    found = True
                    btn_cond = IUIAutomation.CreatePropertyCondition(UIAutomationCore.UIA_ControlTypePropertyId,
                                                                     UIAutomationCore.UIA_ButtonControlTypeId)
                    bts = w.FindAll(UIAutomationCore.TreeScope_Descendants, btn_cond)
                    for k in range(bts.Length):
                        bb = bts.GetElement(k)
                        if bb.CurrentName in ('Нет', 'No'):
                            ip = bb.GetCurrentPattern(UIAutomationCore.UIA_InvokePatternId)
                            ip.QueryInterface(UIAutomationCore.IUIAutomationInvokePattern).Invoke()
                            print("  -> «Нет» pressed (БД не изменена)")
                            break
                    break
        if found:
            break
        time.sleep(1)
    print("Вопрос при закрытии показан:", found)
    time.sleep(2.0)
    print("Процесс завершён:", not bool(proc_pid(proc)))
    print("ИТОГ:", "OK" if ok_conn and ok_dirty and ok_kept and ok_dirty2 and found else "FAIL")


if __name__ == '__main__':
    main()