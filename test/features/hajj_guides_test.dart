import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/core/storage/preferences_store.dart';
import 'package:xajjapp/navigation/app_routes.dart';

import '../helpers/test_app.dart';

Finder _screen(String id) => find.byKey(ValueKey('screen-$id'));
Finder _key(String k) => find.byKey(ValueKey(k));

InMemoryPreferencesStore _locale(String code) =>
    InMemoryPreferencesStore({'settings.v1': '{"v":1,"locale":"$code"}'});

Future<void> _reveal(WidgetTester tester, Finder f) async {
  if (f.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      f,
      300,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String key) async {
  await _reveal(tester, _key(key));
  await tester.tap(_key(key));
  await tester.pumpAndSettle();
}

void main() {
  group('Hajj type guides', () {
    for (final (String type, String own, String absent) in [
      ('tamattu', 'tamattu_umrah_tawaf', 'tamattu_qudum'),
      ('qiran', 'qiran_qudum', 'qiran_umrah_tawaf'),
      ('ifrad', 'ifrad_sacrifice', 'ifrad_hady'),
    ]) {
      testWidgets('$type lists its own sequence', (tester) async {
        await pumpApp(tester, initialLocation: AppRoutes.hajjType(type));
        expect(_screen('S08'), findsOneWidget);
        expect(_key('draft-content'), findsOneWidget);
        expect(_key('guide-intro'), findsOneWidget);
        await _reveal(tester, _key('step-$own'));
        expect(_key('step-$own'), findsOneWidget);
        await _reveal(tester, _key('step-${type}_farewell'));
        expect(_key('step-$absent'), findsNothing);
      });
    }

    testWidgets('timeline shows the days', (tester) async {
      await pumpApp(tester, initialLocation: AppRoutes.hajjType('qiran'));
      await _reveal(tester, _key('section-day9'));
      expect(find.text('9ka Dul-Xijjah'), findsOneWidget);
    });

    testWidgets('a step opens from the list', (tester) async {
      await pumpApp(tester, initialLocation: AppRoutes.hajjType('ifrad'));
      await _tap(tester, 'step-ifrad_arafah');
      expect(_screen('S10'), findsOneWidget);
      expect(find.text('Istaagga Carafo'), findsOneWidget);
    });
  });

  group('Hajj step detail', () {
    testWidgets('shows every section, with pending states', (tester) async {
      await pumpApp(tester, initialLocation: AppRoutes.step('tamattu_aqabah'));
      expect(_screen('S10'), findsOneWidget);
      expect(find.text('Tallaabada 11 ee 19'), findsOneWidget);
      expect(_key('draft-content'), findsOneWidget);
      expect(_key('step-day-location'), findsOneWidget);
      for (final String k in [
        'step-actions',
        'step-duas-pending',
        'step-ruling-pending',
        'evidence-pending',
        'step-order-note',
        'step-next',
        'step-previous',
      ]) {
        await _reveal(tester, _key(k));
        expect(_key(k), findsOneWidget, reason: k);
      }
    });

    testWidgets('previous and next stay inside the type', (tester) async {
      await pumpApp(tester, initialLocation: AppRoutes.step('qiran_prep'));
      expect(_key('step-previous'), findsNothing);
      await _tap(tester, 'step-next');
      expect(find.text('Ixraamka Xajka iyo Cumrada'), findsOneWidget);
      await _tap(tester, 'step-next');
      expect(find.text('Dawaafka Imaatinka (Qudum)'), findsOneWidget);
      await _tap(tester, 'step-previous');
      expect(find.text('Ixraamka Xajka iyo Cumrada'), findsOneWidget);
    });

    testWidgets('last step has no next', (tester) async {
      await pumpApp(tester, initialLocation: AppRoutes.step('ifrad_farewell'));
      await _reveal(tester, _key('step-previous'));
      expect(_key('step-next'), findsNothing);
    });

    testWidgets('a conditional step says when it applies', (tester) async {
      await pumpApp(tester, initialLocation: AppRoutes.step('ifrad_day13'));
      expect(_key('step-condition'), findsOneWidget);
    });

    testWidgets('English', (tester) async {
      await pumpApp(
        tester,
        store: _locale('en'),
        initialLocation: AppRoutes.step('tamattu_arafah'),
      );
      expect(find.text('Standing at Arafah'), findsOneWidget);
      expect(find.text('Step 9 of 19'), findsOneWidget);
    });

    testWidgets('Arabic is right-to-left', (tester) async {
      await pumpApp(
        tester,
        store: _locale('ar'),
        initialLocation: AppRoutes.step('tamattu_arafah'),
      );
      final Finder title = find.text('الوقوف بعرفة');
      expect(title, findsOneWidget);
      expect(directionOf(tester, title), TextDirection.rtl);
    });
  });

  group('Hajj comparison', () {
    testWidgets('opens from the Hajj guide and lists every row', (
      tester,
    ) async {
      await pumpApp(tester, initialLocation: AppRoutes.hajj);
      await _tap(tester, 'link-compare');
      expect(_screen('S08c'), findsOneWidget);
      for (final String row in [
        'intention',
        'ihram',
        'umrah',
        'tawaf',
        'sai',
        'hady',
        'sequence',
      ]) {
        await _reveal(tester, _key('compare-row-$row'));
        expect(_key('compare-$row-tamattu'), findsOneWidget, reason: row);
        expect(_key('compare-$row-qiran'), findsOneWidget, reason: row);
        expect(_key('compare-$row-ifrad'), findsOneWidget, reason: row);
      }
    });

    testWidgets('rulings show as pending, never filled in', (tester) async {
      await pumpApp(tester, initialLocation: AppRoutes.hajjCompare);
      await _reveal(tester, _key('compare-hady-ifrad'));
      expect(
        find.descendant(
          of: _key('compare-hady-ifrad'),
          matching: find.text('Xukunka waxaa sugaya dib-u-eegista culimada.'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('descriptive rows show the draft text of each type', (
      tester,
    ) async {
      await pumpApp(tester, initialLocation: AppRoutes.hajjCompare);
      await _reveal(tester, _key('compare-umrah-tamattu'));
      expect(
        find.descendant(
          of: _key('compare-umrah-tamattu'),
          matching: find.text('Cumro buuxda ayaa Xajka ka horraysa.'),
        ),
        findsOneWidget,
      );
      expect(_key('draft-content'), findsOneWidget);
    });

    testWidgets('choosing a type opens its guide', (tester) async {
      await pumpApp(tester, initialLocation: AppRoutes.hajjCompare);
      await _tap(tester, 'compare-open-ifrad');
      expect(_screen('S08'), findsOneWidget);
      expect(find.text('الإفراد'), findsOneWidget);
    });
  });
}
