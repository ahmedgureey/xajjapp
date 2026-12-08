import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/core/data/asset_json_loader.dart';
import 'package:xajjapp/core/data/asset_paths.dart';

class _FakeBundle extends CachingAssetBundle {
  _FakeBundle(this.files);

  final Map<String, String> files;
  int loads = 0;

  @override
  Future<ByteData> load(String key) async {
    loads++;
    final String? text = files[key];
    if (text == null) throw StateError('missing $key');
    return ByteData.sublistView(Uint8List.fromList(utf8.encode(text)));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loads and caches a JSON object', () async {
    final _FakeBundle bundle = _FakeBundle({'a.json': '{"x": 1}'});
    final AssetJsonLoader loader = AssetJsonLoader(bundle: bundle);

    expect(await loader.loadObject('a.json'), {'x': 1});
    await loader.loadObject('a.json');
    expect(bundle.loads, 1);
  });

  test('rejects invalid JSON and non-object JSON', () async {
    final AssetJsonLoader loader = AssetJsonLoader(
      bundle: _FakeBundle({'bad.json': '{oops', 'list.json': '[1, 2]'}),
    );

    expect(
      loader.loadObject('bad.json'),
      throwsA(isA<ContentFormatException>()),
    );
    expect(
      loader.loadObject('list.json'),
      throwsA(isA<ContentFormatException>()),
    );
  });

  test('decodes large files in a background isolate path', () async {
    final String big = jsonEncode({
      'pad': 'x' * (AssetJsonLoader.isolateThresholdBytes + 10),
    });
    final AssetJsonLoader loader = AssetJsonLoader(
      bundle: _FakeBundle({'big.json': big}),
    );

    expect(
      (await loader.loadObject('big.json'))['pad'],
      hasLength(AssetJsonLoader.isolateThresholdBytes + 10),
    );
  });

  test(
    'the bundled manifest is a dev placeholder with three locales',
    () async {
      final Map<String, Object?> manifest = await AssetJsonLoader().loadObject(
        AssetPaths.manifest,
      );

      expect(manifest['defaultLocale'], 'so');
      expect(manifest['locales'], ['so', 'en', 'ar']);
      expect(manifest['channel'], 'dev');
    },
  );
}
