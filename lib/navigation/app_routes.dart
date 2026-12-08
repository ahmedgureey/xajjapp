/// Route paths (docs/SCREEN_FLOW.md §8). Screen IDs in comments.
abstract final class AppRoutes {
  // Onboarding (full screen)
  static const String onboardingLanguage = '/onboarding/language'; // S02

  // Tab 1 — Home
  static const String home = '/'; // S04

  // Tab 2 — Guides
  static const String guides = '/guides'; // S05
  static const String umrah = '/guides/umrah'; // S06
  static const String hajj = '/guides/hajj'; // S07
  static String hajjType(String type) => '/guides/hajj/$type'; // S08
  static const List<String> hajjTypes = ['tamattu', 'qiran', 'ifrad'];

  // Tab 3 — Duas
  static const String duas = '/duas'; // S15

  // Tab 4 — Tools
  static const String tools = '/tools'; // S18
  static const String tawafCounter = '/tools/tawaf'; // S19 (full screen)
  static const String saiCounter = '/tools/sai'; // S20 (full screen)
  static const String checklist = '/tools/checklist'; // S21
  static const String progress = '/tools/progress'; // S22

  // Tab 5 — More
  static const String more = '/more'; // S27
  static const String bookmarks = '/more/bookmarks'; // S27b
  static const String settings = '/more/settings'; // S28
  static const String about = '/more/about'; // S30

  // Shared content routes (full screen in Phase 02; revisited in Phase 08)
  static String step(String id) => '/step/$id'; // S10
  static String reference(String id) => '/ref/$id'; // S11
  static String dua(String id) => '/dua/$id'; // S17
  static String topic(String id) => '/topic/$id'; // S24b
  static String guided(String sessionId) => '/guided/$sessionId'; // S13
  static const String search = '/search'; // S26
}
