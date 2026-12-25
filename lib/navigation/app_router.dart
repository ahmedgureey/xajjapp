import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/content/content_models.dart';
import '../features/bookmarks/presentation/bookmarks_screen.dart';
import '../features/checklist/presentation/checklist_screen.dart';
import '../features/counters/presentation/dhikr_counter_screen.dart';
import '../features/counters/presentation/sai_counter_screen.dart';
import '../features/counters/presentation/tawaf_counter_screen.dart';
import '../features/dev/presentation/design_system_screen.dart';
import '../features/duas/presentation/dua_categories_screen.dart';
import '../features/duas/presentation/dua_detail_screen.dart';
import '../features/duas/presentation/dua_list_screen.dart';
import '../features/glossary/glossary_screen.dart';
import '../features/guided_mode/presentation/guided_complete_screen.dart';
import '../features/guided_mode/presentation/guided_mode_screen.dart';
import '../features/guided_mode/presentation/guided_review_screen.dart';
import '../features/guided_mode/presentation/guided_session_screen.dart';
import '../features/guides/presentation/guidance_screens.dart';
import '../features/guides/presentation/hajj_comparison_screen.dart';
import '../features/guides/presentation/hajj_overview_screen.dart';
import '../features/guides/presentation/hajj_types_screen.dart';
import '../features/guides/presentation/mistake_detail_screen.dart';
import '../features/guides/presentation/step_detail_screen.dart';
import '../features/guides/presentation/umrah_complete_screen.dart';
import '../features/guides/presentation/umrah_overview_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/onboarding/presentation/language_screen.dart';
import '../features/places/presentation/location_status_screen.dart';
import '../features/places/presentation/place_detail_screen.dart';
import '../features/places/presentation/places_browse_screen.dart';
import '../features/places/presentation/places_home_screen.dart';
import '../features/places/presentation/places_map_screen.dart';
import '../features/progress/presentation/progress_screen.dart';
import '../features/progress/presentation/progress_steps_screen.dart';
import '../features/references/presentation/reference_detail_screen.dart';
import '../features/search/presentation/search_screen.dart';
import '../features/settings/presentation/about_screen.dart';
import '../features/settings/presentation/info_screens.dart';
import '../features/settings/presentation/privacy_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/splash/presentation/splash_screen.dart';
import '../features/topics/presentation/topic_detail_screen.dart';
import '../shared/widgets/not_found_screen.dart';
import 'app_routes.dart';
import 'app_shell.dart';

/// Sends an invalid path parameter to the not-found screen, so no route
/// can open with an unknown Hajj type, dua category, etc.
GoRouterRedirect _only(String param, List<String> allowed) =>
    (_, state) =>
        allowed.contains(state.pathParameters[param]) ? null : '/not-found';

/// A known ritual from the `ritual` query parameter, else null.
String? _ritualParam(GoRouterState s) {
  final String? r = s.uri.queryParameters['ritual'];
  return AppRoutes.guidedRituals.contains(r) ? r : null;
}

