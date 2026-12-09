import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/core/audio/audio_controller.dart';
import 'package:xajjapp/core/content/content_repository.dart';
import 'package:xajjapp/core/content/content_types.dart';
import 'package:xajjapp/core/data/asset_json_loader.dart';
import 'package:xajjapp/core/state/app_scope.dart';
import 'package:xajjapp/core/state/bookmarks_controller.dart';
import 'package:xajjapp/core/state/counter_controller.dart';
import 'package:xajjapp/core/state/guide_session_controller.dart';
import 'package:xajjapp/core/state/settings_controller.dart';
import 'package:xajjapp/core/storage/preferences_store.dart';
import 'package:xajjapp/features/progress/guide_actions.dart';
import 'package:xajjapp/features/progress/ritual_progress.dart';

import '../helpers/fake_audio_engine.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late InMemoryPreferencesStore store;
  late DateTime now;
  late GuideSessionController c;

  setUp(() {
    store = InMemoryPreferencesStore();
    now = DateTime.utc(2027, 5, 1, 6);
    c = GuideSessionController(store, clock: () => now)..load();
  });

  GuideSessionController reload() =>
      GuideSessionController(store, clock: () => now)..load();

  void later([int minutes = 1]) => now = now.add(Duration(minutes: minutes));

  group('sessions', () {
    test('a repeated Umrah is a new session; the first is kept', () async {
      await c.start('umrah', 'umrah_prep');
      await c.toggleCompleted('umrah_prep');
      final String first = c.session!.id;
      later();
      await c.finish();
      expect(c.history.single.id, first);
      later(60 * 24 * 365);
      await c.start('umrah', 'umrah_prep');
      expect(c.session!.id, isNot(first));
      expect(c.session!.completed, isEmpty);
      expect(c.history.single.completed, {'umrah_prep'});
      final GuideSessionController r = reload();
      expect(r.sessions.length, 2);
      expect(r.history.single.id, first);
      expect(r.session!.id, c.session!.id);
    });

    test('session ids are unique even at the same instant', () async {
      final Set<String> ids = {};
      for (final String r in GuidedRituals.all) {
        await c.start(r, '${r}_x');
        ids.add(c.session!.id);
      }
      expect(ids.length, 4);
    });

    test('one open session per ritual; starting it again resumes', () async {
      await c.start('hajj_qiran', 'qiran_prep');
      await c.goTo('qiran_arafah');
      await c.toggleCompleted('qiran_prep');
      final String id = c.session!.id;
      await c.start('umrah', 'umrah_prep');
      expect(c.openFor('hajj_qiran')!.status, GuideStatus.paused);
      await c.start('hajj_qiran', 'qiran_prep');
      expect(c.session!.id, id);
      expect(c.session!.stepId, 'qiran_arafah', reason: 'not restarted');
      expect(c.session!.completed, {'qiran_prep'});
      expect(c.session!.status, GuideStatus.active);
    });

    test('independent rituals never overwrite each other', () async {
      await c.start('hajj_tamattu', 'tamattu_prep');
      await c.toggleCompleted('tamattu_arafah');
      await c.start('hajj_ifrad', 'ifrad_prep');
      await c.toggleCompleted('ifrad_arafah');
      await c.start('umrah', 'umrah_prep');
      await c.toggleCompleted('umrah_tawaf');
      final GuideSessionController r = reload();
      expect(r.openFor('hajj_tamattu')!.completed, {'tamattu_arafah'});
      expect(r.openFor('hajj_ifrad')!.completed, {'ifrad_arafah'});
      expect(r.openFor('umrah')!.completed, {'umrah_tawaf'});
      expect(r.session!.ritual, 'umrah');
    });

    test('reset deletes only the current session', () async {
      await c.start('umrah', 'umrah_prep');
      await c.finish();
      await c.start('umrah', 'umrah_prep');
      await c.toggleCompleted('umrah_prep');
      await c.start('hajj_tamattu', 'tamattu_prep');
      await c.reset();
      expect(c.session, isNull);
      expect(c.openFor('umrah')!.completed, {'umrah_prep'});
      expect(c.history.length, 1);
    });

    test('delete removes one history entry', () async {
      await c.start('umrah', 'umrah_prep');
      await c.finish();
      final String id = c.history.single.id;
      await c.delete(id);
      expect(c.history, isEmpty);
      expect(reload().sessions, isEmpty);
    });

    test(
      'a finished session reopens only if its ritual has none open',
      () async {
        await c.start('umrah', 'umrah_prep');
        await c.finish();
        await c.resume();
        expect(c.session!.status, GuideStatus.active);
        expect(c.session!.finishedAt, isNull);
      },
    );

    test('marking excluded steps: toggles, and completing clears it', () async {
      await c.start('hajj_ifrad', 'ifrad_prep');
      await c.toggleExcluded('ifrad_sacrifice');
      expect(c.session!.excluded, {'ifrad_sacrifice'});
      await c.toggleCompleted('ifrad_sacrifice');
      expect(c.session!.excluded, isEmpty);
      expect(c.session!.completed, {'ifrad_sacrifice'});
      await c.toggleExcluded('ifrad_sacrifice');
      expect(c.session!.completed, isEmpty);
    });

    test('history keeps at most the limit of finished sessions', () async {
      for (int i = 0; i < GuideSessionController.historyLimit + 3; i++) {
        later();
        await c.start('umrah', 'umrah_prep');
        await c.finish();
      }
      expect(c.history.length, GuideSessionController.historyLimit);
    });
  });

  group('learning progress', () {
    test('viewed and studied are kept apart from the guide', () async {
      await c.start('umrah', 'umrah_prep');
      await c.recordLearning('umrah', 'umrah_tawaf');
      await c.recordLearning('umrah', 'umrah_sai');
      await c.toggleStudied('umrah', 'umrah_tawaf');
      expect(c.lessons('umrah').viewed, {'umrah_tawaf', 'umrah_sai'});
      expect(c.lessons('umrah').studied, {'umrah_tawaf'});
      expect(c.session!.completed, isEmpty, reason: 'studying is not doing');
      final GuideSessionController r = reload();
      expect(r.lessons('umrah').studied, {'umrah_tawaf'});
      expect(r.learning!.stepId, 'umrah_sai');
      await r.toggleStudied('umrah', 'umrah_tawaf');
      expect(r.lessons('umrah').studied, isEmpty);
      await r.resetLessons('umrah');
      expect(r.lessons('umrah').viewed, isEmpty);
    });
  });

  group('storage and migration', () {
    test('Phase 12 (schema 1) data migrates, with a backup', () async {
      const String v1 =
          '{"v":1,"mode":"guided","guide":{"ritual":"umrah","status":"paused",'
          '"stepId":"umrah_sai","completed":["umrah_prep","umrah_tawaf"],'
          '"startedAt":"2027-04-01T00:00:00.000Z",'
          '"updatedAt":"2027-04-02T00:00:00.000Z"},'
          '"learning":{"ritual":"hajj_qiran","stepId":"qiran_arafah"}}';
      store = InMemoryPreferencesStore({'guided.v1': v1});
      final GuideSessionController m = reload();
      expect(m.session!.ritual, 'umrah');
      expect(m.session!.stepId, 'umrah_sai');
      expect(m.session!.status, GuideStatus.paused);
      expect(m.session!.completed, {'umrah_prep', 'umrah_tawaf'});
      expect(m.session!.id, startsWith('umrah-'));
      expect(m.mode, AppMode.guided);
      expect(m.learning!.stepId, 'qiran_arafah');
      expect(jsonDecode(store.rawValue('guided.v1.backup')!), jsonDecode(v1));
      await m.goTo('umrah_hair');
      expect(store.readJson('guided.v1')!['v'], 2);
      final GuideSessionController again = reload();
      expect(again.session!.id, m.session!.id, reason: 'id kept after save');
      expect(again.session!.completed, {'umrah_prep', 'umrah_tawaf'});
      expect(
        jsonDecode(store.rawValue('guided.v1.backup')!),
        jsonDecode(v1),
        reason: 'backup written once',
      );
    });

    test('data from a newer schema is shown but never overwritten', () async {
      const String v9 =
          '{"v":9,"currentId":"umrah-1","sessions":[{"id":"umrah-1",'
          '"ritual":"umrah","status":"active","stepId":"umrah_prep",'
          '"completed":["umrah_prep"]}],"future":true}';
      store = InMemoryPreferencesStore({'guided.v1': v9});
      final GuideSessionController m = reload();
      expect(m.readOnly, isTrue);
      expect(m.session!.completed, {'umrah_prep'});
      await m.toggleCompleted('umrah_tawaf');
      expect(store.rawValue('guided.v1'), v9);
    });

    test('invalid sessions are skipped; extra open ones kept as history', () {
      final String raw = jsonEncode({
        'v': 2,
        'currentId': 'a',
        'sessions': [
          {
            'id': 'a',
            'ritual': 'umrah',
            'status': 'active',
            'stepId': 'umrah_prep',
          },
          {'id': 'a', 'ritual': 'umrah', 'status': 'active', 'stepId': 'dup'},
          {
            'id': 'b',
            'ritual': 'umrah',
            'status': 'paused',
            'stepId': 'umrah_sai',
          },
          {'id': 'c', 'ritual': 'zakat', 'status': 'active', 'stepId': 'x'},
          {'id': '', 'ritual': 'umrah', 'stepId': 'x'},
          'junk',
          {
            'id': 'd',
            'ritual': 'hajj_qiran',
            'stepId': 'qiran_prep',
            'completed': [1, 'qiran_prep', ''],
          },
        ],
        'lessons': {
          'umrah': {
            'viewed': ['umrah_prep'],
            'studied': 7,
          },
          'zakat': <String, Object?>{},
        },
      });
      final GuideSessionController m = GuideSessionController(
        InMemoryPreferencesStore({'guided.v1': raw}),
      )..load();
      expect(m.sessions.map((s) => s.id).toSet(), {'a', 'b', 'd'});
      expect(m.session!.id, 'a');
      expect(m.history.single.id, 'b');
      expect(m.openFor('hajj_qiran')!.completed, {'qiran_prep'});
      expect(m.lessons('umrah').viewed, {'umrah_prep'});
      expect(m.lessons('umrah').studied, isEmpty);
    });

    test('a failing store does not lose the in-memory state', () async {
      final GuideSessionController m = GuideSessionController(
        _FailingStore(),
        clock: () => now,
      )..load();
      await m.start('umrah', 'umrah_prep');
      await m.toggleCompleted('umrah_prep');
      expect(m.session!.completed, {'umrah_prep'});
    });
  });

  group('progress calculation (bundled draft content, dev channel)', () {
    late ContentSnapshot content;

    setUpAll(() async {
      content = await ContentRepository(
        AssetJsonLoader(),
        channel: PublicationChannel.dev,
      ).load();
    });

    GuideSession session(
      String ritual, {
      Set<String> done = const {},
      Set<String> excluded = const {},
      String? step,
    }) => GuideSession(
      id: 'x',
      ritual: ritual,
      status: GuideStatus.active,
      stepId: step ?? content.stepsOf(ritual).first.id,
      completed: done,
      excluded: excluded,
      startedAt: now,
      updatedAt: now,
    );

    test('needs come from the content (condition and ruling)', () {
      StepNeed need(String id) =>
          RitualProgress.needOf(content, content.step(id)!.$2);
      expect(need('umrah_tawaf'), StepNeed.required);
      expect(need('umrah_arrival'), StepNeed.optional);
      expect(need('ifrad_sacrifice'), StepNeed.optional);
      expect(need('tamattu_mina8'), StepNeed.optional);
      expect(need('qiran_qudum'), StepNeed.required, reason: 'sunnah/wajib');
      expect(need('qiran_sai_early'), StepNeed.conditional);
      expect(need('tamattu_day13'), StepNeed.conditional);
      expect(need('tamattu_prep'), StepNeed.unclassified);
    });

    test('Umrah: dynamic total, mark and unmark', () {
      final int n = content.stepsOf('umrah').length;
      RitualProgress p = RitualProgress.of(content, session('umrah'));
      expect(p.total, n);
      expect(p.completed, 0);
      expect(p.percent, 0);
      p = RitualProgress.of(
        content,
        session('umrah', done: {'umrah_prep', 'umrah_tawaf'}),
      );
      expect(p.completed, 2);
      expect(p.remaining, n - 2);
      expect(p.percent, ((2 / n) * 100).round());
    });

    test('conditional steps count only once done', () {
      final int n = content.stepsOf('hajj_qiran').length;
      RitualProgress p = RitualProgress.of(content, session('hajj_qiran'));
      expect(p.total, n - 3, reason: 'sai early/late and day 13');
      p = RitualProgress.of(
        content,
        session('hajj_qiran', done: {'qiran_sai_early'}),
      );
      expect(p.total, n - 2);
      expect(p.completed, 1);
    });

    test('optional steps can be left out; required ones cannot', () {
      final int n = content.stepsOf('hajj_ifrad').length - 3;
      final RitualProgress p = RitualProgress.of(
        content,
        session(
          'hajj_ifrad',
          excluded: {'ifrad_sacrifice', 'ifrad_arafah', 'ifrad_prep'},
        ),
      );
      expect(p.total, n - 1, reason: 'only the sunnah sacrifice left out');
      expect(
        p.steps.firstWhere((s) => s.step.id == 'ifrad_arafah').canExclude,
        isFalse,
      );
    });

    test('100% only when every counted step is marked', () {
      final List<String> all = [for (final s in content.stepsOf('umrah')) s.id];
      RitualProgress p = RitualProgress.of(
        content,
        session('umrah', done: all.take(all.length - 1).toSet()),
      );
      expect(p.percent, lessThan(100));
      p = RitualProgress.of(content, session('umrah', done: all.toSet()));
      expect(p.percent, 100);
      expect(p.remaining, 0);
    });

    test('ids no longer in the guide are ignored, not counted', () {
      final RitualProgress p = RitualProgress.of(
        content,
        session('umrah', done: {'umrah_removed_step'}, step: 'gone'),
      );
      expect(p.completed, 0);
      expect(p.current, isNull);
    });

    test('learning progress counts only studied guide steps', () {
      final LearningProgress lp = LearningProgress.of(
        content,
        'umrah',
        const LessonProgress(
          viewed: {'umrah_prep', 'umrah_tawaf', 'other'},
          studied: {'umrah_tawaf', 'other'},
        ),
      );
      expect(lp.viewed, 2);
      expect(lp.studied, 1);
      expect(lp.total, content.stepsOf('umrah').length);
    });

    test(
      'production: draft guides are hidden, so nothing is counted',
      () async {
        final ContentSnapshot prod = await ContentRepository(
          AssetJsonLoader(),
          channel: PublicationChannel.prod,
        ).load();
        expect(prod.stepsOf('umrah'), isEmpty);
      },
    );
  });

  group('counters and sessions', () {
    late AppServices s;

    setUp(() {
      final AssetJsonLoader loader = AssetJsonLoader();
      s = AppServices(
        settings: SettingsController(store)..load(),
        jsonLoader: loader,
        store: store,
        content: ContentRepository(loader),
        bookmarks: BookmarksController(store)..load(),
        audio: AudioController(FakeAudioEngine.new),
        guide: c,
        counters: CounterController(
          store,
          clock: () => now,
          debounce: Duration.zero,
        )..load(),
      );
    });

    const CounterRef tawaf = CounterRef(
      CounterType.tawaf,
      ritual: 'umrah',
      stepId: 'umrah_tawaf',
    );

    test(
      'finishing keeps the counts; a new Umrah starts counters at 0',
      () async {
        await GuideActions.start(s, 'umrah', 'umrah_prep');
        for (int i = 0; i < 7; i++) {
          await s.counters.increment(tawaf);
        }
        expect(c.session!.completed, isEmpty, reason: '7/7 marks nothing');
        later();
        await GuideActions.finish(s);
        expect(c.history.single.counters, {'tawaf:umrah_tawaf': 7});
        later(60 * 24 * 300);
        await GuideActions.start(s, 'umrah', 'umrah_prep');
        expect(s.counters.session(tawaf).count, 0);
        expect(c.history.single.counters['tawaf:umrah_tawaf'], 7);
      },
    );

    test('counts made after a finish are kept for the next session', () async {
      await GuideActions.start(s, 'umrah', 'umrah_prep');
      await GuideActions.finish(s);
      later();
      await s.counters.increment(tawaf);
      later();
      await GuideActions.start(s, 'umrah', 'umrah_prep');
      expect(s.counters.session(tawaf).count, 1);
    });

    test('resuming an open session never clears counters', () async {
      await GuideActions.start(s, 'umrah', 'umrah_prep');
      await s.counters.increment(tawaf);
      await GuideActions.start(s, 'hajj_tamattu', 'tamattu_prep');
      await GuideActions.start(s, 'umrah', 'umrah_prep');
      expect(s.counters.session(tawaf).count, 1);
    });
  });
}

class _FailingStore implements PreferencesStore {
  @override
  Map<String, Object?>? readJson(String key) => null;

  @override
  Future<void> writeJson(String key, Map<String, Object?> value) async =>
      throw StateError('disk full');

  @override
  Future<void> remove(String key) async {}

  @override
  Future<void> clear() async {}
}
