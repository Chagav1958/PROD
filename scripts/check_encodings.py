# -*- coding: utf-8 -*-
"""Проверка кодировки файлов на кракозябры (правило «запомни — уже было много раз»).

Использование:
    python scripts\check_encodings.py <файл> [<файл> ...]

Ожидаемая кодировка определяется по расширению:
    .sql / .bat / .cmd / .sr*  -> cp1251 (Windows-1251, без BOM)
    всё остальное (.py/.md/.json/.jsonc/...) -> utf-8 (по факту: BOM допустим для .md/.ps1)

Признак корректности:
    - файл декодируется в ожидаемой кодировке без ошибок;
    - .sql/.bat: при попытке декодировать utf-8 должен ПАДАТЬ (файл реально cp1251);
      если utf-8-декодирование УСПЕШНО — файл, скорее всего, utf-8 (для .sql это ошибка);
    - кириллица на месте: проверяем вхождение фразы «ОБЩИЙ ИТОГ» не требуется —
      вместо этого печатаем первые N символов декодированного текста для вычитки,
      а также сверяем, что в тексте нет типичных «кракозябр» (Рµ/Рј/Р� - артефактов utf-8
      в cp1251-представлении: последовательности «Р»+кириллица не являются валидными
      словами, но их сложно ловить надёжно — поэтому печатаем сэмпл ПОСЛЕ декодирования,
      а не до).

Вывод: отчёт по каждому файлу + «ОБЩИЙ ИТОГ: OK/ЕСТЬ ПРОБЛЕМЫ».
Код возврата: 0 — всё ок, 2 — есть проблемы.
"""
import io
import os
import sys

CP1251_EXT = ('.sql', '.bat', '.cmd', '.srw', '.sru', '.srd', '.sra', '.srs', '.srf', '.srt', '.srj')


def expected_enc(path):
    ext = os.path.splitext(path)[1].lower()
    return 'cp1251' if ext in CP1251_EXT else 'utf-8'


def looks_like_cp1251_garbage(text):
    """Эвристика: utf-8-кириллица, прочитанная как cp1251, даёт редкие символы,
    которых НЕТ в обычном русском тексте: µ (0xB5='е'), ° (0xB0='а'), ѕ (0xBD='н'),
    џ, Ђ (0x80='р'), Ѓ, ‚ (0x82='т'), Ў, ќ, ђ, ј, њ, ћ, љ, є, і, ї, ґ.
    Заглавные слова («ИМЯ», «РАЗМЕР») — НЕ артефакт и не учитываются."""
    rare = set('µ°ѕџЂЃ‚Ўќђјњћљєіїґ‰€†‡')
    hits = [ch for ch in text if ch in rare]
    return len(hits) > 2


def check_one(path, report):
    base = os.path.basename(path)
    if not os.path.exists(path):
        report.append('ФАЙЛ: %s — НЕ НАЙДЕН' % base)
        return False
    data = open(path, 'rb').read()
    enc = expected_enc(path)
    report.append('ФАЙЛ: %s  (ожидается %s)' % (base, enc))
    report.append('  размер: %d байт | первые байты: %s | BOM: %s'
                  % (len(data), data[:3], data[:3] == b'\xef\xbb\xbf'))
    try:
        text = data.decode(enc)
        report.append('  декодирование %s: OK' % enc)
    except Exception as e:
        report.append('  декодирование %s: ОШИБКА %s' % (enc, e))
        return False

    if enc == 'cp1251':
        try:
            data.decode('utf-8')
            report.append('  декодирование utf-8: УСПЕХ — файл похож на utf-8, для .sql/.bat это ОШИБКА!')
            return False
        except Exception:
            report.append('  декодирование utf-8: падает (ок — файл действительно cp1251)')
        if looks_like_cp1251_garbage(text):
            report.append('  ВНИМАНИЕ: в тексте много артефактов «Р»+буква — похоже на utf-8, прочитанный как cp1251')
            return False
    else:
        # utf-8 файл: кириллица должна читаться нормально; ловим иероглифы/CJK вне белого списка
        import re
        cjk = re.findall(r'[\u3000-\u9fff\uac00-\ud7af\uff00-\uffef]', text)
        if cjk:
            report.append('  ВНИМАНИЕ: найдены посторонние символы (CJK): %r' % sorted(set(cjk))[:8])
            report.append('      (ложно-срабатывание возможно, если символ — намеренная цитата)')

    sample = text[:120].replace('\n', '\\n')
    report.append('  сэмпл: %r' % sample)
    report.append('  ИТОГ: OK')
    return True


def main():
    files = sys.argv[1:]
    if not files:
        print(__doc__)
        sys.exit(2)
    report = []
    ok = True
    for f in files:
        ok = check_one(f, report) and ok
        report.append('')
    report.append('ОБЩИЙ ИТОГ: %s' % ('OK' if ok else 'ЕСТЬ ПРОБЛЕМЫ'))
    out = '\n'.join(report)
    with io.open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'check_encodings_report.txt'),
                 'w', encoding='utf-8') as fh:
        fh.write(out)
    print(out)
    sys.exit(0 if ok else 2)


if __name__ == '__main__':
    main()