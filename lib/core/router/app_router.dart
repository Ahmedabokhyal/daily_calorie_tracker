import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/meal_entry.dart';
import '../../ui/features/analytics/views/analytics_screen.dart';
import '../../ui/features/auth/view_models/auth_view_model.dart';
import '../../ui/features/auth/views/login_screen.dart';
import '../../ui/features/auth/views/register_screen.dart';
import '../../ui/features/dashboard/views/dashboard_screen.dart';
import '../../ui/features/log_meal/views/add_manual_meal_screen.dart';
import '../../ui/features/log_meal/views/barcode_scanner_screen.dart';
import '../../ui/features/log_meal/views/edit_meal_screen.dart';
import '../../ui/features/log_meal/views/scan_meal_screen.dart';
import '../../ui/features/onboarding/views/onboarding_screen.dart';
import '../../ui/features/profile/views/profile_screen.dart';
import '../../ui/shared_widgets/main_shell.dart';

/// Declarative GoRouter with FirebaseAuth + Onboarding redirect guard.
class AppRouter {
  AppRouter(this._authViewModel);

  final AuthViewModel _authViewModel;

  late final GoRouter router = GoRouter(
    initialLocation: '/dashboard',
    refreshListenable: _authViewModel,
    redirect: (context, state) {
      final path = state.matchedLocation;

      if (_authViewModel.isInitializing) {
        return path == '/splash' ? null : '/splash';
      }

      final isAuthRoute = path == '/login' || path == '/register';

      if (!_authViewModel.isAuthenticated) {
        return isAuthRoute ? null : '/login';
      }

      if (!_authViewModel.hasCompletedOnboarding) {
        return path == '/onboarding' ? null : '/onboarding';
      }

      if (isAuthRoute || path == '/onboarding' || path == '/splash') {
        return '/dashboard';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (_, __) => const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      ),
      GoRoute(
        path: '/login',
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (_, __) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (_, __) => const OnboardingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, __, navigationShell) =>
            MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/dashboard',
                builder: (_, __) => const DashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/analytics',
                builder: (_, __) => const AnalyticsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (_, __) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/add-manual',
        builder: (_, state) {
          final extra = state.extra;
          if (extra is AddManualMealArgs) {
            return AddManualMealScreen(args: extra);
          }
          if (extra is DateTime) {
            return AddManualMealScreen(
              args: AddManualMealArgs(initialDate: extra),
            );
          }
          return const AddManualMealScreen();
        },
      ),
      GoRoute(
        path: '/scan-meal',
        builder: (_, state) => ScanMealScreen(
          initialDate: state.extra is DateTime ? state.extra as DateTime : null,
        ),
      ),
      GoRoute(
        path: '/barcode-scan',
        builder: (_, state) => BarcodeScannerScreen(
          initialDate: state.extra is DateTime ? state.extra as DateTime : null,
        ),
      ),
      GoRoute(
        path: '/edit-meal',
        builder: (_, state) => EditMealScreen(meal: state.extra as MealEntry),
      ),
    ],
  );
}
