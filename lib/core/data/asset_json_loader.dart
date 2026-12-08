import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Thrown when a bundled JSON asset is missing its expected shape.
class ContentFormatException implements Exception {
  const ContentFormatException(this.assetPath, this.message);

  final String assetPath;
  final String message;

  @override
  String toString() => 'ContentFormatException($assetPath): $message';
}

/// Loads bundled JSON files. Large files are decoded in a background
/// isolate (REQUIREMENTS NFR-PERF-03). Results are cached per path.
class AssetJsonLoader {
  AssetJsonLoader({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  static const int isolateThresholdBytes = 200 * 1024;

  final AssetBundle _bundle;
  final Map<String, Map<String, Object?>> _cache = {};

  Future<Map<String, Object?>> loadObject(String assetPath) async =>
      _cache[assetPath] ??= await _load(assetPath);

  Future<Map<String, Object?>> _load(String assetPath) async {
    final String raw = await _bundle.loadString(assetPath, cache: false);
    final Object? decoded;
    try {
      decoded = raw.length > isolateThresholdBytes
          ? await compute(_decode, raw)
          : _decode(raw);
    } on FormatException catch (e) {
      throw ContentFormatException(assetPath, 'invalid JSON: ${e.message}');
    }
    if (decoded is! Map<String, Object?>) {
      throw ContentFormatException(
        assetPath,
        'top level must be a JSON object',
      );
    }
    return decoded;
  }

  void clearCache() => _cache.clear();
}

Object? _decode(String raw) => jsonDecode(raw);
