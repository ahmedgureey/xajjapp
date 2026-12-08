import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/core/config/app_config.dart';

void main() {
  test('explicit channel wins', () {
    expect(
      AppConfig.resolveChannel('prod', isRelease: false),
      ContentChannel.prod,
    );
    expect(
      AppConfig.resolveChannel('dev', isRelease: true),
      ContentChannel.dev,
    );
  });

  test('release builds default to prod, so drafts never ship by accident', () {
    expect(AppConfig.resolveChannel('', isRelease: true), ContentChannel.prod);
    expect(AppConfig.resolveChannel('', isRelease: false), ContentChannel.dev);
  });
}
