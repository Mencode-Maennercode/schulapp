import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/school.dart';
import '../../models/teacher.dart';
import '../../models/class_group.dart';
import '../../models/reward_action.dart';
import '../../models/point_transaction.dart';
import '../constants/default_reward_actions.dart';

final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService();
});

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ── School Config ─────────────────────────────────────────────────

  Future<School?> getSchool(String schoolId) async {
    final doc = await _db.collection('schools').doc(schoolId).get();
    if (!doc.exists) return null;
    return School.fromMap(doc.data()!, schoolId);
  }

  Stream<School?> schoolStream(String schoolId) {
    return _db.collection('schools').doc(schoolId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return School.fromMap(doc.data()!, schoolId);
    });
  }

  Future<void> updateSchool(String schoolId, Map<String, dynamic> data) async {
    await _db.collection('schools').doc(schoolId).set(data, SetOptions(merge: true));
  }

  // ── Whitelist ─────────────────────────────────────────────────────

  Future<void> addToWhitelist(String schoolId, String email, String addedBy) async {
    await _db
        .collection('schools')
        .doc(schoolId)
        .collection('whitelist')
        .doc(email.toLowerCase())
        .set({
      'email': email.toLowerCase(),
      'addedBy': addedBy,
      'addedAt': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<void> removeFromWhitelist(String schoolId, String email) async {
    await _db
        .collection('schools')
        .doc(schoolId)
        .collection('whitelist')
        .doc(email.toLowerCase())
        .delete();
  }

  // ── Teachers / Users ──────────────────────────────────────────────

  Stream<List<Teacher>> teachersStream(String schoolId) {
    return _db
        .collection('schools')
        .doc(schoolId)
        .collection('users')
        .orderBy('name')
        .snapshots()
        .map((snap) =>
            snap.docs.map((doc) => Teacher.fromMap(doc.data(), doc.id)).toList());
  }

  Future<void> updateTeacher(
      String schoolId, String teacherId, Map<String, dynamic> data) async {
    await _db
        .collection('schools')
        .doc(schoolId)
        .collection('users')
        .doc(teacherId)
        .update(data);
  }

  Future<String> addTeacher(String schoolId, Teacher teacher) async {
    try {
      print('Creating teacher: ${teacher.name} for school: $schoolId');
      final doc = await _db
          .collection('schools')
          .doc(schoolId)
          .collection('users')
          .add(teacher.toMap());
      print('Teacher created successfully with ID: ${doc.id}');
      return doc.id;
    } catch (e) {
      print('Error creating teacher ${teacher.name}: $e');
      rethrow;
    }
  }

  Future<void> deleteTeacher(String schoolId, String teacherId) async {
    await _db
        .collection('schools')
        .doc(schoolId)
        .collection('users')
        .doc(teacherId)
        .delete();
  }

  Future<void> updateTeacherLoginStatus(String schoolId, String teacherId, bool hasRegistered, {DateTime? lastLoginAt}) async {
    await _db
        .collection('schools')
        .doc(schoolId)
        .collection('users')
        .doc(teacherId)
        .update({
          'hasRegistered': hasRegistered,
          if (lastLoginAt != null) 'lastLoginAt': lastLoginAt.millisecondsSinceEpoch,
        });
  }

  // ── Classes ───────────────────────────────────────────────────────

  Stream<List<ClassGroup>> classesStream(String schoolId) {
    return _db
        .collection('schools')
        .doc(schoolId)
        .collection('classes')
        .orderBy('grade')
        .orderBy('suffix')
        .snapshots()
        .map((snap) =>
            snap.docs.map((doc) => ClassGroup.fromMap(doc.data(), doc.id)).toList());
  }

  Future<String> addClass(String schoolId, ClassGroup classGroup) async {
    try {
      print('Creating class: ${classGroup.name} for school: $schoolId');
      final doc = await _db
          .collection('schools')
          .doc(schoolId)
          .collection('classes')
          .add(classGroup.toMap());
      print('Class created successfully with ID: ${doc.id}');
      return doc.id;
    } catch (e) {
      print('Error creating class ${classGroup.name}: $e');
      rethrow;
    }
  }

  Future<void> updateClass(
      String schoolId, String classId, Map<String, dynamic> data) async {
    await _db
        .collection('schools')
        .doc(schoolId)
        .collection('classes')
        .doc(classId)
        .update(data);
  }

  Future<void> deleteClass(String schoolId, String classId) async {
    await _db
        .collection('schools')
        .doc(schoolId)
        .collection('classes')
        .doc(classId)
        .delete();
  }

  // ── Reward Actions ────────────────────────────────────────────────

  Stream<List<RewardAction>> rewardActionsStream(String schoolId) {
    return _db
        .collection('schools')
        .doc(schoolId)
        .collection('rewardActions')
        .orderBy('order')
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => RewardAction.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<List<RewardAction>> getRewardActions(String schoolId) async {
    final snap = await _db
        .collection('schools')
        .doc(schoolId)
        .collection('rewardActions')
        .get();
    return snap.docs
        .map((doc) => RewardAction.fromMap(doc.data(), doc.id))
        .toList();
  }

  Future<void> seedDefaultRewardActions(String schoolId) async {
    final batch = _db.batch();
    final collection = _db
        .collection('schools')
        .doc(schoolId)
        .collection('rewardActions');

    for (int i = 0; i < DefaultRewardActions.actions.length; i++) {
      final action = DefaultRewardActions.actions[i];
      batch.set(collection.doc(), {
        ...action,
        'active': true,
        'hidden': false,
        'order': i,
      });
    }
    await batch.commit();
  }

  Future<String> addRewardAction(String schoolId, RewardAction action) async {
    final doc = await _db
        .collection('schools')
        .doc(schoolId)
        .collection('rewardActions')
        .add(action.toMap());
    return doc.id;
  }

  Future<void> updateRewardAction(
      String schoolId, String actionId, Map<String, dynamic> data) async {
    await _db
        .collection('schools')
        .doc(schoolId)
        .collection('rewardActions')
        .doc(actionId)
        .update(data);
  }

  // ── History / Transactions ────────────────────────────────────────

  Future<String> addTransaction(
      String schoolId, PointTransaction transaction) async {
    final doc = await _db
        .collection('schools')
        .doc(schoolId)
        .collection('history')
        .add(transaction.toMap());
    return doc.id;
  }

  Future<void> deleteTransaction(String schoolId, String transactionId) async {
    await _db
        .collection('schools')
        .doc(schoolId)
        .collection('history')
        .doc(transactionId)
        .delete();
  }

  Stream<List<PointTransaction>> historyStream(
    String schoolId, {
    String? teacherId,
    String? classId,
    String? actionId,
    DateTime? startDate,
    DateTime? endDate,
    int limit = 50,
  }) {
    Query query = _db
        .collection('schools')
        .doc(schoolId)
        .collection('history')
        .orderBy('timestamp', descending: true);

    if (teacherId != null) {
      query = query.where('teacherId', isEqualTo: teacherId);
    }
    if (classId != null) {
      query = query.where('classId', isEqualTo: classId);
    }
    if (actionId != null) {
      query = query.where('actionId', isEqualTo: actionId);
    }
    if (startDate != null) {
      query = query.where('timestamp',
          isGreaterThanOrEqualTo: startDate.millisecondsSinceEpoch);
    }
    if (endDate != null) {
      query = query.where('timestamp',
          isLessThanOrEqualTo: endDate.millisecondsSinceEpoch);
    }

    return query.limit(limit).snapshots().map((snap) => snap.docs
        .map((doc) => PointTransaction.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList());
  }

  // ── Leaderboard Access Control ────────────────────────────────────────

  Future<void> updateLeaderboardAccessMode(String schoolId, String accessMode) async {
    await _db.collection('schools').doc(schoolId).update({
      'leaderboardAccessMode': accessMode,
    });
  }

  Future<void> updateLeaderboardCredentials(String schoolId, String username, String password) async {
    await _db.collection('schools').doc(schoolId).update({
      'leaderboardCredentials': {
        'username': username,
        'password': password, // In production, this should be hashed
        'updatedAt': DateTime.now().millisecondsSinceEpoch,
      },
    });
  }

  Future<void> clearLeaderboardCredentials(String schoolId) async {
    await _db.collection('schools').doc(schoolId).update({
      'leaderboardCredentials': FieldValue.delete(),
    });
  }

  Future<Map<String, dynamic>?> getLeaderboardCredentials(String schoolId) async {
    final doc = await _db.collection('schools').doc(schoolId).get();
    if (!doc.exists) return null;
    final data = doc.data();
    return data?['leaderboardCredentials'] as Map<String, dynamic>?;
  }

  Future<String?> getLeaderboardAccessMode(String schoolId) async {
    try {
      print('FirestoreService: Getting access mode for school $schoolId');
      final doc = await _db.collection('schools').doc(schoolId).get();
      if (!doc.exists) {
        print('FirestoreService: School document $schoolId does not exist');
        return null;
      }
      final data = doc.data();
      print('FirestoreService: School document data keys: ${data?.keys.toList()}');
      final accessMode = data?['leaderboardAccessMode'] as String?;
      print('FirestoreService: Raw access mode data: $data');
      print('FirestoreService: Extracted access mode: $accessMode');
      
      // Check if accessMode is null or empty, default to 'public'
      if (accessMode == null || accessMode.isEmpty) {
        print('FirestoreService: Access mode is null or empty, defaulting to public');
        return 'public';
      }
      
      return accessMode;
    } catch (e) {
      print('FirestoreService: Error getting access mode for $schoolId: $e');
      return 'public'; // Default to public on error
    }
  }
}
