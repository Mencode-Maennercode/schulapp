import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/leaderboard_entry.dart';

final rtdbServiceProvider = Provider<RtdbService>((ref) {
  return RtdbService();
});

class RtdbService {
  final FirebaseDatabase _db = FirebaseDatabase.instance;

  // ── Leaderboard ───────────────────────────────────────────────────

  Stream<List<LeaderboardEntry>> leaderboardStream(String schoolId) {
    return _db
        .ref('leaderboards/$schoolId/classes')
        .orderByChild('totalPoints')
        .onValue
        .map((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) return <LeaderboardEntry>[];

      final entries = data.entries.map((e) {
        final map = Map<String, dynamic>.from(e.value as Map);
        return LeaderboardEntry.fromMap(map, e.key.toString());
      }).toList();

      // Sort descending by total points
      entries.sort((a, b) => b.totalPoints.compareTo(a.totalPoints));
      return entries;
    });
  }

  Future<void> initClassOnLeaderboard(
    String schoolId,
    String classId,
    String className,
  ) async {
    try {
      print('Initializing class $className on leaderboard for school: $schoolId');
      await _db.ref('leaderboards/$schoolId/classes/$classId').set({
        'name': className,
        'totalPoints': 0,
        'lastAction': '',
        'lastPoints': 0,
        'lastTeacher': '',
        'lastTimestamp': 0,
      });
      print('Class $className initialized on leaderboard successfully');
    } catch (e) {
      print('Error initializing class $className on leaderboard: $e');
      rethrow;
    }
  }

  Future<void> addPoints({
    required String schoolId,
    required String classId,
    required int points,
    required String actionLabel,
    required String teacherName,
  }) async {
    final classRef = _db.ref('leaderboards/$schoolId/classes/$classId');

    await classRef.runTransaction((data) {
      if (data == null) {
        return Transaction.abort();
      }

      final map = Map<String, dynamic>.from(data as Map);
      final currentPoints = (map['totalPoints'] ?? 0) as int;

      map['totalPoints'] = currentPoints + points;
      map['lastAction'] = actionLabel;
      map['lastPoints'] = points;
      map['lastTeacher'] = teacherName;
      map['lastTimestamp'] = ServerValue.timestamp;

      return Transaction.success(map);
    });
  }

  Future<void> removePoints({
    required String schoolId,
    required String classId,
    required int points,
  }) async {
    final classRef = _db.ref('leaderboards/$schoolId/classes/$classId');

    await classRef.runTransaction((data) {
      if (data == null) return Transaction.abort();

      final map = Map<String, dynamic>.from(data as Map);
      final currentPoints = (map['totalPoints'] ?? 0) as int;
      map['totalPoints'] = currentPoints - points;

      return Transaction.success(map);
    });
  }

  Future<void> updateSchoolMeta(
    String schoolId, {
    String? schoolName,
    String? logoUrl,
  }) async {
    final updates = <String, dynamic>{};
    if (schoolName != null) updates['schoolName'] = schoolName;
    if (logoUrl != null) updates['logoUrl'] = logoUrl;

    if (updates.isNotEmpty) {
      await _db.ref('leaderboards/$schoolId/meta').update(updates);
    }
  }

  Future<void> removeClassFromLeaderboard(
      String schoolId, String classId) async {
    await _db.ref('leaderboards/$schoolId/classes/$classId').remove();
  }
}
