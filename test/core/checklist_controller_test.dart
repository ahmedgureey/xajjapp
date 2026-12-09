import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/core/data/asset_json_loader.dart';
import 'package:xajjapp/core/state/checklist_controller.dart';
import 'package:xajjapp/core/storage/preferences_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late InMemoryPreferencesStore store;
  late ChecklistController c;
  late ChecklistCatalog catalog;

  setUpAll(() async {
    catalog = await ChecklistCatalog.load(AssetJsonLoader());
  });

  setUp(() {
    store = InMemoryPreferencesStore();
    c = ChecklistController(store)..load();
  });

  ChecklistController reload() => ChecklistController(store)..load();

  group('bundled catalog', () {
    test('five categories, every item translated, ids unique', () {
      expect(catalog.categories.map((x) => x.id), [
        'documents',
        'clothing',
        'health',
        'devices',
        'essentials',
      ]);
      final Map<String, Object?> raw = jsonDecode(
        File('assets/data/checklist.json').readAsStringSync(),
      ) as Map<String, Object?>;
      expect(catalog.items.length, (raw['items']! as List).length);
      expect(
        catalog.items.map((i) => i.id).toSet().length,
        catalog.items.length,
      );
      for (final ChecklistItem i in catalog.items) {
        expect(i.title.missing(['so', 'en', 'ar']), isEmpty, reason: i.id);
        if (i.note.values.isNotEmpty) {
          expect(i.note.missing(['so', 'en', 'ar']), isEmpty, reason: i.id);
        }
      }
      for (final ChecklistCategory cat in catalog.categories) {
        expect(cat.title.missing(['so', 'en', 'ar']), isEmpty);
        expect(catalog.items.where((i) => i.category == cat.id), isNotEmpty);
      }
    });

    test('requested items are present', () {
      final Set<String> ids = {
        for (final ChecklistItem i in catalog.items) i.id,
      };
      expect(
        ids,
        containsAll([
          'chk_passport',
          'chk_visa',
          'chk_tickets',
          'chk_accommodation',
          'chk_id_docs',
          'chk_emergency_contacts',
          'chk_ihram_men',
          'chk_women_clothing',
          'chk_footwear',
          'chk_extra_clothing',
          'chk_clothing_bag',
          'chk_medication',
          'chk_prescriptions',
          'chk_hygiene',
          'chk_masks',
          'chk_first_aid',
          'chk_unscented',
          'chk_phone',
          'chk_charger',
          'chk_power_bank',
          'chk_adapter',
          'chk_dua_collection',
          'chk_offline_guide',
          'chk_water_bottle',
          'chk_small_bag',
        ]),
      );
    });

    test('changing requirements are flagged official, not as rules', () {
      ChecklistKind kind(String id) =>
          catalog.items.firstWhere((i) => i.id == id).kind;
      expect(kind('chk_visa'), ChecklistKind.official);
      expect(kind('chk_vaccination'), ChecklistKind.official);
      expect(kind('chk_passport'), ChecklistKind.official);
      expect(kind('chk_ihram_men'), ChecklistKind.ihram);
      expect(kind('chk_unscented'), ChecklistKind.ihram);
      expect(kind('chk_phone'), ChecklistKind.practical);
    });

    test('malformed catalog entries are skipped', () {
      final ChecklistCatalog cat = ChecklistCatalog.parse({
        'categories': [
          {
            'id': 'a',
            'title': {'so': 'A'},
          },
          'x',
        ],
        'items': [
          {
            'id': 'i1',
            'category': 'a',
            'kind': 'weird',
            'title': {'so': 'I'},
          },
          {'id': 'i1', 'category': 'a'},
          {'id': 'i2', 'category': 'zzz'},
          {'category': 'a'},
        ],
      });
      expect(cat.items.single.id, 'i1');
      expect(cat.items.single.kind, ChecklistKind.practical);
    });
  });

  test('check and uncheck; saved and restored', () async {
    await c.toggle('chk_passport');
    expect(c.isChecked('chk_passport'), isTrue);
    expect(reload().isChecked('chk_passport'), isTrue);
    await c.toggle('chk_passport');
    expect(reload().isChecked('chk_passport'), isFalse);
  });

  test('percentage counts bundled and custom items', () async {
    await c.toggle('chk_passport');
    await c.add('documents', 'Copy of insurance');
    final String id = (await c.add('devices', 'Headphones'))!;
    await c.toggle(id);
    final ({int done, int total}) n = c.countIn(catalog);
    expect(n.done, 2);
    expect(n.total, catalog.items.length + 2);
  });

  test('custom items: add, edit, delete; empty text refused', () async {
    expect(await c.add('documents', '   '), isNull);
    final String id = (await c.add('documents', '  Copy   of insurance '))!;
    expect(c.custom.single.text, 'Copy of insurance');
    expect(await c.edit(id, 'Insurance card', category: 'health'), isTrue);
    expect(await c.edit(id, ''), isFalse);
    expect(reload().custom.single.text, 'Insurance card');
    expect(reload().custom.single.category, 'health');
    await c.delete(id);
    expect(reload().custom, isEmpty);
  });

  test('long custom text is shortened', () async {
    await c.add('documents', 'x' * 500);
    expect(c.custom.single.text.length, ChecklistController.maxTextLength);
  });

  test('hide completed is remembered', () async {
    await c.setHideCompleted(true);
    expect(reload().hideCompleted, isTrue);
  });

  test('reset unchecks everything and keeps custom items', () async {
    await c.toggle('chk_passport');
    final String id = (await c.add('documents', 'Insurance'))!;
    await c.toggle(id);
    await c.reset();
    final ChecklistController r = reload();
    expect(r.checked, isEmpty);
    expect(r.custom.single.checked, isFalse);
    expect(r.custom.single.text, 'Insurance');
  });

  test('stored shape and corrupt data', () async {
    await c.toggle('chk_phone');
    final Map<String, Object?> json = store.readJson('checklist.v1')!;
    expect(json['v'], 1);
    expect(json['checked'], ['chk_phone']);
    expect(json['hideCompleted'], isFalse);
    for (final String raw in [
      'nope',
      '{"v":1,"checked":"x","custom":[{"id":"a"},{"id":"b","category":"c","text":"  "}]}',
    ]) {
      final ChecklistController r = ChecklistController(
        InMemoryPreferencesStore({'checklist.v1': raw}),
      )..load();
      expect(r.checked, isEmpty, reason: raw);
      expect(r.custom, isEmpty, reason: raw);
    }
  });
}
