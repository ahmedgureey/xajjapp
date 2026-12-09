/// App name and version shown on the About page. Kept equal to
/// `version:` in pubspec.yaml (a test checks this); no package is needed
/// to read it at runtime.
abstract final class AppInfo {
  static const String version = '0.1.0';
  static const String build = '1';
}
