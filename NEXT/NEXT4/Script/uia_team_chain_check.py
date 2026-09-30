# -*- coding: utf-8 -*-
"""UIA-проверка раунда AS-1892 (замечания 1-2 от 30.09.2026).

Проверяет автоматически (без мыши):
  1. Запуск программы, загрузка данных, строки видимого грида.
  2. Если рабочий стол интерактивен (окно можно активировать) — двойной клик по
     строке главного грида открывает ДО_ЦЕП; проверка вкладок «Источник»/«Состав»
     и ДО_РЕД (два статуса). Мышиная часть, если desktop неактивен, пропускается
     с явным сообщением — выполняется вручную.

Запуск: python uia_team_chain_check.py  (exe берётся из C:/AIS/Tools/N4.Rudiment.Team).
Лог: uia_chain_check.log рядом со скриптом.
"""
import io, os, shutil, struct, subprocess, sys, time
import ctypes
import comtypes, comtypes.client

LOG = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'uia_chain_check.log')
_logfh = io.open(LOG, 'w', encoding='utf-8')


def log(*a):
    s = ' '.join(str(x) for x in a)
    print(s, flush=True)
    _logfh.write(s + '\n')
    _logfh.flush()


UIAutomationCore = comtypes.client.GetModule('UIAutomationCore.dll')
IUIAutomation = comtypes.client.CreateObject('{FF48DBA4-60EF-4201-AA87-54103EEF594E}', interface=UIAutomationCore.IUIAutomation)
user32 = ctypes.windll.user32
MOUSEEVENTF_LEFTDOWN, MOUSEEVENTF_LEFTUP = 0x0002, 0x0004

PROC = 'N4.Rudiment.Team'
EXE = r'C:\AIS\Tools\N4.Rudiment.Team\N4.Rudiment.Team.exe'
WELL_KNOWN_INI = r'C:\AIS\AI\Prod\NEXT\NEXT4\Script\N4.Rudiment.Team\publish\param.ini'
TOOLS_INI = r'C:\AIS\Tools\N4.Rudiment.Team\param.ini'


def pids(n):
    r = subprocess.run(['powershell', '-NoProfile', '-Command',
                        f'Get-Process {n} -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Id'],
                       capture_output=True, text=True)
    return [int(x.strip()) for x in r.stdout.strip().split('\n') if x.strip().isdigit()]


def kill():
    for p in pids(PROC):
        subprocess.run(['powershell', '-NoProfile', '-Command', f'Stop-Process -Id {p} -Force -ErrorAction SilentlyContinue'],
                       capture_output=True)
    time.sleep(1.5)


def windows_of_process():
    out = []
    root = IUIAutomation.GetRootElement()
    cond = IUIAutomation.CreatePropertyCondition(UIAutomationCore.UIA_ControlTypePropertyId, UIAutomationCore.UIA_WindowControlTypeId)
    ws = root.FindAll(UIAutomationCore.TreeScope_Children, cond)
    for i in range(ws.Length):
        w = ws.GetElement(i)
        try:
            if w.CurrentProcessId in set(pids(PROC)):
                out.append(w)
        except Exception:
            continue
    return out


def win_by_substr(needle, exclude_hwnd=None, wait=10):
    t0 = time.time()
    while time.time() - t0 < wait:
        for w in windows_of_process():
            try:
                t = (w.CurrentName or '')
                if needle not in t:
                    continue
                if exclude_hwnd is not None and int(w.CurrentNativeWindowHandle) == exclude_hwnd:
                    continue
                return w
            except Exception:
                continue
        time.sleep(0.5)
    return None


def faid(p, aid):
    c = IUIAutomation.CreatePropertyCondition(UIAutomationCore.UIA_AutomationIdPropertyId, aid)
    return p.FindFirst(UIAutomationCore.TreeScope_Descendants, c)


def rect_of(el):
    try:
        raw = el.CurrentBoundingRectangle
    except Exception:
        return None
    if raw is None:
        return None
    vals = raw if isinstance(raw, (tuple, list)) else (raw.left, raw.top, raw.right, raw.bottom)
    if len(vals) < 4:
        return None
    try:
        return tuple(int(v) for v in vals)
    except Exception:
        return None


