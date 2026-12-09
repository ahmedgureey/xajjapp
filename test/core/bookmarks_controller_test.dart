import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/core/state/bookmarks_controller.dart';
import 'package:xajjapp/core/state/search_history_controller.dart';
import 'package:xajjapp/core/storage/preferences_store.dart';

class _FailingStore extends InMemoryPreferencesStore {
  @override
  Future<void> writeJson(String key, Map<String, Object?> value) async =>
      throw Exception('disk full');
}

void main() {
  late InMemoryPreferencesStore store;
  DateTime now = DateTime.utc(2027, 5, 1, 8);
  DateTime clock() => now = now.add(const Duration(minutes: 1));

  setUp(() {
    store = InMemoryPreferencesStore();
    now = DateTime.utc(2027, 5, 1, 8);
  });
  BookmarksController make() =>
      BookmarksController(store, clock: clock)..load();

  group('bookmarks', () {
    test('add, remove, toggle; newest first; no duplicates', () async {
      final BookmarksController b = make();
      await b.add('step:umrah_tawaf');
      await b.add('dua:dua_talbiyah');
      await b.add('step:umrah_tawaf');
      expect(b.keys, ['dua:dua_talbiyah', 'step:umrah_tawaf']);
      await b.toggle('dua:dua_talbiyah');
      expect(b.contains('dua:dua_talbiyah'), isFalse);
      await b.toggle('evidence:q:2:158');
      expect(b.items.first.type, 'evidence');
      expect(b.items.first.contentId, 'q:2:158');
      await b.remove('nothing:here');
      expect(b.keys, hasLength(2));
    });

    test('invalid keys are refused', () async {
      final BookmarksController b = make();
      await b.add('no-type');
      await b.add('step:');
      await b.add(':x');
      expect(b.items, isEmpty);
    });

    test('stored as IDs with type and date; restored after restart', () async {
      final BookmarksController b = make();
      await b.add('ruling:rul_umrah_tawaf');
      final Map<String, Object?> json = store.readJson('bookmarks.v1')!;
      expect(json['v'], 2);
      expect(json['items'], [
        {
          'id': 'ruling:rul_umrah_tawaf',
          'type': 'ruling',
          'contentId': 'rul_umrah_tawaf',
          'addedAt': '2027-05-01T08:01:00.000Z',
        },
      ]);
      final BookmarksController again = make();
      expect(again.keys, ['ruling:rul_umrah_tawaf']);
      expect(again.items.single.addedAt, DateTime.utc(2027, 5, 1, 8, 1));
    });

    test('Phase 11 data is migrated with a one-time backup', () {
      const String old = '{"version":1,"items":["dua:a","topic:b","dua:a"]}';
      store = InMemoryPreferencesStore({'bookmarks.v1': old});
      final BookmarksController b = make();
      expect(b.keys, ['dua:a', 'topic:b']);
      expect(store.readJson('bookmarks.v1')!['v'], 2);
      expect(store.readJson('bookmarks.v1.backup')!['items'], [
        'dua:a',
        'topic:b',
        'dua:a',
      ]);
      // A second start reads schema 2 and leaves the backup alone.
      make();
      expect(store.readJson('bookmarks.v1.backup')!['version'], 1);
    });

    test('a newer schema is shown but never overwritten', () async {
      const String newer =
          '{"v":3,"items":[{"id":"step:x","addedAt":"2027-01-01T00:00:00Z"}]}';
      store = InMemoryPreferencesStore({'bookmarks.v1': newer});
      final BookmarksController b = make();
      expect(b.readOnly, isTrue);
      expect(b.keys, ['step:x']);
      await b.add('dua:y');
      expect(store.rawValue('bookmarks.v1'), newer);
    });

    test('damaged entries are skipped; damaged JSON reads as empty', () {
      store = InMemoryPreferencesStore({
        'bookmarks.v1':
            '{"v":2,"items":[{"id":"step:a","addedAt":"2027-01-01T00:00:00Z"},'
            '{"id":"step:a","addedAt":"2027-01-02T00:00:00Z"},{"id":5},'
            '{"id":"dua:b","addedAt":"never"},"x"]}',
      });
      expect(make().keys, ['step:a']);
      store = InMemoryPreferencesStore({'bookmarks.v1': '{not json'});
      expect(make().items, isEmpty);
    });

    test('remove several (unavailable) and clear all', () async {
      final BookmarksController b = make();
      for (final String k in ['step:a', 'step:b', 'dua:c']) {
        await b.add(k);
      }
      await b.removeAll(['step:a', 'dua:c']);
      expect(b.keys, ['step:b']);
      await b.clear();
      expect(make().items, isEmpty);
    });

    test('a failing store keeps the bookmark in memory', () async {
      final BookmarksController b = BookmarksController(_FailingStore())
        ..load();
      await b.add('step:a');
      expect(b.contains('step:a'), isTrue);
    });
  });

  group('search history', () {
    SearchHistoryController history() => SearchHistoryController(store)..load();

    test('newest first, case-insensitive duplicates move up, limit', () async {
      final SearchHistoryController h = history();
      await h.add('  Dawaaf ');
      await h.add('saci');
      await h.add('dawaaf');
      expect(h.recent, ['dawaaf', 'saci']);
      for (int i = 0; i < 12; i++) {
        await h.add('q$i');
      }
      expect(h.recent, hasLength(SearchHistoryController.limit));
      expect(h.recent.first, 'q11');
      await h.add('   ');
      expect(h.recent.first, 'q11');
    });

    test('saved on the device, removable, clearable', () async {
      final SearchHistoryController h = history();
      await h.add('طواف');
      await h.add('ihram');
      expect(store.readJson('search.v1'), {
        'v': 1,
        'recent': ['ihram', 'طواف'],
      });
      expect(history().recent, ['ihram', 'طواف']);
      await h.remove('ihram');
      expect(history().recent, ['طواف']);
      await h.clear();
      expect(history().recent, isEmpty);
    });

    test('long queries are shortened; damaged data reads as empty', () async {
      final SearchHistoryController h = history();
      await h.add('x' * 300);
      expect(h.recent.single.length, SearchHistoryController.maxLength);
      store = InMemoryPreferencesStore({'search.v1': '{"v":1,"recent":7}'});
      expect(history().recent, isEmpty);
    });
  });
}
