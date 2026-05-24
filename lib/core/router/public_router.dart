import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'dart:html' as html;
import '../../features/public_view/public_leaderboard_screen.dart';
import '../../features/public_view/leaderboard_login_screen.dart';

final publicRouterProvider = Provider<GoRouter>((ref) {
  // Get initial location from URL hash
  String initialLocation = '/';
  final hash = html.window.location.hash;
  print('=== Router Initialization ===');
  print('URL Hash: $hash');
  
  if (hash.startsWith('#/view/') && hash.length > 7) {
    final schoolId = hash.substring(7); // Remove '#/view/'
    if (schoolId.isNotEmpty) {
      initialLocation = '/view/$schoolId';
      print('Set initial location to: $initialLocation');
    }
  }
  
  return GoRouter(
    initialLocation: initialLocation,
    debugLogDiagnostics: true,
    routes: [
      // Root redirect to view if schoolId is provided
      GoRoute(
        path: '/',
        redirect: (context, state) {
          final schoolId = state.uri.queryParameters['school'];
          if (schoolId != null) {
            return '/view/$schoolId';
          }
          
          // Check session storage for school ID
          final storedSchoolId = html.window.sessionStorage['schoolId'];
          print('Router - School ID from session storage: $storedSchoolId');
          
          if (storedSchoolId != null && storedSchoolId.isNotEmpty) {
            print('Router - Redirecting to view with stored school ID: $storedSchoolId');
            return '/view/$storedSchoolId';
          }
          
          // Check for hash in URL and extract school ID
          final hash = state.uri.fragment;
          print('Router - Hash fragment: $hash');
          
          if (hash.startsWith('view/')) {
            final extractedSchoolId = hash.substring('view/'.length);
            if (extractedSchoolId.isNotEmpty) {
              print('Router - Extracted school ID from hash: $extractedSchoolId');
              return '/view/$extractedSchoolId';
            }
          }
          
          // No default fallback - show error if no school ID
          return '/error';
        },
      ),
      
      // Error route for missing school ID
      GoRoute(
        path: '/error',
        builder: (context, state) {
          return Scaffold(
            body: Container(
              width: double.infinity,
              height: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF0F172A), Color(0xFF1E293B), Color(0xFF0F172A)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.red,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Keine Schul-ID angegeben',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Bitte öffnen Sie die Bestenliste über die Lehrer-Ansicht.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),

      // Public leaderboard view
      GoRoute(
        path: '/view/:schoolId',
        builder: (context, state) {
          final schoolId = state.pathParameters['schoolId']!;
          final location = state.matchedLocation;
          final uri = state.uri;
          
          print('=== Public Router Debug ===');
          print('Matched Location: $location');
          print('Full URI: $uri');
          print('Path Parameters: ${state.pathParameters}');
          print('Query Parameters: ${uri.queryParameters}');
          print('Extracted School ID: $schoolId');
          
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

      
      // Catch-all route
      GoRoute(
        path: '*',
        builder: (context, state) {
          return const Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Seite nicht gefunden',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Die angeforderte Seite existiert nicht.',
                    style: TextStyle(fontSize: 16),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    ],
  );
});
