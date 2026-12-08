import 'package:flutter/foundation.dart';

/// Which content set the build contains.
///
/// `dev` may include draft (unreviewed) content with a watermark.
/// `prod` contains approved content only (see docs/CONTENT_MODEL.md §8.4).
enum ContentChannel { dev, prod }

/// Build-time configuration, set with `--dart-define`.
abstract final class AppConfig {
  static const String _channelDefine = String.fromEnvironment(
    'CONTENT_CHANNEL',
  );

  /// Explicit `--dart-define=CONTENT_CHANNEL=dev|prod` wins.
  /// Without it, release builds default to `prod` and others to `dev`,
  /// so a release can never show drafts by accident.
  static ContentChannel get contentChannel =>
      resolveChannel(_channelDefine, isRelease: kReleaseMode);

  @visibleForTesting
  static ContentChannel resolveChannel(
    String define, {
    required bool isRelease,
  }) {
    switch (define) {
      case 'prod':
        return ContentChannel.prod;
      case 'dev':
        return ContentChannel.dev;
      default:
        return isRelease ? ContentChannel.prod : ContentChannel.dev;
    }
  }
}
