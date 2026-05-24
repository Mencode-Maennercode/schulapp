import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'core/widgets/app_loading_screen.dart';
import 'core/services/auth_service.dart';
import 'core/services/pwa_service.dart';
import 'core/widgets/pwa_install_banner.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

class SchoolRewardApp extends ConsumerStatefulWidget {
  const SchoolRewardApp({super.key});

  @override
  ConsumerState<SchoolRewardApp> createState() => _SchoolRewardAppState();
}

class _SchoolRewardAppState extends ConsumerState<SchoolRewardApp> {
  final PWAService _pwaService = PWAService();
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializePWA();
  }

  Future<void> _initializePWA() async {
    if (!_isInitialized) {
      try {
        await _pwaService.initialize();
        setState(() {
          _isInitialized = true;
        });
      } catch (e) {
        debugPrint('PWA initialization failed: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    final authState = ref.watch(authStateProvider);

    // Show loading screen while auth is initializing
    return authState.when(
      data: (_) => MaterialApp.router(
        title: 'Schulbelohnungssystem',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        routerConfig: router,
        builder: (context, child) {
          return Stack(
            children: [
              child!,
              if (_isInitialized) const PWAInstallBanner(),
            ],
          );
        },
      ),
      loading: () => MaterialApp(
        title: 'Schulbelohnungssystem',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const AppLoadingScreen(),
      ),
      error: (_, __) => MaterialApp.router(
        title: 'Schulbelohnungssystem',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        routerConfig: router,
        builder: (context, child) {
          return Stack(
            children: [
              child!,
              if (_isInitialized) const PWAInstallBanner(),
            ],
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _pwaService.dispose();
    super.dispose();
  }
}