def visible_data_grids(win):
    out = []
    cond = IUIAutomation.CreatePropertyCondition(UIAutomationCore.UIA_ControlTypePropertyId, UIAutomationCore.UIA_DataGridControlTypeId)
    try:
        gs = win.FindAll(UIAutomationCore.TreeScope_Descendants, cond)
    except Exception:
        return out
    for i in range(gs.Length):
        g = gs.GetElement(i)
        r = rect_of(g)
        if r is None or r[2] - r[0] < 50 or r[3] - r[1] < 20:
            continue
        try:
            cond2 = IUIAutomation.CreatePropertyCondition(UIAutomationCore.UIA_ControlTypePropertyId, UIAutomationCore.UIA_DataItemControlTypeId)
            rows = g.FindAll(UIAutomationCore.TreeScope_Descendants, cond2)
        except Exception:
            continue
        out.append((g, r, rows))
    return out


def point_xy(raw):
    if isinstance(raw, (tuple, list)):
        if len(raw) >= 1 and hasattr(raw[0], 'x') and hasattr(raw[0], 'y'):
            return int(raw[0].x), int(raw[0].y)
        if len(raw) >= 2:
            a, b = raw[0], raw[1]
            if isinstance(a, (bytes, bytearray)) and len(bytes(a)) >= 8:
                return struct.unpack('<ii', bytes(a)[:8])
            try:
                return int(a), int(b)
            except Exception:
                pass
    if hasattr(raw, 'x') and hasattr(raw, 'y'):
        return int(raw.x), int(raw.y)
    if isinstance(raw, (bytes, bytearray)):
        return struct.unpack('<ii', bytes(raw)[:8])
    return None


def text_element(row):
    try:
        c = IUIAutomation.CreatePropertyCondition(UIAutomationCore.UIA_ControlTypePropertyId, UIAutomationCore.UIA_TextControlTypeId)
        texts = row.FindAll(UIAutomationCore.TreeScope_Descendants, c)
        if texts.Length > 0:
            return texts.GetElement(0)
    except Exception:
        pass
    return None


def dblclick(row, hwnd=None, tag=''):
    cell_el = text_element(row) or row
    try:
        raw = cell_el.GetClickablePoint()
    except Exception:
        return False
    xy = point_xy(raw)
    if xy is None:
        return False
    x, y = xy
    if hwnd is not None:
        user32.SetWindowPos(hwnd, -1, 0, 0, 0, 0, 0x0001 | 0x0002 | 0x0040)
        user32.BringWindowToTop(hwnd)
        user32.SetForegroundWindow(hwnd)
        time.sleep(0.35)
    fg = user32.GetForegroundWindow()
    log(f'   [{tag}] клик ({x},{y}) окно={fg} target={hwnd}')
    if fg == 0 or (hwnd is not None and fg != hwnd):
        log('   рабочий стол неактивен — мышиный ввод недоступен, двойной клик проверить вручную')
        return False
    user32.SetCursorPos(x, y)
    time.sleep(0.10)
    user32.mouse_event(MOUSEEVENTF_LEFTDOWN, 0, 0, 0, 0); time.sleep(0.05)
    user32.mouse_event(MOUSEEVENTF_LEFTUP, 0, 0, 0, 0); time.sleep(0.09)
    user32.mouse_event(MOUSEEVENTF_LEFTDOWN, 0, 0, 0, 0); time.sleep(0.05)
    user32.mouse_event(MOUSEEVENTF_LEFTUP, 0, 0, 0, 0)
    time.sleep(0.5)
    return True


def select_tab(el):
    try:
        pat = el.GetCurrentPattern(UIAutomationCore.UIA_SelectionItemPatternId)
        pat.QueryInterface(UIAutomationCore.IUIAutomationSelectionItemPattern).Select()
        time.sleep(1.0)
        return True
    except Exception:
        return False


