import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/backup/presentation/automatic_backup_screen.dart';
import '../../features/backup/presentation/backup_restore_screen.dart';
import '../../features/categories/presentation/categories_list_screen.dart';
import '../../features/categories/presentation/category_detail_screen.dart';
import '../../features/categories/presentation/category_form_screen.dart';
import '../../features/categories/presentation/subcategory_form_screen.dart';
import '../../features/custom_fields/presentation/custom_field_form_screen.dart';
import '../../features/custom_fields/presentation/custom_fields_screen.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/export/presentation/export_screen.dart';
import '../../features/homes/presentation/home_detail_screen.dart';
import '../../features/homes/presentation/home_form_screen.dart';
import '../../features/homes/presentation/homes_list_screen.dart';
import '../../features/items/presentation/item_detail_screen.dart';
import '../../features/items/presentation/item_form_screen.dart';
import '../../features/onboarding/data/onboarding_controller.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/qr/presentation/qr_view_screen.dart';
import '../../features/rooms/presentation/room_detail_screen.dart';
import '../../features/rooms/presentation/room_form_screen.dart';
import '../../features/scanner/presentation/scanner_screen.dart';
import '../../features/search/presentation/search_screen.dart';
import '../../features/security/presentation/security_screen.dart';
import '../../features/settings/presentation/about_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/sync/drive/presentation/drive_diagnostics_screen.dart';
import '../../features/sync/drive/presentation/drive_sync_screen.dart';
import 'home_shell.dart';

final _rootKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  // Refresh redirects when onboarding completes, without recreating the router
  // (which would reset shell navigation state).
  final refresh = ValueNotifier<int>(0);
  ref.listen(onboardingCompletedProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  final onboardingDone = ref.read(onboardingCompletedProvider);

  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: onboardingDone ? '/dashboard' : '/onboarding',
    refreshListenable: refresh,
    redirect: (context, state) {
      final done = ref.read(onboardingCompletedProvider);
      final atOnboarding = state.matchedLocation == '/onboarding';
      if (!done && !atOnboarding) return '/onboarding';
      if (done && atOnboarding) return '/dashboard';
      return null;
    },
    routes: [
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/onboarding',
        builder: (_, _) => const OnboardingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => HomeShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/dashboard',
              builder: (_, _) => const DashboardScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/homes',
              builder: (_, _) => const HomesListScreen(),
              routes: [
                GoRoute(
                  path: ':homeId',
                  builder: (_, s) =>
                      HomeDetailScreen(homeId: s.pathParameters['homeId']!),
                  routes: [
                    GoRoute(
                      path: 'rooms/:roomId',
                      builder: (_, s) => RoomDetailScreen(
                        homeId: s.pathParameters['homeId']!,
                        roomId: s.pathParameters['roomId']!,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/search',
              builder: (_, _) => const SearchScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/settings',
              builder: (_, _) => const SettingsScreen(),
              routes: [
                GoRoute(
                  path: 'categories',
                  builder: (_, _) => const CategoriesListScreen(),
                  routes: [
                    GoRoute(
                      path: ':categoryId',
                      builder: (_, s) => CategoryDetailScreen(
                          categoryId: s.pathParameters['categoryId']!),
                    ),
                  ],
                ),
                GoRoute(
                  path: 'about',
                  builder: (_, _) => const AboutScreen(),
                ),
              ],
            ),
          ]),
        ],
      ),

      // --- Top-level full-screen routes (forms & detail) ---
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/home-form',
        builder: (_, s) =>
            HomeFormScreen(homeId: s.uri.queryParameters['homeId']),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/room-form',
        builder: (_, s) => RoomFormScreen(
          homeId: s.uri.queryParameters['homeId']!,
          roomId: s.uri.queryParameters['roomId'],
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/item',
        builder: (_, s) =>
            ItemDetailScreen(itemId: s.uri.queryParameters['itemId']!),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/item-form',
        builder: (_, s) => ItemFormScreen(
          itemId: s.uri.queryParameters['itemId'],
          homeId: s.uri.queryParameters['homeId'],
          roomId: s.uri.queryParameters['roomId'],
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/category-form',
        builder: (_, s) =>
            CategoryFormScreen(categoryId: s.uri.queryParameters['categoryId']),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/subcategory-form',
        builder: (_, s) => SubcategoryFormScreen(
          categoryId: s.uri.queryParameters['categoryId']!,
          subcategoryId: s.uri.queryParameters['subcategoryId'],
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/custom-fields',
        builder: (_, s) => CustomFieldsScreen(
          scope: s.uri.queryParameters['scope']!,
          scopeId: s.uri.queryParameters['scopeId']!,
          title: s.uri.queryParameters['title'] ?? 'Custom fields',
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/custom-field-form',
        builder: (_, s) => CustomFieldFormScreen(
          scope: s.uri.queryParameters['scope']!,
          scopeId: s.uri.queryParameters['scopeId']!,
          fieldId: s.uri.queryParameters['fieldId'],
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/qr',
        builder: (_, s) => QrViewScreen(
          data: s.uri.queryParameters['data']!,
          title: s.uri.queryParameters['title'] ?? 'QR code',
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/scanner',
        builder: (_, s) => ScannerScreen(
          mode: s.uri.queryParameters['mode'] == 'barcode'
              ? ScannerMode.barcodeValue
              : ScannerMode.deepLink,
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/export',
        builder: (_, _) => const ExportScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/backup',
        builder: (_, _) => const BackupRestoreScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/backup/automatic',
        builder: (_, _) => const AutomaticBackupScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/security',
        builder: (_, _) => const SecurityScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/drive-sync',
        builder: (_, _) => const DriveSyncScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/drive-sync/diagnostics',
        builder: (_, _) => const DriveDiagnosticsScreen(),
      ),
    ],
  );
});
