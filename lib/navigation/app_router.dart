import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/bookmarks/presentation/bookmarks_screen.dart';
import '../features/checklist/presentation/checklist_screen.dart';
import '../features/counters/presentation/sai_counter_screen.dart';
import '../features/counters/presentation/tawaf_counter_screen.dart';
import '../features/duas/presentation/dua_categories_screen.dart';
import '../features/duas/presentation/dua_detail_screen.dart';
import '../features/guided_mode/presentation/guided_session_screen.dart';
import '../features/guides/presentation/guides_hub_screen.dart';
import '../features/guides/presentation/hajj_overview_screen.dart';
import '../features/guides/presentation/hajj_types_screen.dart';
import '../features/guides/presentation/step_detail_screen.dart';
import '../features/guides/presentation/umrah_overview_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/more/presentation/more_hub_screen.dart';
import '../features/onboarding/presentation/language_screen.dart';
import '../features/progress/presentation/progress_screen.dart';
import '../features/references/presentation/reference_detail_screen.dart';
import '../features/search/presentation/search_screen.dart';
import '../features/settings/presentation/about_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/tools/presentation/tools_hub_screen.dart';
import '../features/topics/presentation/topic_detail_screen.dart';
import '../shared/widgets/not_found_screen.dart';
import 'app_routes.dart';
import 'app_shell.dart';

/// Builds the router. Create it once (not inside `build`).
GoRouter createAppRouter({String initialLocation = AppRoutes.home}) {
  final GlobalKey<NavigatorState> rootKey = GlobalKey<NavigatorState>(
    debugLabel: 'root',
  );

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
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.guides,
                builder: (_, _) => const GuidesHubScreen(),
                routes: [
                  GoRoute(
                    path: 'umrah',
                    builder: (_, _) => const UmrahOverviewScreen(),
                  ),
                  GoRoute(
                    path: 'hajj',
                    builder: (_, _) => const HajjTypesScreen(),
                    routes: [
                      GoRoute(
                        path: ':type',
                        redirect: (_, state) =>
                            AppRoutes.hajjTypes.contains(
                              state.pathParameters['type'],
                            )
                            ? null
                            : '/not-found',
                        builder: (_, state) => HajjOverviewScreen(
                          type: state.pathParameters['type']!,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.duas,
                builder: (_, _) => const DuaCategoriesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.tools,
                builder: (_, _) => const ToolsHubScreen(),
                routes: [
                  // Focus screens cover the bottom bar (SCREEN_FLOW §1).
                  GoRoute(
                    path: 'tawaf',
                    parentNavigatorKey: rootKey,
                    builder: (_, _) => const TawafCounterScreen(),
                  ),
                  GoRoute(
                    path: 'sai',
                    parentNavigatorKey: rootKey,
                    builder: (_, _) => const SaiCounterScreen(),
                  ),
                  GoRoute(
                    path: 'checklist',
                    builder: (_, _) => const ChecklistScreen(),
                  ),
                  GoRoute(
                    path: 'progress',
                    builder: (_, _) => const ProgressScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.more,
                builder: (_, _) => const MoreHubScreen(),
                routes: [
                  GoRoute(
                    path: 'bookmarks',
                    builder: (_, _) => const BookmarksScreen(),
                  ),
                  GoRoute(
                    path: 'settings',
                    builder: (_, _) => const SettingsScreen(),
                  ),
                  GoRoute(
                    path: 'about',
                    builder: (_, _) => const AboutScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.onboardingLanguage,
        builder: (_, _) => const LanguageScreen(),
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
        builder: (_, s) => DuaDetailScreen(duaId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/topic/:id',
        builder: (_, s) => TopicDetailScreen(topicId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/guided/:sessionId',
        builder: (_, s) =>
            GuidedSessionScreen(sessionId: s.pathParameters['sessionId']!),
      ),
      GoRoute(path: AppRoutes.search, builder: (_, _) => const SearchScreen()),
      GoRoute(path: '/not-found', builder: (_, _) => const NotFoundScreen()),
    ],
  );
}
