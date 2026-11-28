#!/usr/bin/env python3
"""Oyundaki Türkçe metinleri toplar (çeviri için).

Çıktı: tool/i18n/strings.json  -> [{"k": metin, "t": 0/1 (şablon mu), "f": dosya}]
Şablonlarda değişken kısımlar ($x, ${...}) "{}" olur. Yan yana yazılmış
metinler ('a' 'b') tek metin sayılır.
"""
import glob
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SKIP = ('notionists_parts.dart', 'en_dict.dart')
TR_CHARS = re.compile(r'[çğıöşüÇĞİÖŞÜ]')


def lex(src):
    """Dart kaynağındaki metinleri bulur: [(şablon, şablon_mu)]"""
    out = []
    i, n = 0, len(src)
    while i < n:
        c = src[i]
        # yorumlar
        if src.startswith('//', i):
            j = src.find('\n', i)
            i = n if j < 0 else j
            continue
        if src.startswith('/*', i):
            j = src.find('*/', i + 2)
            i = n if j < 0 else j + 2
            continue
        if c in '\'"' or (c == 'r' and i + 1 < n and src[i + 1] in '\'"' and (i == 0 or not (src[i - 1].isalnum() or src[i - 1] == '_'))):
            # bir ya da yan yana birden çok metin
            parts, is_tpl, i = [], False, i
            while True:
                raw = False
                if src[i] == 'r':
                    raw = True
                    i += 1
                q = src[i]
                triple = src.startswith(q * 3, i)
                end_q = q * 3 if triple else q
                i += 3 if triple else 1
                buf = []
                while i < n and not src.startswith(end_q, i):
                    ch = src[i]
                    if not raw and ch == '\\' and i + 1 < n:
                        nx = src[i + 1]
                        buf.append({'n': '\n', 't': '\t', '\\': '\\', "'": "'", '"': '"', '$': '$'}.get(nx, nx))
                        i += 2
                        continue
                    if not raw and ch == '$' and i + 1 < n:
                        if src[i + 1] == '{':
                            # ${ ... } (iç içe süslü parantez ve metinler)
                            depth, j = 1, i + 2
                            while j < n and depth:
                                cj = src[j]
                                if cj in '\'"':
                                    # ifadenin içindeki metni atla (ayrıca taranacak)
                                    qq = cj
                                    j += 1
                                    while j < n and src[j] != qq:
                                        j += 2 if src[j] == '\\' else 1
                                elif cj == '{':
                                    depth += 1
                                elif cj == '}':
                                    depth -= 1
                                j += 1
                            out.extend(lex(src[i + 2:j - 1]))
                            buf.append('{}')
                            is_tpl = True
                            i = j
                            continue
                        m = re.match(r'[A-Za-z_]\w*', src[i + 1:])
                        if m:
                            buf.append('{}')
                            is_tpl = True
                            i += 1 + m.end()
                            continue
                    buf.append(ch)
                    i += 1
                i += len(end_q)
                parts.append(''.join(buf))
                # yan yana metin var mı?
                j = i
                while j < n and src[j] in ' \t\r\n':
                    j += 1
                if j < n and (src[j] in '\'"' or (src[j] == 'r' and j + 1 < n and src[j + 1] in '\'"')):
                    i = j
                    continue
                break
            out.append((''.join(parts), is_tpl))
            continue
        i += 1
    return out


def wanted(s):
    """Ekranda görünecek Türkçe metin mi?"""
    t = s.strip()
    if len(t) < 2 or not re.search(r'[A-Za-zçğıöşüÇĞİÖŞÜ]{2}', t):
        return False
    if t.startswith(('package:', 'dart:', 'http', 'assets/', '<svg', '<g', '@', 'ca-app-pub')):
        return False
    if re.fullmatch(r'#[0-9a-fA-F]{3,8}', t):
        return False
    if re.fullmatch(r'[a-z_][A-Za-z0-9_]*', t):  # anahtar/kimlik: cash, studioLevel
        return False
    if re.fullmatch(r'[\w./-]+\.(dart|png|json|svg|ttf)', t):
        return False
    if t in ('Roboto', 'NotoColorEmoji', 'Reyting'):
        return False
    if TR_CHARS.search(t):
        return True
    # boşluklu ya da büyük harfle başlayan (Dizi, Haber, Sabah kuşağı…), etiketler (#reyting)
    return ' ' in t or t[0].isupper() or t.startswith('#')


def main():
    items = {}
    files = sorted(glob.glob(os.path.join(ROOT, 'lib', '**', '*.dart'), recursive=True))
    for f in files:
        if f.endswith(SKIP):
            continue
        src = open(f, encoding='utf-8').read()
        rel = os.path.relpath(f, ROOT)
        for s, tpl in lex(src):
            if not wanted(s.replace('{}', '')):
                continue
            # debugPrint / logger satırlarını atla
            key = (s, tpl)
            items.setdefault(key, rel)
    out = [{'k': k, 't': 1 if t else 0, 'f': f} for (k, t), f in items.items()]
    os.makedirs(os.path.join(ROOT, 'tool', 'i18n'), exist_ok=True)
    json.dump(out, open(os.path.join(ROOT, 'tool', 'i18n', 'strings.json'), 'w', encoding='utf-8'),
              ensure_ascii=False, indent=0)
    print(len(out), 'metin;', sum(1 for o in out if o['t']), 'şablon', file=sys.stderr)


if __name__ == '__main__':
    main()
