/// Paths of bundled assets. Content files are generated in Phase 05.
abstract final class AssetPaths {
  static const String dataDir = 'assets/data';
  static const String manifest = '$dataDir/manifest.json';
  static const String appIcon = 'assets/icons/app_icon.png';

  /// Quranic verse shown on the Home hero (owner-provided, see file).
  static const String homeHero = '$dataDir/home_hero.json';

  static const String homeIconsDir = 'assets/icons/home';
  static const String homeImagesDir = 'assets/images/home';
  static String homeIcon(String name) => '$homeIconsDir/$name.svg';
  static String homeImage(String name) => '$homeImagesDir/$name.svg';
}
