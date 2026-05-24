import 'dart:html' as html;
import 'dart:js' as js;
import 'package:flutter/foundation.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import '../utils/pwa_detector.dart';

/// Service for managing PWA installation and tracking
class PWAService {
  static final PWAService _instance = PWAService._internal();
  factory PWAService() => _instance;
  PWAService._internal();

  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;
  html.EventTarget? _deferredPrompt;
  bool _isInitialized = false;

  /// Initialize PWA service
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Listen for beforeinstallprompt event
      html.document.addEventListener('beforeinstallprompt', _handleBeforeInstallPrompt);
      
      // Listen for appinstalled event
      html.document.addEventListener('appinstalled', _handleAppInstalled);
      
      // Track current usage
      await _trackUsage();
      
      _isInitialized = true;
      debugPrint('[PWA] Service initialized');
    } catch (e) {
      debugPrint('[PWA] Initialization failed: $e');
    }
  }

  /// Handle beforeinstallprompt event
  void _handleBeforeInstallPrompt(html.Event event) {
    debugPrint('[PWA] Install prompt available');
    
    // Prevent the mini-infobar from appearing on mobile
    event.preventDefault();
    
    // Store the event for later use
    _deferredPrompt = event.target;
    
    // Track that install prompt is available
    _analytics.logEvent(
      name: 'pwa_install_prompt_available',
      parameters: PWADetector.getDeviceInfo(),
    );
  }

  /// Handle appinstalled event
  void _handleAppInstalled(html.Event event) async {
    debugPrint('[PWA] App was installed');
    
    // Mark as installed
    PWADetector.markAsInstalled();
    
    // Track installation
    await _analytics.logEvent(
      name: 'pwa_install_completed',
      parameters: {
        ...PWADetector.getDeviceInfo(),
        'install_method': 'native_prompt',
      },
    );
    
    // Clear the deferred prompt
    _deferredPrompt = null;
  }

  /// Show install prompt (if available)
  Future<bool> showInstallPrompt() async {
    if (_deferredPrompt == null) {
      debugPrint('[PWA] No install prompt available');
      return false;
    }

    try {
      // Track that prompt was shown
      await _analytics.logEvent(
        name: 'pwa_install_prompt_shown',
        parameters: PWADetector.getDeviceInfo(),
      );
      
      PWADetector.markInstallPromptShown();
      
      // Show the prompt
      final result = await js.context.callMethod('prompt', [_deferredPrompt]);
      
      if (result != null && result['outcome'] == 'accepted') {
        debugPrint('[PWA] User accepted install prompt');
        return true;
      } else {
        debugPrint('[PWA] User dismissed install prompt');
        await _analytics.logEvent(
          name: 'pwa_install_prompt_dismissed',
          parameters: PWADetector.getDeviceInfo(),
        );
        return false;
      }
    } catch (e) {
      debugPrint('[PWA] Error showing install prompt: $e');
      return false;
    }
  }

  /// Check if install prompt is available
  bool get isInstallPromptAvailable => _deferredPrompt != null;

  /// Track current usage (PWA vs Browser)
  Future<void> _trackUsage() async {
    final deviceInfo = PWADetector.getDeviceInfo();
    
    await _analytics.logEvent(
      name: 'app_session_start',
      parameters: {
        ...deviceInfo,
        'display_mode': PWADetector.isStandalone ? 'standalone' : 'browser',
        'pwa_installed': PWADetector.isInstalled ? 'true' : 'false', // Convert to string
        'install_capability': PWADetector.installCapability,
      },
    );
    
    // Set user properties
    await _analytics.setUserProperty(
      name: 'pwa_user_type',
      value: PWADetector.isStandalone ? 'pwa_user' : 'browser_user',
    );
    
    await _analytics.setUserProperty(
      name: 'device_platform',
      value: _getPlatformString(),
    );
  }

  /// Get platform string for analytics
  String _getPlatformString() {
    if (PWADetector.isIOS) return 'ios';
    if (PWADetector.isAndroid) return 'android';
    return 'desktop';
  }

  /// Track manual install attempt
  Future<void> trackManualInstallAttempt() async {
    await _analytics.logEvent(
      name: 'pwa_manual_install_attempt',
      parameters: {
        ...PWADetector.getDeviceInfo(),
        'install_capability': PWADetector.installCapability,
      },
    );
  }

  /// Track banner interaction
  Future<void> trackBannerInteraction(String action) async {
    await _analytics.logEvent(
      name: 'pwa_banner_interaction',
      parameters: {
        ...PWADetector.getDeviceInfo(),
        'action': action, // 'show', 'dismiss', 'install_click'
      },
    );
  }

  /// Track offline usage
  Future<void> trackOfflineUsage() async {
    await _analytics.logEvent(
      name: 'pwa_offline_usage',
      parameters: PWADetector.getDeviceInfo(),
    );
  }

  /// Check if user is eligible for install prompt
  bool get isEligibleForInstall {
    return PWADetector.shouldShowInstallBanner && 
           (isInstallPromptAvailable || PWADetector.installCapability != 'unsupported');
  }

  /// Get install status for UI
  PWAInstallStatus get installStatus {
    if (PWADetector.isInstalled) {
      return PWAInstallStatus.installed;
    } else if (isInstallPromptAvailable) {
      return PWAInstallStatus.canInstall;
    } else if (PWADetector.installCapability != 'unsupported') {
      return PWAInstallStatus.manualInstall;
    } else {
      return PWAInstallStatus.notSupported;
    }
  }

  /// Register service worker
  Future<void> registerServiceWorker() async {
    if (kIsWeb) {
      try {
        await js.context.callMethod('navigator', ['serviceWorker'])
            .callMethod('register', ['/service-worker.js']);
        debugPrint('[PWA] Service worker registered');
      } catch (e) {
        debugPrint('[PWA] Service worker registration failed: $e');
      }
    }
  }

  /// Check for app updates
  Future<void> checkForUpdates() async {
    if (kIsWeb) {
      try {
        await js.context.callMethod('navigator', ['serviceWorker'])
            .callMethod('getRegistration')
            .callMethod('then', [
              (registration) {
                if (registration != null) {
                  registration.callMethod('update');
                  debugPrint('[PWA] Checking for updates');
                }
              }
            ]);
      } catch (e) {
        debugPrint('[PWA] Update check failed: $e');
      }
    }
  }

  /// Dispose service
  void dispose() {
    html.document.removeEventListener('beforeinstallprompt', _handleBeforeInstallPrompt);
    html.document.removeEventListener('appinstalled', _handleAppInstalled);
    _deferredPrompt = null;
    _isInitialized = false;
  }
}

/// PWA installation status enum
enum PWAInstallStatus {
  /// PWA is already installed
  installed,
  /// Native install prompt is available
  canInstall,
  /// Manual installation required (iOS Safari)
  manualInstall,
  /// PWA installation not supported
  notSupported,
}

/// Extension for status to string conversion
extension PWAInstallStatusExtension on PWAInstallStatus {
  String get displayName {
    switch (this) {
      case PWAInstallStatus.installed:
        return 'Installiert';
      case PWAInstallStatus.canInstall:
        return 'Installieren';
      case PWAInstallStatus.manualInstall:
        return 'Manuell installieren';
      case PWAInstallStatus.notSupported:
        return 'Nicht unterstützt';
    }
  }

  String get description {
    switch (this) {
      case PWAInstallStatus.installed:
        return 'Die App ist bereits installiert';
      case PWAInstallStatus.canInstall:
        return 'Tippen Sie hier zum Installieren';
      case PWAInstallStatus.manualInstall:
        return 'Folgen Sie den Anweisungen zur Installation';
      case PWAInstallStatus.notSupported:
        return 'Ihr Browser unterstützt keine PWA-Installation';
    }
  }
}
