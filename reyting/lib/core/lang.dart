import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Oyun dili. Varsayılan Türkçe; Ayarlar'dan İngilizceye geçilir.
/// Kaynak metinler Türkçe yazılır; İngilizce modda gösterilirken [tr] ile çevrilir.
class Lang {
  static final ValueNotifier<String> code = ValueNotifier('tr');
  static bool get en => code.value == 'en';
  static const _key = 'lang';

  /// Dil değişince (çeviri önbelleği temizlenir)
  static void Function()? onChange;

  static Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      code.value = p.getString(_key) ?? 'tr';
    } catch (_) {}
  }

  static Future<void> set(String c) async {
    if (c == code.value) return;
    onChange?.call();
    code.value = c;
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(_key, c);
    } catch (_) {}
  }
}

