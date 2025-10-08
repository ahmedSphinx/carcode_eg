// GoRouter configuration for CarCode EG.
// Routes reference placeholder screens in lib/screens/_all.dart to ensure
// compilation while we build out full features.



import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../screens/auth/login_screen.dart';
import '../screens/home/home_shell.dart' as home_shell;
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/vin/vin_input_screen.dart';
import '../screens/vin/vin_results_screen.dart';
import '../screens/history/history_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/guide/guide_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/crop/crop_screen.dart';
import '../screens/admin/admin_dashboard.dart';
import '../models/vin_data_model.dart';
import '../services/logging_service.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/splash',
  routes: <RouteBase>[
    // Public routes (no shell - no bottom navigation)
    GoRoute(path: '/', name: 'root', redirect: (context, state) => '/splash'),
    GoRoute(
      path: '/splash',
      name: 'splash',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/login',
      name: 'login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/onboarding',
      name: 'onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),

    // Protected routes (wrapped in HomeShell with bottom navigation)
    ShellRoute(
      builder: (context, state, child) => home_shell.HomeShell(child: child),
      routes: [
        GoRoute(
          path: '/vin-input',
          name: 'vin-input',
          builder: (context, state) => VinInputScreen(),
        ),
        GoRoute(
          path: '/results',
          name: 'results',
          builder: (context, state) =>
              VinResultsScreen(data: ((state.extra!) as VinDataModel?)),
        ),
        GoRoute(
          path: '/history',
          name: 'history',
          builder: (context, state) => HistoryScreen(),
        ),
        GoRoute(
          path: '/profile',
          name: 'profile',
          builder: (context, state) => ProfileScreen(),
        ),
        GoRoute(
          path: '/guide',
          name: 'guide',
          builder: (context, state) => GuideScreen(),
        ),
        GoRoute(
          path: '/settings',
          name: 'settings',
          builder: (context, state) => SettingsScreen(),
        ),
        GoRoute(
          path: '/crop',
          name: 'crop',
          builder: (context, state) => const CropScreen(),
        ),
      ],
    ),

    // Admin route (web-only, separate from main shell)
    GoRoute(
      path: '/admin',
      name: 'admin',
      builder: (context, state) => const AdminDashboard(),
      redirect: (context, state) {
        // Web-only admin panel with proper error handling
        if (!kIsWeb) {
          // Show error instead of redirecting to onboarding
          return null; // Allow navigation but show error in screen
        }
        return null;
      },
    ),
  ],
  errorBuilder: (context, state) {
    AppLogging.logError(
      'GoRouter error: ${state.error}',
      error: state.error,
      name: 'GoRouter',
    );
    return Scaffold(
      appBar: AppBar(title: const Text('خطأ في المسار')),
      body: Center(child: Text('لم يتم العثور على الصفحة: ${state.error}')),
    );
  },
  debugLogDiagnostics: false,
);
