/// Zentrale Konfiguration für alle Ports und URLs
class AppConfig {
  // Private Konstruktor - nur statische Zugriffe erlaubt
  AppConfig._();

  // Haupt-App (Dashboard/Admin)
  static const int mainAppPort = 3010;
  
  // Öffentliche Bestenliste
  static const int publicAppPort = 3009;
  
  // Hilfsmethoden für URL-Generierung
  static String getMainAppUrl(String host, String scheme) {
    return '$scheme://$host:$mainAppPort';
  }
  
  static String getPublicAppUrl(String host, String scheme) {
    return '$scheme://$host:$publicAppPort';
  }
  
  static String getPublicLeaderboardUrl(String host, String scheme, String schoolId) {
    return '${getPublicAppUrl(host, scheme)}/view/$schoolId?v=${DateTime.now().millisecondsSinceEpoch}';
  }
}
