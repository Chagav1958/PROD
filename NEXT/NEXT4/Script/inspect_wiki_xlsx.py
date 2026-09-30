# -*- coding: utf-8 -*-
r"""Анализ структуры T:\Chaga\Wiki.xlsx (без openpyxl): листы, колонки, примеры значений.
Распаковываем xlsx как zip и читаем workbook.xml, sharedStrings.xml, sheetN.xml.
Результат пишем в файл рядом со скриптом (utf-8)."""
import io, os, re, sys, zipfile, xml.etree.ElementTree as ET

SRC = r'T:\Chaga\Wiki.xlsx'
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'inspect_wiki_xlsx.out.txt')
NS = '{http://schemas.openxmlformats.org/spreadsheetml/2006/main}'

lines = []
def out(s=''):
    print(s, flush=True)
    lines.append(s + '\n')

def col_letter(idx):
    s = ''
    idx += 1
    while idx:
        idx, rem = divmod(idx - 1, 26)
        s = chr(65 + rem) + s
    return s

def main():
    z = zipfile.ZipFile(SRC)
    names = z.namelist()
    out('Файлы в архиве xlsx:')
    for n in names:
        out('  ' + n)

    # --- листы ---
    wb = ET.fromstring(z.read('xl/workbook.xml'))
    sheets = []
    for sh in wb.iter(NS + 'sheet'):
        sheets.append((sh.get('name'), sh.get('sheetId'), sh.get('{http://schemas.openxmlformats.org/officeDocument/2006/relationships}id')))
    out('Листы:')
    for name, sid, rid in sheets:
        out('  %s | sheetId=%s | rId=%s' % (name, sid, rid))

    # --- sharedStrings ---
    shared = []
    if 'xl/sharedStrings.xml' in names:
        ss = ET.fromstring(z.read('xl/sharedStrings.xml'))
        for si in ss.iter(NS + 'si'):
            text = ''.join(t.text or '' for t in si.iter(NS + 't'))
            shared.append(text)
    out('SharedStrings (первые 40):')
    for i, s in enumerate(shared[:40]):
        out('  %d %r' % (i, s[:80]))

    # --- rels для маппинга rId -> target ---
    rels = {}
    if 'xl/_rels/workbook.xml.rels' in names:
        for rel in ET.fromstring(z.read('xl/_rels/workbook.xml.rels')):
            a = rel.attrib
            rels[a.get('Id')] = a.get('Target', '').lstrip('/')

    so = 0
    for name, sid, rid in sheets:
        so += 1
        target = rels.get(rid) or ('worksheets/sheet%d.xml' % so)
        path = target if target.startswith('xl/') else ('xl/' + target)
        if path not in names:
            out('  [%s]: файл %s не найден' % (name, path))
            continue
        sheet = ET.fromstring(z.read(path))
        rows = list(sheet.iter(NS + 'row'))
        out('')
        out('== Лист "%s" (%s), строк: %d ==' % (name, path, len(rows)))

        def colnum(ref):
            m = re.match(r'([A-Z]+)(\d+)', ref or 'A1')
            n = 0
            for ch in m.group(1):
                n = n * 26 + (ord(ch) - 64)
            return n

        for ri, row in enumerate(rows[:10]):
            cells = {}
            for c in row.iter(NS + 'c'):
                ref = c.get('r')
                t = c.get('t')
                v = c.find(NS + 'v')
                is_ = c.find(NS + 'is')
                if v is not None:
                    val = v.text
                elif is_ is not None:
                    val = ''.join(tt.text or '' for tt in is_.iter(NS + 't'))
                else:
                    val = ''
                if t == 's' and val:
                    try:
                        val = shared[int(val)]
                    except Exception:
                        pass
                cells[ref] = val
            if not cells:
                continue
            ordered = sorted(cells.items(), key=lambda kv: colnum(kv[0]))
            limit = 1000 if ri == 0 else 40  # заголовки полностью, данные до 40 симв
            vals = [str(vv)[:limit].replace('\n', '\\n') for _, vv in ordered]
            out('  стр%d: %s' % (ri + 1, vals))

        # --- Статистика по ВСЕМ строкам (типы значений по колонкам) ---
        stats = {}  # colnum -> {'ints':[], 'floats':[], 'strs':set(), 'maxlen':0, 'nonempty':0}
        for row in rows[1:]:
            for c in row.iter(NS + 'c'):
                ref = c.get('r')
                t = c.get('t')
                v = c.find(NS + 'v')
                if v is None or v.text is None or v.text == '':
                    continue
                raw = v.text
                val = raw
                if t == 's':
                    try:
                        val = shared[int(raw)]
                    except Exception:
                        val = raw
                cn = colnum(ref)
                st = stats.setdefault(cn, {'ints': [], 'floats': [], 'strs': [], 'maxlen': 0, 'nonempty': 0, 'examples': []})
                if t == 's':
                    # строка из sharedStrings — это ВСЕГДА текст, индекс в float не превращаем
                    try:
                        s = shared[int(raw)]
                    except Exception:
                        s = str(raw)
                    st['strs'].append(s)
                    st['maxlen'] = max(st['maxlen'], len(s))
                else:
                    try:
                        f = float(raw)
                        if f == int(f) and abs(f) < 1e15:
                            st['ints'].append(int(f))
                        else:
                            st['floats'].append(f)
                    except (ValueError, TypeError):
                        s = str(val)
                        st['strs'].append(s)
                        st['maxlen'] = max(st['maxlen'], len(s))
                st['nonempty'] += 1
                if len(st['examples']) < 6:
                    st['examples'].append(str(val)[:40])

        out('')
        out('-- Статистика по всем строкам (406 данных) --')
        for cn in sorted(stats):
            st = stats[cn]
            ints = st['ints']; floats = st['floats']; strs = st['strs']
            desc = []
            if ints:
                desc.append('INT n=%d min=%d max=%d' % (len(ints), min(ints), max(ints)))
            if floats:
                desc.append('FLOAT n=%d пример: %s' % (len(floats), floats[:5]))
            if strs:
                desc.append('TEXT n=%d maxlen=%d уникальных=%d' % (len(strs), st['maxlen'], len(set(strs))))
                desc.append('  примеры: %s' % st['examples'])
            out('  колонка(col %d): nonempty=%d | %s' % (cn, st['nonempty'], '; '.join(desc)))

    with io.open(OUT, 'w', encoding='utf-8') as f:
        f.writelines(lines)
    print('Записано:', OUT)

if __name__ == '__main__':
    main()