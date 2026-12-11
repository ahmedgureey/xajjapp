import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/navigation/app_routes.dart';

import '../helpers/test_app.dart';

Finder _key(String k) => find.byKey(ValueKey(k));

String _count(WidgetTester tester) =>
    tester.widget<Text>(_key('dhikr-count')).data!;

Map<String, Object?> _json(String file) =>
    jsonDecode(File('assets/data/$file').readAsStringSync())
        as Map<String, Object?>;

void main() {
  group('dhikr data', () {
    final List<Map<String, Object?>> dhikr = [
      for (final Object? r in _json('adhkar.json')['records']! as List)
        if ((r! as Map)['categoryId'] == 'tasbih') r as Map<String, Object?>,
    ];
    final Map<String, String> hadith = {
      for (final Map<dynamic, dynamic> r
          in (_json('hadith.json')['records']! as List)
              .cast<Map<dynamic, dynamic>>())
        if (r['arabic'] != null)
          r['id']! as String: (r['arabic']! as Map)['text']! as String,
    };

    test('the counter has many short dhikr', () {
      expect(dhikr.length, greaterThanOrEqualTo(10));
    });

    // Never typed: every dhikr is an exact excerpt of its imported hadith.
    test('each dhikr is cut from the text of its hadith', () {
      for (final Map<String, Object?> d in dhikr) {
        final Map<String, Object?> a = d['arabic']! as Map<String, Object?>;
        final String? source = hadith[a['evidenceId']];
        expect(source, isNotNull, reason: '${d['id']}');
        expect(
          source!.contains(a['text']! as String),
          isTrue,
          reason: '${d['id']}',
        );
        expect(d['translations'], isEmpty, reason: '${d['id']}');
      }
    });
  });

  group('dhikr counter screen', () {
    testWidgets('a tap adds one, with no limit; Start again sets 0', (
      tester,
    ) async {
      await pumpApp(tester, initialLocation: AppRoutes.dhikrCounter);
      expect(_key('screen-S19d'), findsOneWidget);
      expect(_count(tester), '0');
      for (int i = 0; i < 120; i++) {
        await tester.tap(_key('dhikr-tap'), warnIfMissed: false);
      }
      await tester.pump();
      expect(_count(tester), '120');

      await tester.ensureVisible(_key('dhikr-restart'));
      await tester.tap(_key('dhikr-restart'));
      await tester.pump();
      expect(_count(tester), '0');
    });

    testWidgets('next / previous change the dhikr, each keeps its count', (
      tester,
    ) async {
      await pumpApp(tester, initialLocation: AppRoutes.dhikrCounter);
      String position() => tester.widget<Text>(_key('dhikr-position')).data!;
      expect(position(), startsWith('1 / '));
      await tester.tap(_key('dhikr-tap'), warnIfMissed: false);
      await tester.tap(_key('dhikr-tap'), warnIfMissed: false);
      await tester.pump();

      await tester.tap(_key('dhikr-next'));
      await tester.pump();
      expect(position(), startsWith('2 / '));
      expect(_count(tester), '0');

      await tester.tap(_key('dhikr-previous'));
      await tester.pump();
      expect(position(), startsWith('1 / '));
      expect(_count(tester), '2');
    });

    testWidgets('Choose a dhikr opens the list and picks one', (tester) async {
      await pumpApp(tester, initialLocation: AppRoutes.dhikrCounter);
      await tester.tap(_key('dhikr-choose'));
      await tester.pumpAndSettle();
      final Finder option = _key('dhikr-option-dhk_hawqala');
      await tester.scrollUntilVisible(
        option,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(option);
      await tester.pumpAndSettle();
      expect(find.text('La hawla wa la quwwata illa billah'), findsNothing);
      expect(find.text('Laa xawla wa laa quwwata illaa billaah'), findsWidgets);
      // No translation of the dhikr is shown.
      expect(find.text('Turjumaadda macnaha weli lama ansixin.'), findsNothing);
    });
  });
}
