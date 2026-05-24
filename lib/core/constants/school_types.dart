class SchoolTypes {
  SchoolTypes._();

  // Schuljahresende pro Bundesland (Sommerferien-Ende = Schuljahr-Ende)
  // Format: {month, day} – letzter Schultag ca.
  static const Map<String, Map<String, int>> schoolYearEnd = {
    'BW': {'month': 7, 'day': 31},   // Baden-Württemberg
    'BY': {'month': 7, 'day': 31},   // Bayern
    'BE': {'month': 6, 'day': 30},   // Berlin
    'BB': {'month': 6, 'day': 30},   // Brandenburg
    'HB': {'month': 6, 'day': 30},   // Bremen
    'HH': {'month': 6, 'day': 30},   // Hamburg
    'HE': {'month': 6, 'day': 30},   // Hessen
    'MV': {'month': 6, 'day': 30},   // Mecklenburg-Vorpommern
    'NI': {'month': 6, 'day': 30},   // Niedersachsen
    'NW': {'month': 6, 'day': 30},   // Nordrhein-Westfalen
    'RP': {'month': 7, 'day': 15},   // Rheinland-Pfalz
    'SL': {'month': 7, 'day': 15},   // Saarland
    'SN': {'month': 6, 'day': 30},   // Sachsen
    'ST': {'month': 6, 'day': 30},   // Sachsen-Anhalt
    'SH': {'month': 6, 'day': 30},   // Schleswig-Holstein
    'TH': {'month': 6, 'day': 30},   // Thüringen
  };

  /// Gibt das Schuljahresende für ein Bundesland zurück (aktuelles Jahr)
  static DateTime getSchoolYearEnd(String federalState) {
    final now = DateTime.now();
    final end = schoolYearEnd[federalState] ?? {'month': 7, 'day': 31};
    final endThisYear = DateTime(now.year, end['month']!, end['day']!);
    // Wenn das Ende bereits vorbei ist → nächstes Jahr
    if (now.isAfter(endThisYear)) {
      return DateTime(now.year + 1, end['month']!, end['day']!);
    }
    return endThisYear;
  }

  /// Schuljahresbeschreibung z.B. "2025/2026"
  static String getSchoolYearLabel(String federalState) {
    final now = DateTime.now();
    final end = schoolYearEnd[federalState] ?? {'month': 7, 'day': 31};
    final endThisYear = DateTime(now.year, end['month']!, end['day']!);
    if (now.isAfter(endThisYear)) {
      return '${now.year}/${now.year + 1}';
    }
    return '${now.year - 1}/${now.year}';
  }

  // Deutsche Schulformen
  static const Map<String, String> schoolForms = {
    'grundschule': 'Grundschule',
    'hauptschule': 'Hauptschule',
    'realschule': 'Realschule',
    'gymnasium': 'Gymnasium',
    'gesamtschule': 'Gesamtschule',
    'gemeinschaftsschule': 'Gemeinschaftsschule',
    'sekundarschule': 'Sekundarschule',
    'oberschule': 'Oberschule',
    'mittelschule': 'Mittelschule',
    'regelschule': 'Regelschule',
    'stadtteilschule': 'Stadtteilschule',
    'waldorfschule': 'Waldorfschule',
    'montessori': 'Montessori-Schule',
    'foerderschule': 'Förderschule',
    'berufsschule': 'Berufsschule',
    'berufsfachschule': 'Berufsfachschule',
    'fachoberschule': 'Fachoberschule',
    'berufsoberschule': 'Berufsoberschule',
    'fachschule': 'Fachschule',
    'kolleg': 'Kolleg',
    'abendgymnasium': 'Abendgymnasium',
    'abendrealschule': 'Abendrealschule',
    'sonstige': 'Sonstige',
  };

  // Bundesländer (bereits in german_strings.dart, hier als Referenz)
  static const Map<String, String> federalStates = {
    'BW': 'Baden-Württemberg',
    'BY': 'Bayern',
    'BE': 'Berlin',
    'BB': 'Brandenburg',
    'HB': 'Bremen',
    'HH': 'Hamburg',
    'HE': 'Hessen',
    'MV': 'Mecklenburg-Vorpommern',
    'NI': 'Niedersachsen',
    'NW': 'Nordrhein-Westfalen',
    'RP': 'Rheinland-Pfalz',
    'SL': 'Saarland',
    'SN': 'Sachsen',
    'ST': 'Sachsen-Anhalt',
    'SH': 'Schleswig-Holstein',
    'TH': 'Thüringen',
  };

  // Klassenstufen für verschiedene Schulformen
  static const Map<String, List<int>> gradesBySchoolForm = {
    'grundschule': [1, 2, 3, 4],
    'hauptschule': [5, 6, 7, 8, 9, 10],
    'realschule': [5, 6, 7, 8, 9, 10],
    'gymnasium': [5, 6, 7, 8, 9, 10, 11, 12, 13],
    'gesamtschule': [5, 6, 7, 8, 9, 10, 11, 12, 13],
    'gemeinschaftsschule': [5, 6, 7, 8, 9, 10, 11, 12, 13],
    'sekundarschule': [5, 6, 7, 8, 9, 10],
    'oberschule': [5, 6, 7, 8, 9, 10],
    'mittelschule': [5, 6, 7, 8, 9, 10],
    'regelschule': [5, 6, 7, 8, 9, 10],
    'stadtteilschule': [5, 6, 7, 8, 9, 10, 11, 12, 13],
    'waldorfschule': [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13],
    'montessori': [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13],
    'foerderschule': [1, 2, 3, 4, 5, 6, 7, 8, 9, 10],
    'berufsschule': [10, 11, 12, 13],
    'berufsfachschule': [10, 11, 12],
    'fachoberschule': [11, 12, 13],
    'berufsoberschule': [12, 13],
    'fachschule': [11, 12, 13],
    'kolleg': [11, 12, 13],
    'abendgymnasium': [11, 12, 13],
    'abendrealschule': [10, 11],
    'sonstige': [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13],
  };
}
