import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../services/auth_service.dart';
import '../providers/school_provider.dart';
import '../services/device_detection_service.dart';
import '../../features/auth/email_login_screen.dart';
import '../../features/dashboard/dashboard_shell.dart';
import '../../features/leaderboard/leaderboard_screen.dart';
import '../../features/quick_assign/quick_assign_screen.dart';
import '../../features/history/history_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/public_view/public_leaderboard_screen.dart';
import '../../features/public_view/leaderboard_login_screen.dart';
import '../../features/debug/admin_debug_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/',
    debugLogDiagnostics: false,
    redirect: (context, state) {
      final isLoggedIn = authState.valueOrNull != null;
      final schoolId = ref.read(currentSchoolIdProvider);
      final isLoginRoute = state.matchedLocation == '/login' ||
          state.matchedLocation.startsWith('/login/');
      final isPublicView = state.matchedLocation.startsWith('/view/') && !state.matchedLocation.startsWith('/dashboard/');
      final isPublicLoginRoute = state.matchedLocation.startsWith('/view/') && state.matchedLocation.contains('/login') && !state.matchedLocation.startsWith('/dashboard/');
      final isDashboardPublicView = state.matchedLocation.startsWith('/dashboard/view/');
      final isDashboardPublicLogin = state.matchedLocation.startsWith('/dashboard/view/') && state.matchedLocation.contains('/login');

      // Public view routes (including login) need no auth check - they handle their own auth
      if (isPublicView || isPublicLoginRoute || isDashboardPublicView || isDashboardPublicLogin) return null;

      // Device-specific login logic
      final deviceType = DeviceDetectionService.getDeviceTypeFromContext(context);
      final shouldForceLogin = deviceType == DeviceType.desktop;
      final shouldAutoLogin = deviceType == DeviceType.mobile && isLoggedIn && schoolId != null;

      // Mobile devices: Auto-login if authenticated and have school ID
      if (shouldAutoLogin && isLoginRoute) {
        // Check for redirect parameter
        final redirectParam = state.uri.queryParameters['redirect'];
        if (redirectParam != null && redirectParam.isNotEmpty) {
          try {
            final decodedPath = Uri.decodeComponent(redirectParam);
            // Validate that the path is safe to redirect to
            if (decodedPath.startsWith('/') || decodedPath.startsWith('/view/')) {
              return decodedPath;
            }
          } catch (e) {
            // If decoding fails, fall back to default
          }
        }
        // Default redirect after successful auto-login
        return '/dashboard';
      }

      // Desktop devices: Always show login screen, even if previously authenticated
      if (shouldForceLogin && !isLoginRoute) {
        final redirectPath = state.uri.toString();
        return '/login?redirect=${Uri.encodeComponent(redirectPath)}';
      }

      // Mobile devices: If not logged in and not on login page, redirect to login
      if (!isLoggedIn && !isLoginRoute && !shouldForceLogin) {
        final redirectPath = state.uri.toString();
        return '/login?redirect=${Uri.encodeComponent(redirectPath)}';
      }

      // If logged in but no schoolId, redirect to login
      if (isLoggedIn && schoolId == null && !isLoginRoute) {
        return '/login';
      }

      // If logged in and on login page, check for redirect parameter (for non-auto-login cases)
      if (isLoggedIn && isLoginRoute && !shouldAutoLogin) {
        final redirectParam = state.uri.queryParameters['redirect'];
        if (redirectParam != null && redirectParam.isNotEmpty) {
          try {
            final decodedPath = Uri.decodeComponent(redirectParam);
            // Validate that the path is safe to redirect to
            if (decodedPath.startsWith('/') || decodedPath.startsWith('/view/')) {
              return decodedPath;
            }
          } catch (e) {
            // If decoding fails, fall back to default
          }
        }
        // Default redirect after successful login
        if (schoolId != null) {
          return '/dashboard';
        }
      }

      return null;
    },
    routes: [
      // Public leaderboard view (no auth required)
      GoRoute(
        path: '/view/:schoolId',
        builder: (context, state) {
          final schoolId = state.pathParameters['schoolId']!;
          return PublicLeaderboardScreen(schoolId: schoolId);
        },
      ),

      // Public leaderboard login (for private mode)
      GoRoute(
        path: '/view/:schoolId/login',
        builder: (context, state) {
          final schoolId = state.pathParameters['schoolId']!;
          return LeaderboardLoginScreen(schoolId: schoolId);
        },
      ),

      // Dashboard public view route (for when accessed from dashboard)
      GoRoute(
        path: '/dashboard/view/:schoolId',
        builder: (context, state) {
          final schoolId = state.pathParameters['schoolId']!;
          return PublicLeaderboardScreen(schoolId: schoolId);
        },
      ),

      // Dashboard public login route
      GoRoute(
        path: '/dashboard/view/:schoolId/login',
        builder: (context, state) {
          final schoolId = state.pathParameters['schoolId']!;
          return LeaderboardLoginScreen(schoolId: schoolId);
        },
      ),

      // Login with optional school ID
      GoRoute(
        path: '/login',
        builder: (context, state) => const EmailLoginScreen(),
      ),
      GoRoute(
        path: '/login/:schoolId',
        builder: (context, state) {
          final schoolId = state.pathParameters['schoolId']!;
          return EmailLoginScreen(schoolId: schoolId);
        },
      ),

      // Debug route for admin issues
      GoRoute(
        path: '/debug',
        builder: (context, state) => const AdminDebugScreen(),
      ),

      // Main app shell with bottom navigation
      ShellRoute(
        builder: (context, state, child) {
          return DashboardShell(child: child);
        },
        routes: [
          GoRoute(
            path: '/dashboard',
            pageBuilder: (context, state) => CustomTransitionPage(
              key: state.pageKey,
              child: const LeaderboardScreen(),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                return FadeTransition(opacity: animation, child: child);
              },
            ),
          ),
          GoRoute(
            path: '/assign',
            pageBuilder: (context, state) => CustomTransitionPage(
              key: state.pageKey,
              child: const QuickAssignScreen(),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                return FadeTransition(opacity: animation, child: child);
              },
            ),
          ),
          GoRoute(
            path: '/history',
            pageBuilder: (context, state) => CustomTransitionPage(
              key: state.pageKey,
              child: const HistoryScreen(),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                return FadeTransition(opacity: animation, child: child);
              },
            ),
          ),
          GoRoute(
            path: '/settings',
            pageBuilder: (context, state) => CustomTransitionPage(
              key: state.pageKey,
              child: const SettingsScreen(),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                return FadeTransition(opacity: animation, child: child);
              },
            ),
          ),
        ],
      ),

      // Root redirect
      GoRoute(
        path: '/',
        redirect: (context, state) => '/login',
      ),
    ],
  );
});
