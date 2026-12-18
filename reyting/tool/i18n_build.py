#!/usr/bin/env python3
"""Çevirileri (tool/i18n/out_*.json) lib/i18n/en_dict.dart dosyasına yazar."""
import glob, json, os, re, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
items = json.load(open(os.path.join(ROOT, 'tool/i18n/strings.json'), encoding='utf-8'))
kind = {o['k']: o['t'] for o in items}
tr = {}
for f in sorted(glob.glob(os.path.join(ROOT, 'tool/i18n/out_*.json'))) + sorted(glob.glob(os.path.join(ROOT, 'tool/i18n/extra_*.json'))):
    tr.update(json.load(open(f, encoding='utf-8')))
def q(s):
    return "'" + s.replace('\\', '\\\\').replace("'", "\\'").replace('$', '\\$').replace('\n', '\\n') + "'"
exact, tpl, bad = [], [], []
for k, v in tr.items():
    if not isinstance(v, str) or v == '' :
        continue
    if kind.get(k, 0) or '{}' in k:
        # yer tutucu sayısı tutmalı
        n = k.count('{}')
        m = len(re.findall(r'\{\d?\}', v))
        if n != m:
            bad.append(k); continue
        tpl.append((k, v))
    else:
        if k != v:
            exact.append((k, v))
out = ["// İngilizce çeviri sözlüğü (tool/i18n_build.py üretir, elle düzenleme)",
       "// ignore_for_file: lines_longer_than_80_chars", "const enDict = <String, String>{"]
out += [f"  {q(k)}: {q(v)}," for k, v in sorted(exact)]
out += ["};", "", "const enTemplates = <String, String>{"]
out += [f"  {q(k)}: {q(v)}," for k, v in sorted(tpl)]
out += ["};", ""]
open(os.path.join(ROOT, 'lib/i18n/en_dict.dart'), 'w', encoding='utf-8').write('\n'.join(out))
missing = [o['k'] for o in items if o['k'] not in tr]
print(f'birebir {len(exact)}, şablon {len(tpl)}, yer tutucu hatası {len(bad)}, eksik {len(missing)}', file=sys.stderr)
json.dump({'bad': bad, 'missing': missing}, open(os.path.join(ROOT, 'tool/i18n/report.json'), 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
