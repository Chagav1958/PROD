# -*- coding: utf-8 -*-
"""UIA-тест: проверка просмотра архива изменений (кнопка «📒 Журнал изменений»).

Сценарий:
1. Запуск Team, подключение (пароль из env ODBC_PWD).
2. Нажатие BtnJournal -> окно «Журнал изменений (AS-1892, ChangeLog)».
3. Проверка количества строк в LogGrid (ожидаем >= 2 записи: правки aissync... 12:01PM).
4. Вывод первых строк (объект/поле/действие/комментарий).
5. Закрытие окна журнала и главного окна.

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


def invoke(el, label):
    ip = el.GetCurrentPattern(UIAutomationCore.UIA_InvokePatternId)
    ip.QueryInterface(UIAutomationCore.IUIAutomationInvokePattern).Invoke()
    print(f"{label}: Invoked")
    time.sleep(1.2)


def connect(win):
    """Подключение, если ещё не подключены. Возвращает True при успехе."""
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
    if btn is None:
        print("BtnTestConn MISSING"); return False
    invoke(btn, "BtnTestConn")
    time.sleep(6)
    close_dialogs(proc_name(win), win)
    time.sleep(1.0)
    st = get_status(win)
    print(f"[после подключения] StatusDetails = '{st}'")
    return 'Загрузка завершена' in st or 'Подключение установлено' in st


def proc_name(win):
    return win.CurrentName or ''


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
        ctypes_import = __import__('ctypes')
        ctypes_import.windll.user32.SetForegroundWindow(hwnd)
        time.sleep(0.5)
    except Exception as ex:
        print(f"activate err: {ex}")

    ok_conn = connect(win)
    print("CONNECTED:", ok_conn)

    # 1. Кнопка Журнала
    btn = find_by_aid(win, 'BtnJournal')
    print("BtnJournal found:", btn is not None)
    if btn is None:
        return
    invoke(btn, "BtnJournal")
    time.sleep(2.0)

    # 2. Окно журнала
    jw = None
    for attempt in range(10):
        root = IUIAutomation.GetRootElement()
        cond = IUIAutomation.CreatePropertyCondition(UIAutomationCore.UIA_ControlTypePropertyId,
                                                     UIAutomationCore.UIA_WindowControlTypeId)
        wins = root.FindAll(UIAutomationCore.TreeScope_Children, cond)
        for i in range(wins.Length):
            w = wins.GetElement(i)
            name = w.CurrentName or ''
            if w.CurrentProcessId in proc_pid(proc) and ('Журнал' in name or 'ChangeLog' in name) and w != win:
                jw = w
                print(f"JOURNAL WINDOW: '{name}'")
                break
        if jw is not None:
            break
        time.sleep(1)
    if jw is None:
        print("JournalWindow NOT FOUND"); return

    # 3. Строки в LogGrid
    grid = find_by_aid(jw, 'LogGrid')
    if grid is None:
        print("LogGrid MISSING"); return
    di_cond = IUIAutomation.CreatePropertyCondition(UIAutomationCore.UIA_ControlTypePropertyId,
                                                    UIAutomationCore.UIA_DataItemControlTypeId)
    items = grid.FindAll(UIAutomationCore.TreeScope_Descendants, di_cond)
    print(f"LogGrid строк (видимых): {items.Length}")
    # первые строки
    for i in range(min(items.Length, 6)):
        row = items.GetElement(i)
        txt_cond = IUIAutomation.CreatePropertyCondition(UIAutomationCore.UIA_ControlTypePropertyId,
                                                         UIAutomationCore.UIA_TextControlTypeId)
        txs = row.FindAll(UIAutomationCore.TreeScope_Descendants, txt_cond)
        vals = []
        for k in range(txs.Length):
            n = txs.GetElement(k).CurrentName
            if n:
                vals.append(n)
        print(f"  строка {i}: {vals}")

    ok_rows = items.Length >= 2
    print("ЖУРНАЛ СОДЕРЖИТ >= 2 ЗАПИСИ:", ok_rows)

    # 4. Закрыть журнал
    try:
        wp = jw.GetCurrentPattern(UIAutomationCore.UIA_WindowPatternId)
        wp.QueryInterface(UIAutomationCore.IUIAutomationWindowPattern).Close()
        print("JournalWindow closed")
        time.sleep(1.0)
    except Exception as ex:
        print(f"close journal err: {ex}")

    # 5. Закрыть главное окно (pending нет — вопроса не будет)
    try:
        wp = win.GetCurrentPattern(UIAutomationCore.UIA_WindowPatternId)
        wp.QueryInterface(UIAutomationCore.IUIAutomationWindowPattern).Close()
        print("MainWindow closed")
        time.sleep(2.0)
    except Exception as ex:
        print(f"close main err: {ex}")
    alive = proc_pid(proc)
    print("Процесс завершён:", not bool(alive))
    print("ИТОГ:", "OK" if ok_conn and ok_rows else "FAIL")


if __name__ == '__main__':
    main()