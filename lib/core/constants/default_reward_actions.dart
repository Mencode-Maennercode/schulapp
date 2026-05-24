class DefaultRewardActions {
  DefaultRewardActions._();

  static const List<Map<String, dynamic>> actions = [
    {'label': 'Hausaufgaben vollständig', 'points': 5, 'icon': 'book_check'},
    {'label': 'Mündliche Mitarbeit', 'points': 3, 'icon': 'hand_raised'},
    {'label': 'Hilfsbereitschaft', 'points': 5, 'icon': 'heart_handshake'},
    {'label': 'Klassenraum aufgeräumt', 'points': 3, 'icon': 'sparkles'},
    {'label': 'Besondere Leistung', 'points': 10, 'icon': 'trophy'},
    {'label': 'Teamarbeit', 'points': 5, 'icon': 'users'},
    {'label': 'Respektvolles Verhalten', 'points': 3, 'icon': 'shield_check'},
    {'label': 'Projekt abgeschlossen', 'points': 10, 'icon': 'rocket'},
    {'label': 'Pünktlichkeit (Woche)', 'points': 2, 'icon': 'clock'},
    {'label': 'Sportliche Leistung', 'points': 5, 'icon': 'medal'},
    {'label': 'Hausaufgaben vergessen', 'points': -3, 'icon': 'book_x'},
    {'label': 'Störung des Unterrichts', 'points': -5, 'icon': 'volume_x'},
    {'label': 'Respektloses Verhalten', 'points': -5, 'icon': 'shield_alert'},
    {'label': 'Unpünktlichkeit', 'points': -2, 'icon': 'clock_alert'},
    {'label': 'Regeln missachtet', 'points': -3, 'icon': 'alert_triangle'},
  ];
}
