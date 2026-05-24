class LeaderboardEntry {
  final String classId;
  final String name;
  final int totalPoints;
  final String lastAction;
  final int lastPoints;
  final String lastTeacher;
  final int lastTimestamp;

  LeaderboardEntry({
    required this.classId,
    required this.name,
    required this.totalPoints,
    required this.lastAction,
    required this.lastPoints,
    required this.lastTeacher,
    required this.lastTimestamp,
  });

  factory LeaderboardEntry.fromMap(Map<String, dynamic> map, String classId) {
    return LeaderboardEntry(
      classId: classId,
      name: map['name'] ?? '',
      totalPoints: map['totalPoints'] ?? 0,
      lastAction: map['lastAction'] ?? '',
      lastPoints: map['lastPoints'] ?? 0,
      lastTeacher: map['lastTeacher'] ?? '',
      lastTimestamp: map['lastTimestamp'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'totalPoints': totalPoints,
      'lastAction': lastAction,
      'lastPoints': lastPoints,
      'lastTeacher': lastTeacher,
      'lastTimestamp': lastTimestamp,
    };
  }

  DateTime get lastActionTime =>
      DateTime.fromMillisecondsSinceEpoch(lastTimestamp);
}
