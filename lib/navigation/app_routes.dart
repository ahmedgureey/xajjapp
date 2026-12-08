/// Route paths (docs/SCREEN_FLOW.md §8). Screen IDs in comments.
///
/// Phase 03: the bottom bar follows the design reference — 4 tabs
/// (Hoyga, Raadi, Kaydi, Dejin). Every other screen opens full screen
/// with a back button, as in the reference.
abstract final class AppRoutes {
  // Bottom-bar tabs
  static const String home = '/'; // S04
  static const String search = '/search'; // S26
  static const String bookmarks = '/bookmarks'; // S27b
  static const String settings = '/settings'; // S28

  // Onboarding (full screen)
  static const String onboardingLanguage = '/onboarding/language'; // S02

  // Guides (full screen)
  static const String guides = '/guides'; // S05
  static const String umrah = '/guides/umrah'; // S06
  static const String hajj = '/guides/hajj'; // S07
  static String hajjType(String type) => '/guides/hajj/$type'; // S08
  static const List<String> hajjTypes = ['tamattu', 'qiran', 'ifrad'];

  // Duas and tools (full screen)
  static const String duas = '/duas'; // S15
  static const String tools = '/tools'; // S18
  static const String tawafCounter = '/tools/tawaf'; // S19
  static const String saiCounter = '/tools/sai'; // S20
  static const String checklist = '/tools/checklist'; // S21
  static const String progress = '/tools/progress'; // S22

  // Settings children (full screen)
  static const String about = '/settings/about'; // S30

  // Shared content routes (full screen)
  static String step(String id) => '/step/$id'; // S10
  static String reference(String id) => '/ref/$id'; // S11
  static String dua(String id) => '/dua/$id'; // S17
  static String topic(String id) => '/topic/$id'; // S24b
  static String guided(String sessionId) => '/guided/$sessionId'; // S13

  // Development only (not registered in release builds)
  static const String designSystem = '/dev/design-system';
}
