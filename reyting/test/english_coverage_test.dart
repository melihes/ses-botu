// İngilizce modda her sayfayı açar, ekranda kalan Türkçe yazıları toplar.
// EN=1 flutter test test/english_coverage_test.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reyting/core/i18n.dart';
import 'package:reyting/core/sfx.dart';
import 'package:reyting/core/theme.dart';
import 'package:reyting/ui/shell.dart';
import 'package:reyting/ui/widgets/common.dart';

import 'ui_monkey_test.dart' show loadFonts, richGame;

final _turkish = RegExp(r'[çğıöşüÇĞİÖŞÜ]|\b(ve|bir|için|ile|gün|yok|kanal|program)\b', caseSensitive: false);

void main() {
  Sfx.enabled = false;
  setUpAll(loadFonts);
  final left = <String, Set<String>>{};
  for (final page in PageId.values) {
    testWidgets('en ${page.name}', (t) async {
      if (Platform.environment['EN'] != '1') return;
      Lang.code.value = 'en';
      addTearDown(() => Lang.code.value = 'tr');
      t.view.physicalSize = const Size(915, 412);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final old = FlutterError.onError;
      FlutterError.onError = (_) {};
      addTearDown(() => FlutterError.onError = old);
      late final g;
      await t.runAsync(() async => g = await richGame());
      await t.pumpWidget(GameScope(
        game: g,
        child: MaterialApp(theme: buildTheme(), home: Shell(initial: page)),
      ));
      await t.pump(const Duration(milliseconds: 400));
      void collect() {
        for (final e in find.byType(Text).evaluate()) {
          final w = e.widget as Text;
          final s = w.data ?? w.textSpan?.toPlainText() ?? '';
          if (_turkish.hasMatch(s)) (left[page.name] ??= {}).add(s.replaceAll('\n', ' ⏎ '));
        }
      }
      collect();
      // sekmeler ve kartlardaki ilk birkaç düğmeye bas (pencereler de taransın)
      final taps = find.byWidgetPredicate((w) => w is InkWell || w is GestureDetector).evaluate().take(12).toList();
      for (final e in taps) {
        try {
          await t.tap(find.byWidget(e.widget).first, warnIfMissed: false);
          await t.pump(const Duration(milliseconds: 300));
          collect();
          final nav = Navigator.of(t.element(find.byType(Shell)));
          while (nav.canPop()) {
            nav.pop();
            await t.pump(const Duration(milliseconds: 100));
          }
        } catch (_) {}
      }
      g.dispose();
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 1));
    });
  }
  tearDownAll(() {
    final all = <String>{for (final v in left.values) ...v};
    File('/tmp/claude-0/-home-user-ses-botu/d1614294-b2e5-5584-9d98-eb928e63445d/scratchpad/en_left.txt')
        .writeAsStringSync([for (final e in left.entries) '## ${e.key}\n${e.value.join('\n')}'].join('\n\n'));
    // ignore: avoid_print
    print('Çevrilmemiş: ${all.length}');
  });
}
