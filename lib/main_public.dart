import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:go_router/go_router.dart';
import 'package:url_strategy/url_strategy.dart';
import 'dart:html' as html;
import 'core/router/public_router.dart';
import 'core/theme/app_theme.dart';
import 'core/providers/school_provider.dart';
import 'features/public_view/public_leaderboard_screen.dart';
import 'features/public_view/leaderboard_login_screen.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  setPathUrlStrategy();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // Check for hash URL and redirect if needed
  _checkHashUrlAndRedirect();
  
  runApp(
    const ProviderScope(
      child: PublicLeaderboardApp(),
    ),
  );
}

void _checkHashUrlAndRedirect() {
  final currentUrl = html.window.location.href;
  final hash = html.window.location.hash;
  
  print('=== Hash URL Check ===');
  print('Current URL: $currentUrl');
  print('Hash: $hash');
  
  if (hash.isNotEmpty && hash.startsWith('#/view/')) {
    final schoolId = hash.substring('#/view/'.length);
    print('Extracted School ID from hash: $schoolId');
    
    // Store school ID in session storage for router to use
    html.window.sessionStorage['schoolId'] = schoolId;
    print('Stored school ID in session storage: $schoolId');
  }
}

class PublicLeaderboardApp extends ConsumerWidget {
  const PublicLeaderboardApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(publicRouterProvider);

    return MaterialApp.router(
      title: 'Bestenliste',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.publicTheme,
      routerConfig: router,
    );
  }
}
