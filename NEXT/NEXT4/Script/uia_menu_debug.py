# -*- coding: utf-8 -*-
"""Отладка: IsEnabled пунктов ПКМ-меню AllGrid."""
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


def find_aid(parent, aid):
    cond = IUIAutomation.CreatePropertyCondition(UIAutomationCore.UIA_AutomationIdPropertyId, aid)
    return parent.FindFirst(UIAutomationCore.TreeScope_Descendants, cond)


def setv(parent, aid, val):
    el = find_aid(parent, aid)
    if el is None:
        return
    try:
        vp = el.GetCurrentPattern(UIAutomationCore.UIA_ValuePatternId)
        vp.QueryInterface(UIAutomationCore.IUIAutomationValuePattern).SetValue(val)
    except Exception:
        pass


def main():
    proc = 'N4.Rudiment.Team'
    if not proc_pid(proc):
        subprocess.Popen([r'\\servdev\Software\AI\AS-1892\N4.Rudiment.Team.exe'])
        time.sleep(16)
    pids = proc_pid(proc)
    root = IUIAutomation.GetRootElement()
    wcond = IUIAutomation.CreatePropertyCondition(UIAutomationCore.UIA_ControlTypePropertyId,
                                                  UIAutomationCore.UIA_WindowControlTypeId)
    wins = root.FindAll(UIAutomationCore.TreeScope_Children, wcond)
    main = None
    for i in range(wins.Length):
        w = wins.GetElement(i)
        if w.CurrentProcessId in pids:
            main = w
            break
    import ctypes
    ctypes.windll.user32.SetForegroundWindow(main.CurrentNativeWindowHandle)
    time.sleep(0.5)
    pwd = os.environ.get('ODBC_PWD', '')
    tcond = IUIAutomation.CreatePropertyCondition(UIAutomationCore.UIA_ControlTypePropertyId,
                                                  UIAutomationCore.UIA_TabItemControlTypeId)
    tabs = main.FindAll(UIAutomationCore.TreeScope_Descendants, tcond)
    for i in range(tabs.Length):
        t = tabs.GetElement(i)
        if t.CurrentName.strip() == 'Параметры':
            t.GetCurrentPattern(UIAutomationCore.UIA_SelectionItemPatternId).QueryInterface(
                UIAutomationCore.IUIAutomationSelectionItemPattern).Select()
            break
    time.sleep(1)
    for aid, val in [('TbServer', 'galaxy'), ('TbDatabase', 'golden'),
                     ('TbLogin', 'vchaga'), ('PbPassword', pwd)]:
        setv(main, aid, val)
    btn = find_aid(main, 'BtnTestConn')
    btn.GetCurrentPattern(UIAutomationCore.UIA_InvokePatternId).QueryInterface(
        UIAutomationCore.IUIAutomationInvokePattern).Invoke()
    time.sleep(9)
    for i in range(tabs.Length):
        t = tabs.GetElement(i)
        if t.CurrentName.strip() == 'Все объекты':
            t.GetCurrentPattern(UIAutomationCore.UIA_SelectionItemPatternId).QueryInterface(
                UIAutomationCore.IUIAutomationSelectionItemPattern).Select()
            break
    time.sleep(1)
    grid = find_aid(main, 'AllGrid')
    di_cond = IUIAutomation.CreatePropertyCondition(UIAutomationCore.UIA_ControlTypePropertyId,
                                                    UIAutomationCore.UIA_DataItemControlTypeId)
    items = grid.FindAll(UIAutomationCore.TreeScope_Descendants, di_cond)
    row = items.GetElement(0)
    r = row.CurrentBoundingRectangle
    ctypes.windll.user32.SetCursorPos((r.left + r.right) // 2, (r.top + r.bottom) // 2)
    time.sleep(0.3)
    ctypes.windll.user32.mouse_event(8, 0, 0, 0, 0)
    ctypes.windll.user32.mouse_event(16, 0, 0, 0, 0)
    time.sleep(1.5)
    mi_cond = IUIAutomation.CreatePropertyCondition(UIAutomationCore.UIA_ControlTypePropertyId,
                                                    UIAutomationCore.UIA_MenuItemControlTypeId)
    wins2 = root.FindAll(UIAutomationCore.TreeScope_Children, wcond)
    for wi in range(wins2.Length):
        w = wins2.GetElement(wi)
        if w.CurrentProcessId not in proc_pid(proc):
            continue
        try:
            mm = w.FindAll(UIAutomationCore.TreeScope_Descendants, mi_cond)
        except Exception:
            continue
        if mm is None:
            continue
        for i in range(mm.Length):
            m = mm.GetElement(i)
            try:
                nm = (m.CurrentName or '').encode('cp1251', errors='ignore').decode('cp1251')
                print(f"[{i}] enabled={m.CurrentIsEnabled} name='{nm.strip()[:70]}'")
            except Exception as ex:
                print(f"[{i}] err {ex}")
    # закрыть меню клавишей ESC, затем главное окно
    subprocess.run(['powershell', '-NoProfile', '-Command',
                    '(New-Object -ComObject WScript.Shell).SendKeys(\"{ESC}\")'],
                   capture_output=True, timeout=20)
    time.sleep(1.0)
    try:
        wp = main.GetCurrentPattern(UIAutomationCore.UIA_WindowPatternId)
        wp.QueryInterface(UIAutomationCore.IUIAutomationWindowPattern).Close()
    except Exception:
        pass
    time.sleep(2.0)
    print("alive:", bool(proc_pid(proc)))


if __name__ == '__main__':
    main()