/// Builds the router. Create it once (not inside `build`).
///
/// [includeDevRoutes] defaults to "not a release build", so the design
/// system showcase never ships.
GoRouter createAppRouter({
  String initialLocation = AppRoutes.home,
  bool includeDevRoutes = !kReleaseMode,
}) {
  final GlobalKey<NavigatorState> rootKey = GlobalKey<NavigatorState>(
    debugLabel: 'root',
  );

  // Children of Home, so a screen opened directly (a link, or a reload on
  // the web) still has Back to Home. Each one names [rootKey], as
  // go_router does not pass it down, so all open above the tab bar.
  final List<RouteBase> underHome = [
    GoRoute(
      parentNavigatorKey: rootKey,
      path: 'guides', // AppRoutes.guides
      redirect: _toHome(AppRoutes.guides),
      routes: [
        GoRoute(
          parentNavigatorKey: rootKey,
          path: 'umrah',
          builder: (_, _) => const UmrahOverviewScreen(),
          routes: [
            GoRoute(
              parentNavigatorKey: rootKey,
              path: 'complete',
              builder: (_, _) => const UmrahCompleteScreen(),
            ),
          ],
        ),
        GoRoute(
          parentNavigatorKey: rootKey,
          path: 'hajj',
          builder: (_, _) => const HajjTypesScreen(),
          routes: [
            // Before ':type', which only accepts the three type names.
            GoRoute(
              parentNavigatorKey: rootKey,
              path: 'compare',
              builder: (_, _) => const HajjComparisonScreen(),
            ),
            GoRoute(
              parentNavigatorKey: rootKey,
              path: ':type',
              redirect: _only('type', AppRoutes.hajjTypes),
              builder: (_, state) =>
                  HajjOverviewScreen(type: state.pathParameters['type']!),
            ),
          ],
        ),
        GoRoute(
          parentNavigatorKey: rootKey,
          path: 'audience',
          builder: (_, _) => const AudienceGuidanceScreen(),
        ),
        for (final (String path, GuidanceSection section) in const [
          ('men', GuidanceSection.men),
          ('women', GuidanceSection.women),
          ('prohibitions', GuidanceSection.prohibitions),
          ('fidya', GuidanceSection.fidya),
        ])
          GoRoute(
            parentNavigatorKey: rootKey,
            path: path,
            builder: (_, _) => GuidanceListScreen(section: section),
          ),
        GoRoute(
          parentNavigatorKey: rootKey,
          path: 'special',
          builder: (_, _) => const SpecialCircumstancesScreen(),
        ),
        GoRoute(
          parentNavigatorKey: rootKey,
          path: 'glossary',
          builder: (_, _) => const GlossaryScreen(),
        ),
        GoRoute(
          parentNavigatorKey: rootKey,
          path: 'evidence/:ritual',
          redirect: _only('ritual', AppRoutes.evidenceRituals),
          builder: (_, s) =>
              EvidenceListScreen(ritual: s.pathParameters['ritual']!),
        ),
      ],
    ),
    GoRoute(
      parentNavigatorKey: rootKey,
      path: 'tools', // AppRoutes.tools
      redirect: _toHome(AppRoutes.tools),
      routes: [
        // Query: step=<stepId> | ritual=<ritual> | practice=1 | choose=1.
        GoRoute(
          parentNavigatorKey: rootKey,
          path: 'tawaf',
          builder: (_, s) => TawafCounterScreen(
            stepId: s.uri.queryParameters['step'],
            ritual: _ritualParam(s),
            practice: s.uri.queryParameters['practice'] == '1',
            choose: s.uri.queryParameters['choose'] == '1',
          ),
        ),
        GoRoute(
          parentNavigatorKey: rootKey,
          path: 'sai',
          builder: (_, s) => SaiCounterScreen(
            stepId: s.uri.queryParameters['step'],
            ritual: _ritualParam(s),
            practice: s.uri.queryParameters['practice'] == '1',
            choose: s.uri.queryParameters['choose'] == '1',
          ),
        ),
        GoRoute(
          parentNavigatorKey: rootKey,
          path: 'dhikr',
          builder: (_, _) => const DhikrCounterScreen(),
        ),
        GoRoute(
          parentNavigatorKey: rootKey,
          path: 'checklist',
          builder: (_, _) => const ChecklistScreen(),
        ),
        GoRoute(
          parentNavigatorKey: rootKey,
          path: 'progress',
          builder: (_, _) => const ProgressScreen(),
          routes: [
            GoRoute(
              parentNavigatorKey: rootKey,
              path: 'steps',
              builder: (_, _) => const ProgressStepsScreen(),
            ),
          ],
        ),
      ],
    ),
  ];

  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: initialLocation,
    errorBuilder: (context, state) => const NotFoundScreen(),
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (_, _) => const HomeScreen(),
                routes: underHome,
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.search,
                builder: (_, _) => const SearchScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.bookmarks,
                builder: (_, _) => const BookmarksScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                builder: (_, _) => const SettingsScreen(),
                routes: [
                  GoRoute(
                    path: 'about',
                    parentNavigatorKey: rootKey,
                    builder: (_, _) => const AboutScreen(),
                  ),
                  GoRoute(
                    path: 'privacy',
                    parentNavigatorKey: rootKey,
                    builder: (_, _) => const PrivacyScreen(),
                  ),
                  GoRoute(
                    path: 'sources',
                    parentNavigatorKey: rootKey,
                    builder: (_, _) => const SourcesScreen(),
                  ),
                  GoRoute(
                    path: 'reviewers',
                    parentNavigatorKey: rootKey,
                    builder: (_, _) => const VerificationScreen(),
                  ),
                  GoRoute(
                    path: 'licences',
                    parentNavigatorKey: rootKey,
                    builder: (_, _) => const AcknowledgmentsScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(path: AppRoutes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(
        path: AppRoutes.onboardingLanguage,
        builder: (_, _) => const LanguageScreen(),
      ),
      GoRoute(
        path: AppRoutes.duas,
        builder: (_, _) => const DuaCategoriesScreen(),
        routes: [
          GoRoute(
            path: 'c/:category',
            redirect: _only('category', AppRoutes.duaCategories),
            builder: (_, s) =>
                DuaListScreen(category: s.pathParameters['category']!),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.places,
        builder: (_, _) => const PlacesHomeScreen(),
        routes: [
          GoRoute(
            path: 'city/:city',
            redirect: _only('city', AppRoutes.placeCities),
            builder: (_, s) =>
                PlacesBrowseScreen(city: s.pathParameters['city']),
          ),
          GoRoute(
            path: 'map',
            builder: (_, s) => PlacesMapScreen(
              area: s.uri.queryParameters['area'],
              focus: s.uri.queryParameters['focus'],
            ),
          ),
          GoRoute(
            path: 'location',
            builder: (_, _) => const LocationStatusScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/place/:id',
        builder: (_, s) => PlaceDetailScreen(placeId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/step/:id',
        builder: (_, s) => StepDetailScreen(stepId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/ref/:id',
        builder: (_, s) =>
            ReferenceDetailScreen(refId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/dua/:id',
        builder: (_, s) => DuaDetailScreen(
          duaId: s.pathParameters['id']!,
          showNavigation: s.uri.queryParameters['from'] != 'step',
        ),
      ),
      GoRoute(
        path: '/topic/:id',
        builder: (_, s) => TopicDetailScreen(topicId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/mistake/:id',
        builder: (_, s) =>
            MistakeDetailScreen(mistakeId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.guidedMode,
        builder: (_, _) => const GuidedModeScreen(),
        routes: [
          GoRoute(
            path: ':ritual',
            redirect: _only('ritual', AppRoutes.guidedRituals),
            builder: (_, s) =>
                GuidedSessionScreen(ritual: s.pathParameters['ritual']!),
            routes: [
              GoRoute(
                path: 'review',
                builder: (_, s) =>
                    GuidedReviewScreen(ritual: s.pathParameters['ritual']!),
              ),
              GoRoute(
                path: 'complete',
                builder: (_, s) =>
                    GuidedCompleteScreen(ritual: s.pathParameters['ritual']!),
              ),
            ],
          ),
        ],
      ),
      if (includeDevRoutes)
        GoRoute(
          path: AppRoutes.designSystem,
          builder: (_, _) => const DesignSystemScreen(),
        ),
      GoRoute(path: '/not-found', builder: (_, _) => const NotFoundScreen()),
    ],
  );
}

/// The Guides and Tools hubs were removed (owner's request: they repeated
/// Home). Their paths stay as parents of the other routes; opened on
/// their own they lead to Home.
GoRouterRedirect _toHome(String path) =>
    (_, state) => state.uri.path == path ? AppRoutes.home : null;
