# -*- coding: utf-8 -*-
"""UIA-проверка замечаний 1-4,7-9 (новая сборка Team).

1. Подключение.
2. Вкладка «Все объекты»: наличие подвкладок PB/SQL (AllInner), счётчик «Всего: N (выделено: M)».
3. Двойной клик по строке -> окно цепочки с кнопкой «Редактировать» -> открытие диалога.
4. Закрытие диалога/цепочки/главного окна (БД не меняем: в диалоге жмём Отмена).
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


def find_aid(parent, aid):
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


def get_text(el):
    try:
        return el.CurrentName or ''
    except Exception:
        return ''


def close_window(w, label):
    try:
        wp = w.GetCurrentPattern(UIAutomationCore.UIA_WindowPatternId)
        wp.QueryInterface(UIAutomationCore.IUIAutomationWindowPattern).Close()
        print(f"{label}: closed")
        time.sleep(1.0)
        return True
    except Exception as ex:
        print(f"{label}: close err {ex}")
        return False


def find_child_window(proc, main_win, name_part):
    root = IUIAutomation.GetRootElement()
    cond = IUIAutomation.CreatePropertyCondition(UIAutomationCore.UIA_ControlTypePropertyId,
                                                 UIAutomationCore.UIA_WindowControlTypeId)
    wins = root.FindAll(UIAutomationCore.TreeScope_Children, cond)
    for i in range(wins.Length):
        w = wins.GetElement(i)
        if w.CurrentProcessId in proc_pid(proc) and w != main_win and name_part in (w.CurrentName or ''):
            return w
    return None


def main():
    proc = 'N4.Rudiment.Team'
    if not proc_pid(proc):
        subprocess.Popen([r'\\servdev\Software\AI\AS-1892\N4.Rudiment.Team.exe'])
        time.sleep(16)
    win = get_window(proc)
    if win is None:
        print("WINDOW NOT FOUND"); return
    print(f"WINDOW OK")
    try:
        ctypes = __import__('ctypes')
        ctypes.windll.user32.SetForegroundWindow(win.CurrentNativeWindowHandle)
        time.sleep(0.5)
    except Exception:
        pass

    # подключение
    st_el = find_aid(win, 'StatusDetails')
    st = get_text(st_el)
    if 'Загрузка завершена' not in st and 'Подключение установлено' not in st:
        select_tab(win, 'Параметры')
        pwd = os.environ.get('ODBC_PWD', '')
        for aid, val in [('TbServer', 'galaxy'), ('TbDatabase', 'golden'),
                         ('TbLogin', 'vchaga'), ('PbPassword', pwd)]:
            el = find_aid(win, aid)
            if el is not None:
                set_value(el, val)
        btn = find_aid(win, 'BtnTestConn')
        ip = btn.GetCurrentPattern(UIAutomationCore.UIA_InvokePatternId)
        ip.QueryInterface(UIAutomationCore.IUIAutomationInvokePattern).Invoke()
        time.sleep(8)
        # закрыть возможный диалог успеха (кнопка OK)
        for _ in range(3):
            d = find_child_window(proc, win, 'N4.Rudiment')
            if d is None:
                break
            btn_cond = IUIAutomation.CreatePropertyCondition(UIAutomationCore.UIA_ControlTypePropertyId,
                                                             UIAutomationCore.UIA_ButtonControlTypeId)
            bts = d.FindAll(UIAutomationCore.TreeScope_Descendants, btn_cond)
            for k in range(bts.Length):
                bb = bts.GetElement(k)
                if bb.CurrentName in ('OK', 'ОК'):
                    ipp = bb.GetCurrentPattern(UIAutomationCore.UIA_InvokePatternId)
                    ipp.QueryInterface(UIAutomationCore.IUIAutomationInvokePattern).Invoke()
                    time.sleep(1.0)
                    break
    print("CONNECTED")

    # вкладка Все объекты: подвкладки PB/SQL + счётчик
    select_tab(win, 'Все объекты')
    ok_pb = select_tab(win, 'PB')
    print("AllInner subtab 'PB' selected:", ok_pb)
    ok_sql = select_tab(win, 'SQL')
    print("AllInner subtab 'SQL' selected:", ok_sql)
    select_tab(win, 'Всё')
    cnt_el = find_aid(win, 'AllCount')
    cnt = get_text(cnt_el)
    print(f"AllCount = '{cnt}'")
    ok_count = 'выделено' in cnt
    print("Счётчик с выделенными:", ok_count)

    # ПКМ по 1-й строке AllGrid -> меню «Редактировать объект» (тест замечаний 4 и 9)
    grid = find_aid(win, 'AllGrid')
    di_cond = IUIAutomation.CreatePropertyCondition(UIAutomationCore.UIA_ControlTypePropertyId,
                                                    UIAutomationCore.UIA_DataItemControlTypeId)
    items = grid.FindAll(UIAutomationCore.TreeScope_Descendants, di_cond)
    print(f"DataItems: {items.Length}")
    row = items.GetElement(0)
    r = row.CurrentBoundingRectangle
    x = (r.left + r.right) // 2
    y = (r.top + r.bottom) // 2
    ctypes.windll.user32.SetCursorPos(x, y)
    time.sleep(0.3)
    ctypes.windll.user32.mouse_event(8, 0, 0, 0, 0)   # right down
    ctypes.windll.user32.mouse_event(16, 0, 0, 0, 0)  # right up
    time.sleep(1.5)
    # меню — отдельный popup: ищем среди окон процесса, затем MenuItem внутри
    mi_cond = IUIAutomation.CreatePropertyCondition(UIAutomationCore.UIA_ControlTypePropertyId,
                                                    UIAutomationCore.UIA_MenuItemControlTypeId)
    wins_cond = IUIAutomation.CreatePropertyCondition(UIAutomationCore.UIA_ControlTypePropertyId,
                                                      UIAutomationCore.UIA_WindowControlTypeId)
    root = IUIAutomation.GetRootElement()
    wins = root.FindAll(UIAutomationCore.TreeScope_Children, wins_cond)
    edit_mi = None
    for wi in range(wins.Length):
        w = wins.GetElement(wi)
        if w.CurrentProcessId not in proc_pid(proc) or w == win:
            continue
        try:
            mis = w.FindAll(UIAutomationCore.TreeScope_Descendants, mi_cond)
        except Exception:
            continue
        if mis is None:
            continue
        for i in range(mis.Length):
            m = mis.GetElement(i)
            if 'Редактировать объект' in (m.CurrentName or ''):
                edit_mi = m
                print("MenuItem 'Редактировать объект': FOUND")
                break
        if edit_mi is not None:
            break
    print("ПКМ-меню «Редактировать» (замечание 9: выделение не сброшено):", edit_mi is not None)
    ok_edit_dlg = False
    if edit_mi is not None:
        # 6xDOWN одним потоком доводит фокус до пункта [5] «Редактировать», ENTER активирует.
        # Диалог WPF-окон не виден через UIA в этой среде — проверяем через Win32 EnumWindows.
        import ctypes as _ct
        from ctypes import wintypes as _wt
        _user32 = _ct.windll.user32
        try:
            subprocess.run(['powershell', '-NoProfile', '-Command',
                            '(New-Object -ComObject WScript.Shell).SendKeys(\"{DOWN}{DOWN}{DOWN}{DOWN}{DOWN}{DOWN}{ENTER}\")'],
                           capture_output=True, timeout=20)
            print("Menu: 6xDOWN+ENTER")
        except Exception as ex:
            print(f"sendkeys err: {ex}")
        time.sleep(2.0)

        def hwnd_titles(pid):
            out = []
            CB = _ct.WINFUNCTYPE(_ct.c_bool, _wt.HWND, _wt.LPARAM)

            def cb(hwnd, _):
                try:
                    wpid = _wt.DWORD()
                    _user32.GetWindowThreadProcessId(hwnd, _ct.byref(wpid))
                    if wpid.value != pid:
                        return True
                    if not _user32.IsWindowVisible(hwnd):
                        return True
                    ln = _user32.GetWindowTextLengthW(hwnd)
                    buf = _ct.create_unicode_buffer(ln + 1)
                    _user32.GetWindowTextW(hwnd, buf, ln + 1)
                    out.append(buf.value)
                except Exception:
                    pass
                return True

            _user32.EnumWindows(CB(cb), 0)
            return out

        hwnds = hwnd_titles(proc_pid(proc)[0])
        ok_edit_dlg = any('Редактирование объекта' in h for h in hwnds)
        print("EditObjectWindow виден ОС (EnumWindows):", ok_edit_dlg)
        # ESC закрывает диалог (Отмена — БД не меняем), затем проверяем закрытие
        try:
            subprocess.run(['powershell', '-NoProfile', '-Command',
                            '(New-Object -ComObject WScript.Shell).SendKeys(\"{ESC}\")'],
                           capture_output=True, timeout=20)
        except Exception:
            pass
        time.sleep(1.5)
        hwnds2 = hwnd_titles(proc_pid(proc)[0])
        print("Диалог закрыт по ESC:", not any('Редактирование объекта' in h for h in hwnds2))
    close_window(win, "MainWindow")
    time.sleep(2.0)
    print("Процесс завершён:", not bool(proc_pid(proc)))
    print("ИТОГ:", "OK" if (ok_pb and ok_sql and ok_count and edit_mi is not None and ok_edit_dlg) else "FAIL")


if __name__ == '__main__':
    main()
