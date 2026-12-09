import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/core/state/guide_session_controller.dart';
import 'package:xajjapp/core/storage/preferences_store.dart';

void main() {
  late InMemoryPreferencesStore store;
  late GuideSessionController c;

  setUp(() {
    store = InMemoryPreferencesStore();
    c = GuideSessionController(store, clock: () => DateTime.utc(2027, 5, 1))
      ..load();
  });

  GuideSessionController reload() => GuideSessionController(store)..load();

  test('fresh install: no guide, learning mode', () {
    expect(c.session, isNull);
    expect(c.hasOpenGuide, isFalse);
    expect(c.mode, AppMode.learning);
    expect(c.learning, isNull);
  });

  test('start opens an active guide at the first step, nothing done', () async {
    await c.start('hajj_tamattu', 'tamattu_prep');
    expect(c.session!.ritual, 'hajj_tamattu');
    expect(c.session!.stepId, 'tamattu_prep');
    expect(c.session!.status, GuideStatus.active);
    expect(c.session!.completed, isEmpty);
    expect(c.mode, AppMode.guided);
  });

  test('moving between steps never marks a step completed', () async {
    await c.start('umrah', 'umrah_prep');
    for (final String id in ['umrah_miqat', 'umrah_ihram', 'umrah_tawaf']) {
      await c.goTo(id);
    }
    await c.goTo('umrah_prep'); // back again: any order is allowed
    expect(c.session!.stepId, 'umrah_prep');
    expect(c.session!.completed, isEmpty);
    expect(reload().session!.completed, isEmpty);
  });

  test('mark and unmark a step; mirrored into progress.v1', () async {
    await c.start('umrah', 'umrah_prep');
    await c.toggleCompleted('umrah_prep');
    expect(c.session!.completed, {'umrah_prep'});
    expect(store.readJson('progress.v1'), {
      'v': 1,
      'rituals': {
        'umrah': {'umrah_prep': 'done'},
      },
    });
    await c.toggleCompleted('umrah_prep');
    expect(c.session!.completed, isEmpty);
    expect(
      (store.readJson('progress.v1')!['rituals'] as Map)['umrah'],
      <String, Object?>{},
    );
  });

  test('state survives a restart (stable step IDs)', () async {
    await c.start('hajj_qiran', 'qiran_prep');
    await c.goTo('qiran_arafah');
    await c.toggleCompleted('qiran_prep');
    await c.pause();
    final GuideSessionController r = reload();
    expect(r.session!.ritual, 'hajj_qiran');
    expect(r.session!.stepId, 'qiran_arafah');
    expect(r.session!.completed, {'qiran_prep'});
    expect(r.session!.status, GuideStatus.paused);
    expect(r.mode, AppMode.guided);
  });

  test('pause, resume and finish change only the status', () async {
    await c.start('umrah', 'umrah_prep');
    await c.pause();
    expect(c.session!.status, GuideStatus.paused);
    expect(c.hasOpenGuide, isTrue);
    await c.resume();
    expect(c.session!.status, GuideStatus.active);
    await c.finish();
    expect(c.session!.status, GuideStatus.completed);
    expect(c.hasOpenGuide, isFalse);
    expect(c.session!.completed, isEmpty, reason: 'finishing marks nothing');
  });

  test('reset removes the guide and its progress', () async {
    await c.start('hajj_ifrad', 'ifrad_prep');
    await c.toggleCompleted('ifrad_prep');
    await c.reset();
    expect(c.session, isNull);
    expect(c.mode, AppMode.learning);
    expect((store.readJson('progress.v1')!['rituals'] as Map), isEmpty);
    expect(reload().session, isNull);
  });

  test('starting another ritual pauses and keeps the first one', () async {
    await c.start('umrah', 'umrah_prep');
    await c.toggleCompleted('umrah_prep');
    await c.start('hajj_tamattu', 'tamattu_prep');
    expect(c.session!.ritual, 'hajj_tamattu');
    expect(c.session!.completed, isEmpty);
    expect(c.openFor('umrah')!.status, GuideStatus.paused);
    expect(c.openFor('umrah')!.completed, {'umrah_prep'});
    final Map<String, Object?> rituals =
        store.readJson('progress.v1')!['rituals'] as Map<String, Object?>;
    expect(rituals['umrah'], {'umrah_prep': 'done'});
  });

  test('learning position is kept apart from the guide', () async {
    await c.start('umrah', 'umrah_prep');
    await c.recordLearning('umrah', 'umrah_sai');
    expect(c.learning!.stepId, 'umrah_sai');
    expect(c.mode, AppMode.learning);
    expect(c.session!.stepId, 'umrah_prep', reason: 'guide not moved');
    expect(c.session!.completed, isEmpty, reason: 'reading is not done');
    expect(reload().learning!.ritual, 'umrah');
  });

  test('corrupt or unknown stored data is ignored', () {
    for (final String raw in [
      'not json',
      '{"v":1,"guide":{"ritual":"zakat","stepId":"x"}}',
      '{"v":1,"guide":{"ritual":"umrah"}}',
      '{"v":1,"guide":"x","learning":{"ritual":"umrah"}}',
    ]) {
      final GuideSessionController r = GuideSessionController(
        InMemoryPreferencesStore({'guided.v1': raw}),
      )..load();
      expect(r.session, isNull, reason: raw);
      expect(r.learning, isNull, reason: raw);
    }
  });

  test('stored JSON shape (schema 2)', () async {
    await c.start('umrah', 'umrah_prep');
    final Map<String, Object?> json = store.readJson('guided.v1')!;
    expect(json['v'], 2);
    expect(json['mode'], 'guided');
    final String id = c.session!.id;
    expect(json['currentId'], id);
    expect(json['sessions'], [
      {
        'id': id,
        'ritual': 'umrah',
        'status': 'active',
        'stepId': 'umrah_prep',
        'completed': <String>[],
        'excluded': <String>[],
        'startedAt': '2027-05-01T00:00:00.000Z',
        'updatedAt': '2027-05-01T00:00:00.000Z',
        'finishedAt': null,
        'counters': <String, int>{},
      },
    ]);
    expect(id, startsWith('umrah-'));
    expect(jsonEncode(json), isNot(contains('location')));
  });
}
