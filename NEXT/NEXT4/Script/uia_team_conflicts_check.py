# -*- coding: utf-8 -*-
"""UIA-тест: выявление противоречий «Согласовано» + «Используется в АИС».

Сценарий:
1. Запуск Team, подключение.
2. Проверка наличия кнопки BtnConflicts и индикатора ConflictText (при 0 конфликтов скрыт).
3. Нажатие BtnConflicts -> окно ConflictsWindow с текстом «Противоречий нет» (в БД approved=0).
4. Закрытие окна противоречий и главного окна.

Диагностика; не входит в сборку. БД не изменяет.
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
            time.sleep(1.0)
            return True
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


def invoke(el, label):
    ip = el.GetCurrentPattern(UIAutomationCore.UIA_InvokePatternId)
    ip.QueryInterface(UIAutomationCore.IUIAutomationInvokePattern).Invoke()
    print(f"{label}: Invoked")
    time.sleep(1.2)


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

    # подключение
    st = get_status(win)
    if 'Загрузка завершена' not in st and 'Подключение установлено' not in st:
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
        close_dialogs(proc, win)
        time.sleep(1.0)
    print(f"StatusDetails = '{get_status(win)}'")

    # 1. Кнопка и индикатор
    btn = find_by_aid(win, 'BtnConflicts')
    print("BtnConflicts found:", btn is not None)
    ct = find_by_aid(win, 'ConflictText')
    ct_state = None
    if ct is not None:
        try:
            ct_state = ct.CurrentName
        except Exception:
            pass
    print("ConflictText (ожидаем пустой/невидимый при 0 противоречий):", repr(ct_state))

    if btn is None:
        print("BtnConflicts MISSING"); return
    invoke(btn, "BtnConflicts")
    time.sleep(2.0)

    # 2. Окно противоречий
    cw = None
    for attempt in range(10):
        root = IUIAutomation.GetRootElement()
        cond = IUIAutomation.CreatePropertyCondition(UIAutomationCore.UIA_ControlTypePropertyId,
                                                     UIAutomationCore.UIA_WindowControlTypeId)
        wins = root.FindAll(UIAutomationCore.TreeScope_Children, cond)
        for i in range(wins.Length):
            w = wins.GetElement(i)
            name = w.CurrentName or ''
            if w.CurrentProcessId in proc_pid(proc) and 'Противоречия' in name and w != win:
                cw = w
                print(f"CONFLICTS WINDOW: '{name}'")
                break
        if cw is not None:
            break
        time.sleep(1)
    if cw is None:
        print("ConflictsWindow NOT FOUND")
        try:
            wp = win.GetCurrentPattern(UIAutomationCore.UIA_WindowPatternId)
            wp.QueryInterface(UIAutomationCore.IUIAutomationWindowPattern).Close()
        except Exception:
            pass
        time.sleep(2.0)
        print("Процесс завершён:", not bool(proc_pid(proc)))
        return

    # текст окна
    txt_cond = IUIAutomation.CreatePropertyCondition(UIAutomationCore.UIA_ControlTypePropertyId,
                                                     UIAutomationCore.UIA_TextControlTypeId)
    txs = cw.FindAll(UIAutomationCore.TreeScope_Descendants, txt_cond)
    joined = ' | '.join(txs.GetElement(k).CurrentName or '' for k in range(txs.Length))
    print("ТЕКСТ ОКНА:", joined[:500])
    ok_empty = 'Противоречий нет' in joined

    # строки в гриде (при 0 конфликтов — 0)
    grid = find_by_aid(cw, 'Grid')
    cnt = None
    if grid is not None:
        di_cond = IUIAutomation.CreatePropertyCondition(UIAutomationCore.UIA_ControlTypePropertyId,
                                                        UIAutomationCore.UIA_DataItemControlTypeId)
        items = grid.FindAll(UIAutomationCore.TreeScope_Descendants, di_cond)
        cnt = items.Length
        print(f"Rows в Grid: {cnt}")

    # закрыть окно противоречий
    try:
        wp = cw.GetCurrentPattern(UIAutomationCore.UIA_WindowPatternId)
        wp.QueryInterface(UIAutomationCore.IUIAutomationWindowPattern).Close()
        print("ConflictsWindow closed")
        time.sleep(1.0)
    except Exception as ex:
        print(f"close conflicts err: {ex}")

    # закрыть главное
    try:
        wp = win.GetCurrentPattern(UIAutomationCore.UIA_WindowPatternId)
        wp.QueryInterface(UIAutomationCore.IUIAutomationWindowPattern).Close()
        print("MainWindow closed")
        time.sleep(2.0)
    except Exception as ex:
        print(f"close main err: {ex}")
    print("Процесс завершён:", not bool(proc_pid(proc)))
    print("ИТОГ:", "OK" if ok_empty else "FAIL (ожидали «Противоречий нет», т.к. в ObjManual нет approved=1)")


if __name__ == '__main__':
    main()