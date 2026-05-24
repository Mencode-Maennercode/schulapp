class S {
  S._();

  // App
  static const String appName = 'Schulbelohnungssystem';
  static const String appTitle = 'Schulbelohnungssystem';
  static const String appTagline = 'Punkte sammeln. Klassen motivieren. Gemeinschaft stärken.';

  // Auth
  static const String schoolId = 'Schul-ID';
  static const String login = 'Anmelden';
  static const String loginTitle = 'Willkommen zurück';
  static const String loginSubtitle = 'Melden Sie sich mit Ihrem Schulkonto an';
  static const String loginWithGoogle = 'Mit Google anmelden';
  static const String logout = 'Abmelden';
  static const String notWhitelisted = 'Ihre E-Mail-Adresse ist nicht freigeschaltet. Bitte wenden Sie sich an Ihren Administrator.';
  static const String loginError = 'Anmeldung fehlgeschlagen. Bitte versuchen Sie es erneut.';

  // Navigation
  static const String dashboard = 'Dashboard';
  static const String leaderboard = 'Bestenliste';
  static const String quickAssign = 'Punkte vergeben';
  static const String history = 'Verlauf';
  static const String settings = 'Einstellungen';

  // Settings tabs
  static const String schoolConfig = 'Schulkonfiguration';
  static const String userManagement = 'Benutzerverwaltung';
  static const String classManagement = 'Klassenverwaltung';
  static const String rewardActions = 'Aktionen';

  // School config
  static const String schoolName = 'Schulname';
  static const String schoolAddress = 'Schuladresse';
  static const String federalState = 'Bundesland';
  static const String schoolLogo = 'Schullogo';
  static const String uploadLogo = 'Logo hochladen';
  static const String save = 'Speichern';
  static const String saved = 'Gespeichert';
  static const String cancel = 'Abbrechen';
  static const String delete = 'Löschen';
  static const String edit = 'Bearbeiten';
  static const String add = 'Hinzufügen';

  // User management
  static const String teacherName = 'Name der Lehrkraft';
  static const String email = 'E-Mail-Adresse';
  static const String admin = 'Administrator';
  static const String resetPassword = 'Passwort zurücksetzen';
  static const String addTeacher = 'Lehrkraft hinzufügen';
  static const String assignedClasses = 'Zugewiesene Klassen';
  static const String whitelistInfo = 'Die E-Mail wird automatisch freigeschaltet.';

  // Class management
  static const String className = 'Klassenname';
  static const String grade = 'Klassenstufe';
  static const String suffix = 'Buchstabe';
  static const String addClass = 'Klasse hinzufügen';
  static const String active = 'Aktiv';
  static const String inactive = 'Inaktiv';

  // Reward actions
  static const String actionName = 'Aktionsname';
  static const String points = 'Punkte';
  static const String addAction = 'Aktion hinzufügen';
  static const String positiveAction = 'Positive Aktion';
  static const String negativeAction = 'Negative Aktion';
  static const String visible = 'Sichtbar';
  static const String hidden = 'Versteckt';

  // Leaderboard
  static const String leaderboardTitle = 'Bestenliste';
  static const String rank = 'Platz';
  static const String totalPoints = 'Gesamtpunkte';
  static const String lastAction = 'Letzte Aktion';
  static const String lastTeacher = 'Letzte Lehrkraft';
  static const String noData = 'Noch keine Daten vorhanden';

  // Quick assign
  static const String selectAction = 'Aktion auswählen';
  static const String selectClass = 'Klasse auswählen';
  static const String pointsAssigned = 'Punkte vergeben!';
  static const String undo = 'Rückgängig';

  // History
  static const String historyTitle = 'Punkteverlauf';
  static const String filterByTeacher = 'Nach Lehrkraft filtern';
  static const String filterByClass = 'Nach Klasse filtern';
  static const String filterByDate = 'Nach Datum filtern';
  static const String filterByAction = 'Nach Aktion filtern';
  static const String allTeachers = 'Alle Lehrkräfte';
  static const String allClasses = 'Alle Klassen';
  static const String allActions = 'Alle Aktionen';
  static const String noResults = 'Keine Ergebnisse gefunden';
  static const String exportCsv = 'Als CSV exportieren';

  // Public view
  static const String viewOnlyMode = 'Anzeigemodus';
  static const String schoolCompetition = 'Klassenwettbewerb';

  // General
  static const String loading = 'Laden...';
  static const String error = 'Fehler';
  static const String retry = 'Erneut versuchen';
  static const String confirm = 'Bestätigen';
  static const String yes = 'Ja';
  static const String no = 'Nein';
  static const String search = 'Suchen';
  static const String noEntries = 'Keine Einträge';

  // Federal states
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
}
