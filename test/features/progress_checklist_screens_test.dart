import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:xajjapp/core/state/app_scope.dart';
import 'package:xajjapp/core/state/guide_session_controller.dart';
import 'package:xajjapp/core/storage/preferences_store.dart';
import 'package:xajjapp/navigation/app_routes.dart';

import '../helpers/test_app.dart';

Finder _key(String k) => find.byKey(ValueKey(k));
Finder _screen(String id) => find.byKey(ValueKey('screen-$id'));

Map<String, Object?> _session(
  String id,
  String ritual,
  String step, {
  String status = 'active',
  List<String> done = const [],
  List<String> excluded = const [],
  String? finishedAt,
  Map<String, int> counters = const {},
}) => {
  'id': id,
  'ritual': ritual,
  'status': status,
  'stepId': step,
  'completed': done,
  'excluded': excluded,
  'startedAt': '2027-05-01T00:00:00.000Z',
  'updatedAt': finishedAt ?? '2027-05-02T00:00:00.000Z',
  'finishedAt': finishedAt,
  'counters': counters,
};

String _guided(List<Map<String, Object?>> sessions, {String? current}) =>
    jsonEncode({
      'v': 2,
      'mode': 'guided',
      'currentId': current,
      'sessions': sessions,
    });

Future<void> _reveal(WidgetTester tester, Finder f) async {
  final Finder list = find.byType(Scrollable).first;
  if (f.evaluate().isEmpty) {
    // Lazy lists build only what is near the screen: look up, then down.
    try {
      await tester.scrollUntilVisible(
        f,
        -200,
        scrollable: list,
        maxScrolls: 30,
      );
    } on StateError {
      await tester.scrollUntilVisible(f, 200, scrollable: list, maxScrolls: 60);
    }
  }
  await Scrollable.ensureVisible(tester.element(f), alignment: 0.5);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String key) async {
  await _reveal(tester, _key(key));
  await tester.tap(_key(key));
  await tester.pumpAndSettle();
}

