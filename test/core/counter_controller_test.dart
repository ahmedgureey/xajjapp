import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/core/state/counter_controller.dart';
import 'package:xajjapp/core/storage/preferences_store.dart';

const CounterRef umrahTawaf = CounterRef(
  CounterType.tawaf,
  ritual: 'umrah',
  stepId: 'umrah_tawaf',
);
const CounterRef umrahSai = CounterRef(
  CounterType.sai,
  ritual: 'umrah',
  stepId: 'umrah_sai',
);
const CounterRef tamattuIfadah = CounterRef(
  CounterType.tawaf,
  ritual: 'hajj_tamattu',
  stepId: 'tamattu_ifadah',
);

void main() {
  late InMemoryPreferencesStore store;
  late DateTime now;
  late CounterController c;

  setUp(() {
    store = InMemoryPreferencesStore();
    now = DateTime.utc(2027, 5, 1, 6);
    c = CounterController(store, clock: () => now)..load();
  });

  Future<IncrementResult> tap(CounterRef r) {
    now = now.add(const Duration(seconds: 2));
    return c.increment(r);
  }

  CounterController reload() =>
      CounterController(store, clock: () => now)..load();

  test('a new session starts at 0 and is not started', () {
    final CounterSession s = c.session(umrahTawaf);
    expect(s.count, 0);
    expect(s.status, CounterStatus.notStarted);
    expect(c.canUndo(umrahTawaf), isFalse);
  });

  test('+ counts one at a time up to 7, never above', () async {
    for (int i = 1; i <= 7; i++) {
      expect(await tap(umrahTawaf), IncrementResult.counted);
      expect(c.session(umrahTawaf).count, i);
    }
    expect(c.session(umrahTawaf).status, CounterStatus.complete);
    expect(await tap(umrahTawaf), IncrementResult.atMaximum);
    expect(c.session(umrahTawaf).count, 7);
  });

  test('− never goes below 0', () async {
    await c.decrement(umrahTawaf);
    expect(c.session(umrahTawaf).count, 0);
    await tap(umrahTawaf);
    await c.decrement(umrahTawaf);
    await c.decrement(umrahTawaf);
    expect(c.session(umrahTawaf).count, 0);
  });

  test('a second + within 1.5 s is ignored (no double count)', () async {
    expect(await tap(umrahTawaf), IncrementResult.counted);
    now = now.add(const Duration(milliseconds: 300));
    expect(await c.increment(umrahTawaf), IncrementResult.ignoredTooSoon);
    now = now.add(const Duration(milliseconds: 1000));
    expect(await c.increment(umrahTawaf), IncrementResult.ignoredTooSoon);
    expect(c.session(umrahTawaf).count, 1);
    now = now.add(const Duration(milliseconds: 1600));
    expect(await c.increment(umrahTawaf), IncrementResult.counted);
    expect(c.session(umrahTawaf).count, 2);
  });

  test('the debounce is per session', () async {
    await tap(umrahTawaf);
    expect(await c.increment(umrahSai), IncrementResult.counted);
  });

  test('undo goes back one change at a time (+ and −)', () async {
    await tap(umrahTawaf); // 1
    await tap(umrahTawaf); // 2
    await c.decrement(umrahTawaf); // 1
    await c.undo(umrahTawaf);
    expect(c.session(umrahTawaf).count, 2);
    await c.undo(umrahTawaf);
    expect(c.session(umrahTawaf).count, 1);
    await c.undo(umrahTawaf);
    expect(c.session(umrahTawaf).count, 0);
    expect(c.canUndo(umrahTawaf), isFalse);
    await c.undo(umrahTawaf); // nothing left
    expect(c.session(umrahTawaf).count, 0);
  });

  test('after a correction the next + counts at once', () async {
    await tap(umrahTawaf);
    await c.undo(umrahTawaf);
    expect(await c.increment(umrahTawaf), IncrementResult.counted);
  });

  test('reset goes back to 0', () async {
    await tap(umrahTawaf);
    await tap(umrahTawaf);
    await c.reset(umrahTawaf);
    expect(c.session(umrahTawaf).count, 0);
    expect(c.canUndo(umrahTawaf), isFalse);
  });

  test('every change is saved and restored after a restart', () async {
    await tap(umrahTawaf);
    await tap(umrahTawaf);
    await tap(umrahTawaf);
    await tap(umrahSai);
    final CounterController r = reload();
    expect(r.session(umrahTawaf).count, 3);
    expect(r.session(umrahSai).count, 1);
    expect(r.canUndo(umrahTawaf), isTrue);
    await r.undo(umrahTawaf);
    expect(r.session(umrahTawaf).count, 2);
  });

  test('sessions are independent: one never overwrites another', () async {
    await tap(umrahTawaf);
    await tap(umrahTawaf);
    await tap(tamattuIfadah);
    await tap(umrahSai);
    await tap(umrahSai);
    await tap(umrahSai);
    await c.reset(umrahSai);
    expect(c.session(umrahTawaf).count, 2);
    expect(c.session(tamattuIfadah).count, 1);
    expect(c.session(umrahSai).count, 0);
    final Map<String, Object?> sessions =
        store.readJson('counters.v1')!['sessions']! as Map<String, Object?>;
    expect(
      sessions.keys,
      containsAll([
        'tawaf:umrah_tawaf',
        'tawaf:tamattu_ifadah',
        'sai:umrah_sai',
      ]),
    );
  });

  test('practice sessions are never saved', () async {
    const CounterRef practice = CounterRef.practice(CounterType.tawaf);
    await tap(practice);
    await tap(practice);
    expect(c.session(practice).count, 2);
    expect(store.readJson('counters.v1'), isNull);
    expect(c.session(umrahTawaf).count, 0);
    expect(reload().session(practice).count, 0);
  });

  test('unfinished lists only started, unfinished sessions', () async {
    await tap(umrahTawaf);
    for (int i = 0; i < 7; i++) {
      await tap(umrahSai);
    }
    expect(c.unfinished.map((s) => s.ref.id), ['tawaf:umrah_tawaf']);
  });

  test('stored session shape', () async {
    await tap(umrahSai);
    final Map<String, Object?> json = store.readJson('counters.v1')!;
    expect(json['v'], 1);
    expect(json['feedback'], {'vibrate': true, 'sound': false});
    expect((json['sessions']! as Map<String, Object?>)['sai:umrah_sai'], {
      'id': 'sai:umrah_sai',
      'type': 'sai',
      'ritual': 'umrah',
      'stepId': 'umrah_sai',
      'count': 1,
      'status': 'inProgress',
      'updatedAt': '2027-05-01T06:00:02.000Z',
      'undo': [0],
    });
  });

  test('feedback: vibration on and sound off by default; saved', () async {
    expect(c.vibrate, isTrue);
    expect(c.sound, isFalse);
    await c.setSound(true);
    await c.setVibrate(false);
    final CounterController r = reload();
    expect(r.sound, isTrue);
    expect(r.vibrate, isFalse);
  });

  test('corrupt or out-of-range stored data is ignored', () {
    for (final String raw in [
      'not json',
      '{"v":1,"sessions":{"x":{"type":"tawaf","ritual":"umrah","stepId":"umrah_tawaf","count":9}}}',
      '{"v":1,"sessions":{"x":{"type":"tawaf","ritual":"umrah","stepId":"umrah_tawaf","count":-1}}}',
      '{"v":1,"sessions":{"x":{"type":"walk","ritual":"umrah","stepId":"umrah_tawaf","count":2}}}',
      '{"v":1,"sessions":{"x":{"type":"tawaf","count":2}}}',
    ]) {
      final CounterController r = CounterController(
        InMemoryPreferencesStore({'counters.v1': raw}),
      )..load();
      expect(r.sessions, isEmpty, reason: raw);
    }
  });

  group('Sa\'i course', () {
    test('seven one-way passages, alternating, starting at Safa', () {
      const List<(SaiPlace, SaiPlace)> expected = [
        (SaiPlace.safa, SaiPlace.marwah),
        (SaiPlace.marwah, SaiPlace.safa),
        (SaiPlace.safa, SaiPlace.marwah),
        (SaiPlace.marwah, SaiPlace.safa),
        (SaiPlace.safa, SaiPlace.marwah),
        (SaiPlace.marwah, SaiPlace.safa),
        (SaiPlace.safa, SaiPlace.marwah),
      ];
      for (int n = 1; n <= 7; n++) {
        expect(SaiCourse.passage(n), expected[n - 1], reason: 'passage $n');
      }
    });

    test('position: Safa at 0, alternating, Marwah after the 7th', () {
      expect(SaiCourse.positionAfter(0), SaiPlace.safa);
      for (int n = 1; n <= 7; n++) {
        expect(SaiCourse.positionAfter(n), SaiCourse.passage(n).$2);
      }
      expect(SaiCourse.positionAfter(7), SaiPlace.marwah);
    });

    test('a round trip is two passages, not one', () async {
      await tap(umrahSai); // Safa → Marwah
      await tap(umrahSai); // Marwah → Safa
      expect(c.session(umrahSai).count, 2);
      expect(SaiCourse.positionAfter(2), SaiPlace.safa);
    });

    test('the position follows corrections', () async {
      await tap(umrahSai);
      await tap(umrahSai);
      await tap(umrahSai);
      expect(
        SaiCourse.positionAfter(c.session(umrahSai).count),
        SaiPlace.marwah,
      );
      await c.undo(umrahSai);
      expect(SaiCourse.positionAfter(c.session(umrahSai).count), SaiPlace.safa);
      await c.decrement(umrahSai);
      expect(
        SaiCourse.positionAfter(c.session(umrahSai).count),
        SaiPlace.marwah,
      );
    });
  });
}
