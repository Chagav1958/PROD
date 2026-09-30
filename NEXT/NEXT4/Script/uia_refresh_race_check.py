# -*- coding: utf-8 -*-
"""Проверка фикса гонки загрузок (AS-1892, 30.09.2026):
двойной клик по «🔄 Обновить данные» во время активной загрузки НЕ должен давать
«Ошибка загрузки данных: Operations that change non-concurrent collections...».

Логика: BtnRefresh (InvokePattern) -> сразу второй Invoke на BtnRefresh -> ждём
окончания -> проверяем StatusDetails = «Загрузка завершена» и отсутствие модального
окна «Ошибка загрузки данных»/«Ошибка обновления».
"""
import io, os, shutil, subprocess, sys, time
import comtypes, comtypes.client

LOG = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'uia_refresh_race.log')
_logfh = io.open(LOG, 'w', encoding='utf-8')

def log(*a):
    s = ' '.join(str(x) for x in a)
    print(s, flush=True)
    _logfh.write(s + '\n'); _logfh.flush()

UIAutomationCore = comtypes.client.GetModule('UIAutomationCore.dll')
IUIAutomation = comtypes.client.CreateObject('{FF48DBA4-60EF-4201-AA87-54103EEF594E}', interface=UIAutomationCore.IUIAutomation)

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
    cur = set(pids(PROC))
    for i in range(ws.Length):
        w = ws.GetElement(i)
        try:
            if w.CurrentProcessId in cur:
                out.append(w)
        except Exception:
            continue
    return out

def win_by_substr(needle, wait=10):
    t0 = time.time()
    while time.time() - t0 < wait:
        for w in windows_of_process():
            try:
                if needle in (w.CurrentName or ''):
                    return w
            except Exception:
                continue
        time.sleep(0.5)
    return None

def faid(p, aid):
    c = IUIAutomation.CreatePropertyCondition(UIAutomationCore.UIA_AutomationIdPropertyId, aid)
    return p.FindFirst(UIAutomationCore.TreeScope_Descendants, c)

def invoke(el):
    try:
        pat = el.GetCurrentPattern(UIAutomationCore.UIA_InvokePatternId)
        pat.QueryInterface(UIAutomationCore.IUIAutomationInvokePattern).Invoke()
        return True
    except Exception:
        return False

def close_window(w):
    try:
        pat = w.GetCurrentPattern(UIAutomationCore.UIA_WindowPatternId)
        pat.QueryInterface(UIAutomationCore.IUIAutomationWindowPattern).Close()
        return True
    except Exception:
        return False

def main():
    ok = True
    kill()
    try:
        shutil.copyfile(WELL_KNOWN_INI, TOOLS_INI)
    except Exception as ex:
        log('   эталон param.ini не восстановлен:', ex)
    subprocess.Popen([EXE], cwd=os.path.dirname(EXE))

    mainw = None
    for _ in range(60):
        time.sleep(1)
        mainw = win_by_substr('NEXT4 N4-6', wait=1)
        if mainw is not None:
            break
    if mainw is None:
        log('НЕ УДАЛОСЬ: главное окно не найдено'); _logfh.close(); sys.exit(1)
    for _ in range(40):
        try:
            st = faid(mainw, 'StatusDetails')
            if st is not None and 'Загрузка завершена' in (st.CurrentName or ''):
                break
        except Exception:
            pass
        time.sleep(1)
    log('== 1. Первичная загрузка OK:', (faid(mainw, 'StatusDetails').CurrentName if faid(mainw, 'StatusDetails') is not None else '(нет статуса)'))

    btn = faid(mainw, 'BtnRefresh')
    if btn is None:
        log('НЕТ кнопки Обновить данные'); ok = False
    else:
        log('== 2. Двойной «Обновить данные»:')
        log('   1-й Invoke:', invoke(btn))
        time.sleep(0.3)  # попадаем в окно активной загрузки
        log('   2-й Invoke (во время загрузки):', invoke(btn))
        # 2-й Invoke должен быть проигнорирован флагом _isLoadingData (без падения).
        time.sleep(1)
        # Ошибка проявилась бы модальным окном «Ошибка загрузки данных» / «Ошибка обновления»
        err = win_by_substr('Ошибка загрузки данных', wait=2) or win_by_substr('Ошибка обновления', wait=1)
        if err is not None:
            log('   ПОЯВИЛОСЬ ОКНО ОШИБКИ:', err.CurrentName)
            ok = False
            close_window(err); time.sleep(1)
        else:
            log('   окно ошибки НЕ появилось')
    # Ждём завершения второй (реальной) загрузки и проверяем статус
    good_end = False
    for _ in range(40):
        st = faid(mainw, 'StatusDetails')
        if st is not None and 'Загрузка завершена' in (st.CurrentName or ''):
            good_end = True
            break
        time.sleep(1)
    if not good_end:
        log('НЕ ДОЖДАЛИСЬ «Загрузка завершена» после двойного обновления')
        ok = False
    else:
        log('== 3. Финальный статус:', repr(faid(mainw, 'StatusDetails').CurrentName))

    for w in windows_of_process():
        close_window(w); time.sleep(0.4)
    time.sleep(1.5)
    try:
        shutil.copyfile(WELL_KNOWN_INI, TOOLS_INI)
    except Exception:
        pass
    log('ИТОГ:', 'OK' if ok else 'ЕСТЬ ПРОБЛЕМЫ')
    _logfh.close()
    sys.exit(0 if ok else 2)

if __name__ == '__main__':
    main()