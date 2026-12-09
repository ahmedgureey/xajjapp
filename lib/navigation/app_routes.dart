/// Route paths (docs/SCREEN_FLOW.md §8). Screen IDs in comments.
///
/// The bottom bar follows the design reference — 4 tabs (Hoyga, Raadi,
/// Kaydi, Dejin). Every other screen opens full screen with a back button.
abstract final class AppRoutes {
  // Start-up (full screen)
  static const String splash = '/splash'; // S01

  // Bottom-bar tabs
  static const String home = '/'; // S04
  static const String search = '/search'; // S26
  static const String bookmarks = '/bookmarks'; // S27b
  static const String settings = '/settings'; // S28

  // Onboarding (full screen)
  static const String onboardingLanguage = '/onboarding/language'; // S02

  // Guides (full screen). /guides is the Learning-mode hub.
  static const String guides = '/guides'; // S05
  static const String umrah = '/guides/umrah'; // S06
  static const String umrahComplete = '/guides/umrah/complete'; // S06c
  static const String hajj = '/guides/hajj'; // S07
  static const String hajjCompare = '/guides/hajj/compare'; // S08c
  static String hajjType(String type) => '/guides/hajj/$type'; // S08
  static const String audience = '/guides/audience'; // S23
  static const String special = '/guides/special'; // S24
  static const String mistakes = '/guides/mistakes'; // S25
  static const String menGuidance = '/guides/men'; // S23m
  static const String womenGuidance = '/guides/women'; // S23w
  static const String prohibitions = '/guides/prohibitions'; // S24p
  static const String fidya = '/guides/fidya'; // S24f
  static String evidence(String ritual) => '/guides/evidence/$ritual'; // S11b

  // Guided mode (full screen, Phase 12). [ritual] is one of
  // [guidedRituals]: umrah, hajj_tamattu, hajj_qiran, hajj_ifrad.
  static const String guidedMode = '/guided'; // S13a
  static String guided(String ritual) => '/guided/$ritual'; // S13
  static String guidedReview(String ritual) => '/guided/$ritual/review'; // S13b
  static String guidedComplete(String ritual) =>
      '/guided/$ritual/complete'; // S13c

  // Duas and tools (full screen)
  static const String duas = '/duas'; // S15
  static String duaCategory(String category) => '/duas/c/$category'; // S16
  static const String tools = '/tools'; // S18
  static const String tawafCounter = '/tools/tawaf'; // S19
  static const String saiCounter = '/tools/sai'; // S20
  static const String checklist = '/tools/checklist'; // S21
  static const String progress = '/tools/progress'; // S22
  static const String progressSteps = '/tools/progress/steps'; // S22b

  // Places to Visit (full screen). Screen IDs P01–P15.
  static const String places = '/places'; // P01
  static String placesCity(String city) => '/places/city/$city'; // P02, P03

  /// Browse with optional city, category and mode (search, nearby).
  /// P04 categories, P05 search, P08 nearby.
  static String placesBrowse({String? city, String? cat, String? mode}) {
    final Map<String, String> q = {'city': ?city, 'cat': ?cat, 'mode': ?mode};
    return Uri(
      path: '/places/browse',
      queryParameters: q.isEmpty ? null : q,
    ).toString();
  }

  static const String placesSearch = '/places/browse?mode=search'; // P05
  static const String placesNearby = '/places/browse?mode=nearby'; // P08
  static String place(String id) => '/place/$id'; // P06

  /// Offline map with an optional area and a focused place or service.
  static String placesMap({String? area, String? focus}) {
    final Map<String, String> q = {'area': ?area, 'focus': ?focus};
    return Uri(
      path: '/places/map',
      queryParameters: q.isEmpty ? null : q,
    ).toString(); // P07
  }

  static const String placesServices = '/places/services'; // P09

  /// Direction to a place id, `svc:<id>` or `hotel`.
  static String placeDirections(String target) =>
      '/places/directions/${Uri.encodeComponent(target)}'; // P10
  static const String placesHotel = '/places/hotel'; // P11
  static const String placesHotelEdit = '/places/hotel/edit'; // P12
  static const String placesSaved = '/places/saved'; // P13
  static const String placesVisited = '/places/visited'; // P14
  static const String placesLocation = '/places/location'; // P15
  static const List<String> placeCities = ['makkah', 'madinah'];

  // Settings children (full screen)
  static const String about = '/settings/about'; // S30
  static const String privacy = '/settings/privacy'; // S30d
  static const String sources = '/settings/sources'; // S30b
  static const String licences = '/settings/licences'; // S30c
  static const String reviewers = '/settings/reviewers'; // S31

  // Shared content routes (full screen)
  static String step(String id) => '/step/$id'; // S10
  static String reference(String id) => '/ref/$id'; // S11
  static String dua(String id) => '/dua/$id'; // S17
  static String topic(String id) => '/topic/$id'; // S24b
  static String mistake(String id) => '/mistake/$id'; // S25b

  // Development only (not registered in release builds)
  static const String designSystem = '/dev/design-system';

  // Valid values of path parameters. Anything else goes to /not-found.
  static const List<String> hajjTypes = ['tamattu', 'qiran', 'ifrad'];
  static const List<String> evidenceRituals = ['umrah', 'hajj'];
  static const List<String> guidedRituals = [
    'hajj_tamattu',
    'hajj_qiran',
    'hajj_ifrad',
    'umrah',
  ];

  /// Step IDs of the Umrah guide, in order (stable: used by search,
  /// progress, bookmarks and Guided Mode). The content lives in
  /// `assets/data/umrah.json`.
  static const List<String> umrahSteps = [
    'umrah_prep',
    'umrah_miqat',
    'umrah_ihram',
    'umrah_talbiyah',
    'umrah_arrival',
    'umrah_tawaf',
    'umrah_sai',
    'umrah_hair',
  ];

  /// The 12 dua and adhkar categories (Phase 11), in pilgrimage order.
  static const List<String> duaCategories = [
    'travel',
    'miqat_ihram',
    'talbiyah',
    'mosque',
    'tawaf',
    'safa_marwah',
    'arafah',
    'muzdalifah',
    'mina_jamarat',
    'general',
    'morning_evening',
    'return_travel',
  ];
}
