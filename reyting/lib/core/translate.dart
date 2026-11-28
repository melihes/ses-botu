import '../i18n/en_dict.dart';
import 'lang.dart';

// ---------------------------------------------------------------------------
// Çeviri motoru: önce birebir sözlük, sonra şablonlar ({} = değişken kısım),
// sonra " · " ile ayrılmış parçalar tek tek.
// ---------------------------------------------------------------------------

final _affix = RegExp(r'^([^A-Za-zçğıöşüÇĞİÖŞÜ"“(]*)(.+?)((?:\s*\(\d+\))?[\s›✓✔️!.:…]*)$', dotAll: true);

final Map<String, String> _cache = _initCache();
Map<String, String> _initCache() {
  Lang.onChange = () => _cache.clear();
  return {};
}

class _Tpl {
  final RegExp re;
  final String en;
  final String longest; // hızlı ön eleme için en uzun sabit parça
  _Tpl(this.re, this.en, this.longest);
}

List<_Tpl>? _tpls;
Map<String, List<_Tpl>>? _byHead; // ilk iki harfe göre
List<_Tpl>? _headless; // değişkenle başlayanlar

void _buildTemplates() {
  final all = <_Tpl>[];
  final byHead = <String, List<_Tpl>>{};
  final headless = <_Tpl>[];
  void add(String k, String v) {
    final parts = k.split('{}');
    final pattern = StringBuffer('^');
    for (int i = 0; i < parts.length; i++) {
      pattern.write(RegExp.escape(parts[i]));
      if (i < parts.length - 1) pattern.write('(.*?)');
    }
    pattern.write(r'$');
    var longest = '';
    for (final p in parts) {
      if (p.length > longest.length) longest = p;
    }
    final t = _Tpl(RegExp(pattern.toString(), dotAll: true), v, longest);
    all.add(t);
    if (parts.first.length >= 2) {
      (byHead[parts.first.substring(0, 2)] ??= []).add(t);
    } else {
      headless.add(t);
    }
  }

  enTemplates.forEach((k, v) {
    add(k, v);
    // İngilizcede yüzde sayıdan sonra gelir ("%12" → "12%"): iki yazımı da tanı
    if (k.contains('%{}')) add(k.replaceAll('%{}', '{}%'), v);
  });
  // uzun (daha özel) şablonlar önce denensin
  int cmp(_Tpl a, _Tpl b) => b.longest.length.compareTo(a.longest.length);
  for (final l in byHead.values) {
    l.sort(cmp);
  }
  headless.sort(cmp);
  _tpls = all;
  _byHead = byHead;
  _headless = headless;
}

String? _matchTemplate(String s, int depth) {
  // iç içe (yakalanan parçalarda) yalnız belirgin şablonlar: isimler yanlışlıkla çevrilmesin
  if (_tpls == null) _buildTemplates();
  final cands = <_Tpl>[
    if (s.length >= 2) ...?_byHead![s.substring(0, 2)],
    ..._headless!,
  ]..sort((a, b) => b.longest.length.compareTo(a.longest.length));
  // "Gece Yarısı" gibi büyük harfli isimler kısa şablonlarla ("Gece {}") çevrilmesin
  final nameLike = depth > 0 && RegExp(r'^\p{Lu}[^\s]*( \p{Lu}[^\s]*)+$', unicode: true).hasMatch(s);
  for (final t in cands) {
    if (t.longest.isNotEmpty && !s.contains(t.longest)) continue;
    if (nameLike && t.longest.trim().length < 6) continue;
    final m = t.re.firstMatch(s);
    if (m == null) continue;
    var i = 0;
    // İngilizcede sıra değişebilir: {0} {1} (numaralı) ya da {} (sırayla)
    return t.en.replaceAllMapped(RegExp(r'\{(\d?)\}'), (x) {
      final idx = x.group(1)!.isEmpty ? ++i : int.parse(x.group(1)!) + 1;
      final g = idx <= m.groupCount ? (m.group(idx) ?? '') : '';
      return depth < 2 ? _tr(g, depth + 1) : g;
    });
  }
  return null;
}

bool _looksTurkish(String s) => RegExp(r'[A-Za-zçğıöşüÇĞİÖŞÜ]{2}').hasMatch(s);

String _tr(String s, int depth) {
  if (s.isEmpty || !_looksTurkish(s)) return s;
  final exact = enDict[s];
  if (exact != null) return exact;
  // baş/son boşlukları koru
  final trimmed = s.trim();
  if (trimmed != s && trimmed.isNotEmpty) {
    final inner = _tr(trimmed, depth);
    if (inner != trimmed) return s.replaceFirst(trimmed, inner);
  }
  final t = _matchTemplate(s, depth);
  if (t != null) return t;
  // baştaki emoji / madde işareti / sayı ve sondaki işaretler ayrı: "🎒 Okul açılışı", "1 Yönetmen"
  final pm = _affix.firstMatch(s);
  if (pm != null && (pm.group(1)!.isNotEmpty || pm.group(3)!.isNotEmpty)) {
    final mid = pm.group(2)!;
    final inner = _tr(mid, depth);
    if (inner != mid) return '${pm.group(1)}$inner${pm.group(3)}';
  }
  // birleşik metinler: parça parça
  for (final sep in const ['\n', ' · ', ' — ', ': ', ', ']) {
    if (s.contains(sep)) {
      final parts = s.split(sep);
      final out = parts.map((p) => _tr(p, depth)).toList();
      var changed = false;
      for (int i = 0; i < parts.length; i++) {
        if (parts[i] != out[i]) changed = true;
      }
      if (changed) return out.join(sep);
    }
  }
  return s;
}

/// Türkçe metni seçili dile çevirir (Türkçe modda olduğu gibi döner).
String tr(String s) {
  if (!Lang.en) return s;
  final c = _cache[s];
  if (c != null) return c;
  final r = _tr(s, 0);
  if (_cache.length > 6000) _cache.clear();
  _cache[s] = r;
  return r;
}

