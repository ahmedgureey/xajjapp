import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/core/storage/preferences_store.dart';
import 'package:xajjapp/navigation/app_routes.dart';
import 'package:xajjapp/shared/widgets/widgets.dart';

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
        expect(_key('draft-content'), findsNothing);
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
    testWidgets('shows every section, with the draft ruling and evidence', (
      tester,
    ) async {
      await pumpApp(tester, initialLocation: AppRoutes.step('tamattu_aqabah'));
      expect(_screen('S10'), findsOneWidget);
      expect(find.text('Tallaabada 11 ee 19'), findsOneWidget);
      expect(_key('draft-content'), findsNothing);
      expect(_key('step-day-location'), findsOneWidget);
      for (final String k in [
        'step-actions',
        // Phase 11: takbir with each pebble (dua_tashreeq).
        'step-dua-dua_tashreeq',
        'evidence-h:muslim:1218',
        'step-order-note',
        'step-next',
        'step-previous',
      ]) {
        await _reveal(tester, _key(k));
        expect(_key(k), findsOneWidget, reason: k);
      }
    });

    testWidgets('the preparation step has no ruling or evidence yet', (
      tester,
    ) async {
      await pumpApp(tester, initialLocation: AppRoutes.step('ifrad_prep'));
      // No ruling and no evidence: their headings and boxes are not shown.
      for (final String k in [
        'step-ruling',
        'step-ruling-pending',
        'evidence-pending',
      ]) {
        expect(_key(k), findsNothing, reason: k);
      }
    });

    // The owner asked for no per-school ruling ("Xukunka") section.
    testWidgets('a step has no ruling section', (tester) async {
      await pumpApp(tester, initialLocation: AppRoutes.step('qiran_farewell'));
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -4000));
      await tester.pumpAndSettle();
      expect(_key('step-ruling'), findsNothing);
      expect(find.byType(RulingPositionLine), findsNothing);
      expect(find.text('Xukunka'), findsNothing);
    });

    testWidgets('tawaf duas open with their Quran wording', (tester) async {
      await pumpApp(
        tester,
        initialLocation: AppRoutes.step('tamattu_umrah_tawaf'),
      );
      await _reveal(tester, _key('step-dua-dua_between_corners'));
      await _reveal(tester, _key('step-dua-dua_maqam'));
      await _tap(tester, 'step-dua-dua_maqam');
      expect(_screen('S17'), findsOneWidget);
      // Opened from a step: only this dua, no previous / next buttons.
      expect(_key('dua-previous'), findsNothing);
      expect(_key('dua-next'), findsNothing);
      expect(_key('draft-content'), findsNothing);
      expect(_key('dua-arabic'), findsOneWidget);
      // Phase 11: the evidence is behind an expandable header.
      await _tap(tester, 'dua-evidence');
      await _reveal(tester, _key('evidence-q:2:125'));
      await _reveal(tester, _key('evidence-h:muslim:1218'));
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
      final Finder title = find.text('الْوُقُوفُ بِعَرَفَةَ');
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

    testWidgets('ruling rows show the draft text', (tester) async {
      await pumpApp(tester, initialLocation: AppRoutes.hajjCompare);
      await _reveal(tester, _key('compare-hady-ifrad'));
      expect(
        find.descendant(
          of: _key('compare-hady-ifrad'),
          matching: find.text(
            'Waajib kuma aha; haddii uu gowraco, waa tabarruc.',
          ),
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
      expect(_key('draft-content'), findsNothing);
    });

    testWidgets('choosing a type opens its guide', (tester) async {
      await pumpApp(tester, initialLocation: AppRoutes.hajjCompare);
      await _tap(tester, 'compare-open-ifrad');
      expect(_screen('S08'), findsOneWidget);
      expect(find.text('الإفراد'), findsOneWidget);
    });
  });
}
