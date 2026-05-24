import 'dart:html' as html;
import 'dart:js' as js;

/// Utility class for detecting PWA capabilities and device/browser information
class PWADetector {
  static const String _pwaInstalledKey = 'pwa_installed';
  static const String _bannerDismissedKey = 'pwa_banner_dismissed';
  static const String _installPromptShownKey = 'pwa_install_prompt_shown';

  /// Check if running in standalone mode (PWA installed)
  static bool get isStandalone {
    try {
      // Check for standalone mode
      final isStandalone = html.window.matchMedia('(display-mode: standalone)').matches;
      
      // Check for iOS standalone mode
      final isIOSStandalone = js.context.callMethod('navigator', ['standalone']) ?? false;
      
      // Check for Chrome mobile standalone
      final isChromeStandalone = html.window.navigator.userAgent.contains('Chrome') && 
                                   (html.window.navigator as dynamic).standalone;
      
      return isStandalone || isIOSStandalone || isChromeStandalone;
    } catch (e) {
      return false;
    }
  }

  /// Check if running on a mobile device
  static bool get isMobile {
    final userAgent = html.window.navigator.userAgent.toLowerCase();
    return userAgent.contains('mobile') || 
           userAgent.contains('android') || 
           userAgent.contains('iphone') || 
           userAgent.contains('ipad') ||
           userAgent.contains('ipod');
  }

  /// Check if running on iOS
  static bool get isIOS {
    final userAgent = html.window.navigator.userAgent.toLowerCase();
    return userAgent.contains('iphone') || 
           userAgent.contains('ipad') ||
           userAgent.contains('ipod');
  }

  /// Check if running on Android
  static bool get isAndroid {
    final userAgent = html.window.navigator.userAgent.toLowerCase();
    return userAgent.contains('android');
  }

  /// Check if running on Safari
  static bool get isSafari {
    final userAgent = html.window.navigator.userAgent.toLowerCase();
    return userAgent.contains('safari') && !userAgent.contains('chrome');
  }

  /// Check if running on Chrome
  static bool get isChrome {
    final userAgent = html.window.navigator.userAgent.toLowerCase();
    return userAgent.contains('chrome') && !userAgent.contains('edg');
  }

  /// Check if PWA installation is supported
  static bool get isInstallSupported {
    // Check if BeforeInstallPrompt event is supported
    try {
      return js.context.hasProperty('BeforeInstallPromptEvent') || 
             html.window.navigator.userAgent.contains('Chrome') ||
             html.window.navigator.userAgent.contains('Edge');
    } catch (e) {
      return false;
    }
  }

  /// Check if PWA has been installed
  static bool get isInstalled {
    try {
      return html.window.localStorage[_pwaInstalledKey] == 'true' || isStandalone;
    } catch (e) {
      return isStandalone;
    }
  }

  /// Mark PWA as installed
  static void markAsInstalled() {
    try {
      html.window.localStorage[_pwaInstalledKey] = 'true';
    } catch (e) {
      // Ignore localStorage errors
    }
  }

  /// Check if install banner has been dismissed
  static bool get isBannerDismissed {
    try {
      return html.window.localStorage[_bannerDismissedKey] == 'true';
    } catch (e) {
      return false;
    }
  }

  /// Mark install banner as dismissed
  static void dismissBanner() {
    try {
      html.window.localStorage[_bannerDismissedKey] = 'true';
    } catch (e) {
      // Ignore localStorage errors
    }
  }

  /// Check if install prompt has been shown
  static bool get wasInstallPromptShown {
    try {
      return html.window.localStorage[_installPromptShownKey] == 'true';
    } catch (e) {
      return false;
    }
  }

  /// Mark install prompt as shown
  static void markInstallPromptShown() {
    try {
      html.window.localStorage[_installPromptShownKey] = 'true';
    } catch (e) {
      // Ignore localStorage errors
    }
  }

  /// Reset all PWA tracking (for testing)
  static void resetTracking() {
    try {
      html.window.localStorage.remove(_pwaInstalledKey);
      html.window.localStorage.remove(_bannerDismissedKey);
      html.window.localStorage.remove(_installPromptShownKey);
    } catch (e) {
      // Ignore localStorage errors
    }
  }

  /// Get device information for analytics
  static Map<String, dynamic> getDeviceInfo() {
    return {
      'userAgent': html.window.navigator.userAgent,
      'platform': html.window.navigator.platform,
      'language': html.window.navigator.language,
      'isMobile': isMobile ? 'true' : 'false', // Convert to string for Firebase Analytics
      'isIOS': isIOS ? 'true' : 'false',
      'isAndroid': isAndroid ? 'true' : 'false',
      'isSafari': isSafari ? 'true' : 'false',
      'isChrome': isChrome ? 'true' : 'false',
      'isStandalone': isStandalone ? 'true' : 'false',
      'screenWidth': html.window.screen?.width ?? 0,
      'screenHeight': html.window.screen?.height ?? 0,
      'viewportWidth': html.window.innerWidth,
      'viewportHeight': html.window.innerHeight,
    };
  }

  /// Check if user should see install banner
  static bool get shouldShowInstallBanner {
    // Don't show if already installed
    if (isInstalled) return false;
    
    // Don't show if banner was dismissed
    if (isBannerDismissed) return false;
    
    // Only show on mobile devices
    if (!isMobile) return false;
    
    // Only show in browser mode (not standalone)
    if (isStandalone) return false;
    
    // Don't show if prompt was already shown recently
    if (wasInstallPromptShown) return false;
    
    return true;
  }

  /// Get installation instructions based on device
  static Map<String, dynamic> getInstallInstructions() {
    if (isIOS) {
      return {
        'title': 'App installieren',
        'steps': [
          'Tippen Sie auf das Teilen-Icon (📤)',
          'Wählen Sie "Zum Home-Bildschirm"',
          'Tippen Sie "Hinzufügen"'
        ],
        'shortcut': 'Teilen → Zum Home-Bildschirm'
      };
    } else if (isAndroid) {
      return {
        'title': 'App installieren',
        'steps': [
          'Tippen Sie auf das Menü-Icon (⋮)',
          'Wählen Sie "App installieren" oder "Zum Startbildschirm hinzufügen"',
          'Bestätigen Sie mit "Hinzufügen"'
        ],
        'shortcut': 'Menü → App installieren'
      };
    } else {
      return {
        'title': 'App installieren',
        'steps': [
          'Suchen Sie nach dem Install-Icon in der Adressleiste',
          'Klicken Sie auf "App installieren"',
          'Bestätigen Sie die Installation'
        ],
        'shortcut': 'Install-Icon → App installieren'
      };
    }
  }

  /// Get browser-specific install capability
  static String get installCapability {
    if (isInstallSupported) {
      return 'native';
    } else if (isIOS && isSafari) {
      return 'manual_ios';
    } else if (isAndroid && isChrome) {
      return 'manual_android';
    } else {
      return 'unsupported';
    }
  }
}