void main() {
  group('progress dashboard', () {
    testWidgets('no session: hint and a way to start', (tester) async {
      await pumpApp(tester, initialLocation: AppRoutes.progress);
      expect(_screen('S22'), findsOneWidget);
      expect(_key('progress-empty'), findsOneWidget);
      expect(_key('progress-no-validity'), findsOneWidget);
      await _tap(tester, 'progress-start');
      expect(_screen('S13a'), findsOneWidget);
    });

    testWidgets('current session: type, percent, counts, step, continue', (
      tester,
    ) async {
      final AppServices s = await pumpApp(
        tester,
        store: InMemoryPreferencesStore({
          'guided.v1': _guided([
            _session(
              'u1',
              'umrah',
              'umrah_tawaf',
              status: 'paused',
              done: ['umrah_prep', 'umrah_miqat'],
            ),
          ], current: 'u1'),
        }),
        initialLocation: AppRoutes.progress,
      );
      expect(tester.widget<Text>(_key('progress-ritual')).data, 'Cumrada');
      expect(
        find.text('2 ka mid ah 8 tallaabo ayaa la calaamadeeyay'),
        findsOneWidget,
      );
      expect(find.text('25%'), findsOneWidget);
      expect(find.textContaining('Tallaabada hadda: '), findsOneWidget);
      expect(find.text('La hakiyay'), findsOneWidget);
      // Counters of this ritual are listed apart from the steps.
      await _reveal(tester, _key('progress-counter-umrah_tawaf'));
      await _tap(tester, 'progress-continue');
      expect(_screen('S13'), findsOneWidget);
      expect(s.guide.session!.status, GuideStatus.active);
      expect(s.guide.session!.completed, {'umrah_prep', 'umrah_miqat'});
    });

    testWidgets('mark, unmark and leave out steps by hand', (tester) async {
      final AppServices s = await pumpApp(
        tester,
        store: InMemoryPreferencesStore({
          'guided.v1': _guided([
            _session('u1', 'umrah', 'umrah_prep'),
          ], current: 'u1'),
        }),
        initialLocation: AppRoutes.progressSteps,
      );
      expect(_screen('S22b'), findsOneWidget);
      await _tap(tester, 'progress-step-umrah_tawaf');
      expect(s.guide.session!.completed, {'umrah_tawaf'});
      await _reveal(tester, _key('progress-counts'));
      expect(
        find.text('1 ka mid ah 8 tallaabo ayaa la calaamadeeyay'),
        findsOneWidget,
      );
      await _tap(tester, 'progress-step-umrah_tawaf');
      expect(s.guide.session!.completed, isEmpty);
      // The arrival step is sunnah in every school (draft): it may be left
      // out; the tawaf may not.
      expect(_key('progress-exclude-umrah_tawaf'), findsNothing);
      await _tap(tester, 'progress-exclude-umrah_arrival');
      expect(s.guide.session!.excluded, {'umrah_arrival'});
      await _reveal(tester, _key('progress-counts'));
      expect(
        find.text('0 ka mid ah 7 tallaabo ayaa la calaamadeeyay'),
        findsOneWidget,
      );
    });

    testWidgets('reset asks first and deletes only this session', (
      tester,
    ) async {
      final AppServices s = await pumpApp(
        tester,
        store: InMemoryPreferencesStore({
          'guided.v1': _guided([
            _session('u1', 'umrah', 'umrah_prep', done: ['umrah_prep']),
            _session('q1', 'hajj_qiran', 'qiran_prep', status: 'paused'),
          ], current: 'u1'),
        }),
        initialLocation: AppRoutes.progress,
      );
      await _reveal(tester, _key('progress-open-hajj_qiran'));
      await _tap(tester, 'progress-reset');
      await tester.tap(find.text('Ka noqo'));
      await tester.pumpAndSettle();
      expect(s.guide.session!.id, 'u1');
      await _tap(tester, 'progress-reset');
      await tester.tap(find.text('Tirtir').last);
      await tester.pumpAndSettle();
      expect(s.guide.session, isNull);
      expect(s.guide.openFor('hajj_qiran'), isNotNull);
    });

    testWidgets('history of finished sessions; delete asks first', (
      tester,
    ) async {
      final AppServices s = await pumpApp(
        tester,
        store: InMemoryPreferencesStore({
          'guided.v1': _guided([
            _session(
              'old',
              'umrah',
              'umrah_hair',
              status: 'completed',
              done: ['umrah_tawaf'],
              finishedAt: '2026-03-10T08:00:00.000Z',
              counters: {'tawaf:umrah_tawaf': 7},
            ),
          ]),
        }),
        initialLocation: AppRoutes.progress,
      );
      await _reveal(tester, _key('progress-history-old'));
      expect(find.text('La xiray 2026-03-10'), findsOneWidget);
      expect(find.textContaining('1 tirin waa la kaydiyay'), findsOneWidget);
      await tester.tap(_key('progress-delete-old'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tirtir').last);
      await tester.pumpAndSettle();
      expect(s.guide.history, isEmpty);
      expect(_key('progress-history-empty'), findsOneWidget);
    });

    testWidgets('Phase 12 data is migrated and shown', (tester) async {
      await pumpApp(
        tester,
        store: InMemoryPreferencesStore({
          'guided.v1':
              '{"v":1,"mode":"guided","guide":{"ritual":"hajj_tamattu",'
              '"status":"active","stepId":"tamattu_arafah",'
              '"completed":["tamattu_prep"]}}',
        }),
        initialLocation: AppRoutes.progress,
      );
      expect(find.text('Xajka Tamattuc'), findsWidgets);
      expect(find.textContaining('1 ka mid ah'), findsOneWidget);
    });
  });

  group('learning progress', () {
    testWidgets('mark as studied; separate from the guide', (tester) async {
      final AppServices s = await pumpApp(
        tester,
        store: InMemoryPreferencesStore({
          'guided.v1': _guided([
            _session('u1', 'umrah', 'umrah_prep'),
          ], current: 'u1'),
        }),
        initialLocation: AppRoutes.step('umrah_sai'),
      );
      await _tap(tester, 'learning-studied');
      expect(s.guide.lessons('umrah').studied, {'umrah_sai'});
      expect(s.guide.session!.completed, isEmpty);
      GoRouter.of(tester.element(_screen('S10'))).go(AppRoutes.progress);
      await tester.pumpAndSettle();
      await _reveal(tester, _key('progress-learning-umrah'));
      expect(find.textContaining('1 / 8 la bartay'), findsOneWidget);
    });
  });

  group('Home continue', () {
    testWidgets('shows ritual, step and percent; one tap resumes', (
      tester,
    ) async {
      final AppServices s = await pumpApp(
        tester,
        store: InMemoryPreferencesStore({
          'guided.v1': _guided([
            _session(
              'u1',
              'umrah',
              'umrah_sai',
              status: 'paused',
              done: ['umrah_prep', 'umrah_miqat'],
            ),
          ], current: 'u1'),
        }),
        initialLocation: AppRoutes.home,
      );
      await _reveal(tester, _key('home-continue-guide'));
      final Finder card = _key('home-continue-guide');
      expect(
        find.descendant(of: card, matching: find.textContaining('25%')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: card,
          matching: find.textContaining('Tallaabada hadda'),
        ),
        findsOneWidget,
      );
      await tester.tap(card);
      await tester.pumpAndSettle();
      expect(_screen('S13'), findsOneWidget);
      expect(s.guide.session!.stepId, 'umrah_sai');
      expect(s.guide.session!.completed, {'umrah_prep', 'umrah_miqat'});
    });

    testWidgets('hidden when there is no active session', (tester) async {
      await pumpApp(
        tester,
        store: InMemoryPreferencesStore({
          'guided.v1': _guided([
            _session(
              'old',
              'umrah',
              'umrah_hair',
              status: 'completed',
              finishedAt: '2026-01-01T00:00:00.000Z',
            ),
          ]),
        }),
        initialLocation: AppRoutes.home,
      );
      expect(_key('home-continue-guide'), findsNothing);
    });
  });

  group('travel checklist', () {
    testWidgets('check items, see the percentage, saved', (tester) async {
      final AppServices s = await pumpApp(
        tester,
        initialLocation: AppRoutes.checklist,
      );
      expect(_screen('S21'), findsOneWidget);
      expect(_key('checklist-official-note'), findsOneWidget);
      expect(_key('checklist-practical-note'), findsOneWidget);
      expect(find.text('0 ka mid ah 28 ayaa diyaar ah'), findsOneWidget);
      await _tap(tester, 'checklist-item-chk_passport');
      expect(s.checklist.isChecked('chk_passport'), isTrue);
      expect((s.store.readJson('checklist.v1')!['checked']! as List), [
        'chk_passport',
      ]);
      await _reveal(tester, _key('checklist-counts'));
      expect(find.text('1 ka mid ah 28 ayaa diyaar ah'), findsOneWidget);
      expect(find.text('27 shay ayaa haray'), findsOneWidget);
    });

    testWidgets('filter by category and hide completed', (tester) async {
      final AppServices s = await pumpApp(
        tester,
        initialLocation: AppRoutes.checklist,
      );
      await s.checklist.toggle('chk_phone');
      await tester.pumpAndSettle();
      await _tap(tester, 'checklist-filter-devices');
      expect(_key('checklist-item-chk_passport'), findsNothing);
      await _reveal(tester, _key('checklist-item-chk_charger'));
      await _tap(tester, 'checklist-hide-done');
      expect(_key('checklist-item-chk_phone'), findsNothing);
      expect(_key('checklist-item-chk_charger'), findsOneWidget);
      expect(s.checklist.hideCompleted, isTrue);
    });

    testWidgets('add, edit and delete a custom item', (tester) async {
      final AppServices s = await pumpApp(
        tester,
        initialLocation: AppRoutes.checklist,
      );
      await _tap(tester, 'checklist-filter-devices');
      await _tap(tester, 'checklist-add');
      expect(
        tester.widget<FilledButton>(_key('checklist-save')).onPressed,
        isNull,
        reason: 'empty text cannot be saved',
      );
      await tester.enterText(_key('checklist-text-field'), 'Headphones');
      await tester.pumpAndSettle();
      await tester.tap(_key('checklist-save'));
      await tester.pumpAndSettle();
      final String id = s.checklist.custom.single.id;
      expect(s.checklist.custom.single.category, 'devices');
      await _reveal(tester, _key('checklist-item-$id'));
      expect(find.text('Headphones'), findsOneWidget);
      await tester.tap(_key('checklist-menu-$id'));
      await tester.pumpAndSettle();
      await tester.tap(_key('checklist-edit-$id'));
      await tester.pumpAndSettle();
      await tester.enterText(_key('checklist-text-field'), 'Earphones');
      await tester.tap(_key('checklist-save'));
      await tester.pumpAndSettle();
      expect(s.checklist.custom.single.text, 'Earphones');
      await tester.tap(_key('checklist-menu-$id'));
      await tester.pumpAndSettle();
      await tester.tap(_key('checklist-delete-$id'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tirtir').last);
      await tester.pumpAndSettle();
      expect(s.checklist.custom, isEmpty);
    });

    testWidgets('reset asks first', (tester) async {
      final AppServices s = await pumpApp(
        tester,
        store: InMemoryPreferencesStore({
          'checklist.v1': '{"v":1,"checked":["chk_passport","chk_phone"]}',
        }),
        initialLocation: AppRoutes.checklist,
      );
      await _tap(tester, 'checklist-reset');
      await tester.tap(find.text('Ka noqo'));
      await tester.pumpAndSettle();
      expect(s.checklist.checked.length, 2);
      await _tap(tester, 'checklist-reset');
      await tester.tap(find.text('Dib u bilow').last);
      await tester.pumpAndSettle();
      expect(s.checklist.checked, isEmpty);
    });
  });

  for (final (String locale, String theme) in [
    ('ar', 'dark'),
    ('en', 'light'),
  ]) {
    testWidgets('checklist and progress in $locale / $theme', (tester) async {
      final AppServices s = await pumpApp(
        tester,
        store: InMemoryPreferencesStore({
          'settings.v1':
              '{"v":1,"locale":"$locale","theme":"$theme","onboarded":true}',
          'guided.v1': _guided([
            _session('u1', 'umrah', 'umrah_prep', done: ['umrah_prep']),
          ], current: 'u1'),
        }),
        initialLocation: AppRoutes.checklist,
      );
      expect(
        directionOf(tester, _key('checklist-summary')),
        locale == 'ar' ? TextDirection.rtl : TextDirection.ltr,
      );
      expect(tester.takeException(), isNull);
      GoRouter.of(tester.element(_screen('S21'))).go(AppRoutes.progress);
      await tester.pumpAndSettle();
      expect(_key('progress-current'), findsOneWidget);
      expect(tester.takeException(), isNull);
      expect(s.guide.session!.completed, {'umrah_prep'});
    });
  }

  testWidgets('checklist and step marking are accessible', (tester) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await pumpApp(tester, initialLocation: AppRoutes.checklist);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await _reveal(tester, _key('checklist-item-chk_passport'));
    expect(
      tester.getSemantics(_key('checklist-item-chk_passport')),
      isSemantics(hasCheckedState: true, isChecked: false),
    );
    handle.dispose();
  });
}