def tab_by_name(win, substr):
    cond = IUIAutomation.CreatePropertyCondition(UIAutomationCore.UIA_ControlTypePropertyId, UIAutomationCore.UIA_TabItemControlTypeId)
    try:
        items = win.FindAll(UIAutomationCore.TreeScope_Descendants, cond)
        for i in range(items.Length):
            el = items.GetElement(i)
            try:
                if substr in (el.CurrentName or ''):
                    return el
            except Exception:
                continue
    except Exception:
        pass
    return None


def close_window(w):
    try:
        pat = w.GetCurrentPattern(UIAutomationCore.UIA_WindowPatternId)
        pat.QueryInterface(UIAutomationCore.IUIAutomationWindowPattern).Close()
        return True
    except Exception:
        return False


def invoke(el):
    try:
        pat = el.GetCurrentPattern(UIAutomationCore.UIA_InvokePatternId)
        pat.QueryInterface(UIAutomationCore.IUIAutomationInvokePattern).Invoke()
        return True
    except Exception:
        return False


def main():
    ok = True
    manual_needed = True
    kill()
    try:
        con = ctypes.windll.kernel32.GetConsoleWindow()
        if con:
            user32.ShowWindow(con, 6)
            time.sleep(0.5)
    except Exception:
        pass
    try:
        shutil.copyfile(WELL_KNOWN_INI, TOOLS_INI)
    except Exception as ex:
        log('   эталон param.ini не восстановлен:', ex)
    subprocess.Popen([EXE], cwd=os.path.dirname(EXE))

    # 0. Главное окно и загрузка
    mainw = None
    for _ in range(60):
        time.sleep(1)
        mainw = win_by_substr('NEXT4 N4-6', wait=1)
        if mainw is not None:
            for _ in range(30):
                try:
                    st = faid(mainw, 'StatusDetails')
                    if st is not None and 'Загрузка завершена' in (st.CurrentName or ''):
                        break
                except Exception:
                    pass
                time.sleep(1)
            break
    if mainw is None:
        log('НЕ УДАЛОСЬ: главное окно не найдено')
        _logfh.close()
        sys.exit(1)
    log('== 1. Главное окно загружено:', mainw.CurrentName)
    time.sleep(2)

    main_hwnd = int(mainw.CurrentNativeWindowHandle)

    # Строки видимого грида
    grids = visible_data_grids(mainw)
    if not grids:
        log('НЕТ видимого DataGrid')
        ok = False
    else:
        rr = grids[0][2]
        log(f'   видимых строк грида: {rr.Length}')
        if rr.Length == 0:
            ok = False

    # Попытка активации окна: доступен ли интерактивный рабочий стол
    user32.SetWindowPos(main_hwnd, -1, 0, 0, 0, 0, 0x0001 | 0x0002 | 0x0040)
    user32.BringWindowToTop(main_hwnd)
    user32.SetForegroundWindow(main_hwnd)
    time.sleep(0.5)
    if user32.GetForegroundWindow() == main_hwnd:
        manual_needed = False

    if not manual_needed and grids:
        # 1. Двойной клик по первым строкам главного грида -> ДО_ЦЕП
        grid = grids[0][0]
        chain_win = None
        for attempt in range(3):
            cond = IUIAutomation.CreatePropertyCondition(UIAutomationCore.UIA_ControlTypePropertyId, UIAutomationCore.UIA_DataItemControlTypeId)
            rows = grid.FindAll(UIAutomationCore.TreeScope_Descendants, cond)
            if rows.Length == 0:
                break
            row = rows.GetElement(attempt % rows.Length)
            if not dblclick(row, main_hwnd, tag=f'Row{attempt}'):
                break
            chain_win = win_by_substr('Цепочка от первоисточника', wait=4)
            if chain_win is not None:
                break
        if chain_win is None:
            log('НЕ УДАЛОСЬ открыть ДО_ЦЕП двойным кликом')
            ok = False
        else:
            chain_hwnd = int(chain_win.CurrentNativeWindowHandle)
            log('== 2. ДО_ЦЕП открыт:', chain_win.CurrentName)
            srctab = tab_by_name(chain_win, 'Источник')
            comptab = tab_by_name(chain_win, 'Состав')
            if srctab is None or comptab is None:
                log('НЕТ вкладок Источник/Состав в ДО_ЦЕП')
                ok = False
            else:
                log('   вкладки:', repr(srctab.CurrentName), '|', repr(comptab.CurrentName))
                if 'Источник' not in (srctab.CurrentName or '') or 'Состав' not in (comptab.CurrentName or ''):
                    log('   ЗАГОЛОВКИ ВКЛАДОК НЕВЕРНЫ')
                    ok = False
            # Строки вкладок
            src_n = comp_n = 0
            if srctab is not None and select_tab(srctab):
                gs = visible_data_grids(chain_win)
                src_n = gs[0][2].Length if gs else 0
                log(f'   Источник: строк = {src_n}')
            if comptab is not None and select_tab(comptab):
                gs = visible_data_grids(chain_win)
                comp_n = gs[0][2].Length if gs else 0
                log(f'   Состав: строк = {comp_n}')
            if src_n == 0 and comp_n == 0:
                log('   В ОБЕИХ ВКЛАДКАХ НЕТ СТРОК')
                ok = False
            # Двойной клик по строке вкладки -> новое ДО_ЦЕП поверх текущего (немодально)
            use = comptab if comp_n > 0 else srctab
            if use is not None and select_tab(use):
                gs = visible_data_grids(chain_win)
                if gs and gs[0][2].Length:
                    if dblclick(gs[0][2].GetElement(0), chain_hwnd, tag='Вкладка-строка'):
                        new_chain = win_by_substr('Цепочка от первоисточника', exclude_hwnd=chain_hwnd, wait=6)
                        if new_chain is not None:
                            log('== 3. ДО_ЦЕП из вкладки открыт ПОВЕРХ текущего:', new_chain.CurrentName)
                            close_window(new_chain)
                            time.sleep(1)
                        else:
                            log('   НЕ ОТКРЫЛОСЬ новое окно по строке вкладки')
                            ok = False
                else:
                    log('   НЕ НАЙДЕНА строка во вкладке')
                    ok = False
            # ДО_РЕД: два статуса
            ed = faid(chain_win, 'EditBtn')
            if ed is not None and invoke(ed):
                time.sleep(2)
                edit_win = win_by_substr('Редактирование объекта', wait=6)
                if edit_win is not None:
                    tbc = faid(edit_win, 'TbConfirmStatus')
                    cbs = faid(edit_win, 'CbStatus')
                    conf = (tbc.CurrentName or '(нет)') if tbc is not None else '(нет)'
                    st = (cbs.CurrentName or '(нет)') if cbs is not None else '(нет)'
                    log('== 4. ДО_РЕД:')
                    log('   Статус использования (расчётный) =', repr(conf))
                    log('   СТАТУС (ручной, ComboBox) =', repr(st))
                    if tbc is None or not conf or conf == '(не рассчитан)':
                        log('   РАСЧЁТНЫЙ СТАТУС НЕ ПОКАЗАН')
                        ok = False
                    if cbs is None:
                        log('   ПОЛЕ СТАТУС (ручной) ОТСУТСТВУЕТ')
                        ok = False
                    close_window(edit_win)
                    time.sleep(1)
                else:
                    log('НЕ ОТКРЫЛОСЬ ДО_РЕД')
                    ok = False
            else:
                log('Кнопка Редактировать недоступна')
                ok = False

    if manual_needed:
        log('== РУЧНАЯ ПРОВЕРКА: рабочий стол неактивен в этой сессии — двойной клик по')
        log('   строкам «Источник»/«Состав» и ДО_РЕД проверить вручную (см. INSTRUCTION_DEPLOY_TEAM.md).')

    for w in windows_of_process():
        close_window(w)
        time.sleep(0.4)
    time.sleep(2)
    try:
        shutil.copyfile(WELL_KNOWN_INI, TOOLS_INI)
    except Exception:
        pass
    log('ИТОГ:', 'OK' if ok else 'ЕСТЬ ПРОБЛЕМЫ')
    _logfh.close()
    sys.exit(0 if ok else 2)


if __name__ == '__main__':
    main()