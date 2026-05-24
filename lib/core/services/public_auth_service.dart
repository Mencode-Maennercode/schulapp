import 'dart:convert';
import 'dart:html' as html;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'firestore_service.dart';

final publicAuthProvider = Provider<PublicAuthService>((ref) {
  return PublicAuthService(ref.read(firestoreServiceProvider));
});

class PublicAuthService {
  final FirestoreService _firestoreService;
  static const String _sessionKey = 'leaderboard_auth_session';
  
  PublicAuthService(this._firestoreService);

  Future<bool> authenticate(String schoolId, String username, String password) async {
    try {
      final credentials = await _firestoreService.getLeaderboardCredentials(schoolId);
      if (credentials == null) return false;

      final storedUsername = credentials['username'] as String?;
      final storedPassword = credentials['password'] as String?;

      if (storedUsername == null || storedPassword == null) return false;

      if (username == storedUsername && password == storedPassword) {
        // Store successful authentication session
        _storeSession(schoolId, username);
        return true;
      }
      return false;
    } catch (e) {
      if (kDebugMode) print('Authentication error: $e');
      return false;
    }
  }

  bool isAuthenticated(String schoolId) {
    try {
      final sessionData = html.window.sessionStorage[_sessionKey];
      if (sessionData == null) return false;

      final session = json.decode(sessionData) as Map<String, dynamic>;
      final sessionSchoolId = session['schoolId'] as String?;
      final sessionUsername = session['username'] as String?;
      final sessionTimestamp = session['timestamp'] as int?;

      if (sessionSchoolId == null || sessionUsername == null || sessionTimestamp == null) {
        return false;
      }

      // Check if session is for the correct school
      if (sessionSchoolId != schoolId) return false;

      // Check if session is still valid (24 hours)
      final now = DateTime.now().millisecondsSinceEpoch;
      final sessionAge = now - sessionTimestamp;
      const maxSessionAge = 24 * 60 * 60 * 1000; // 24 hours in milliseconds

      if (sessionAge > maxSessionAge) {
        clearSession();
        return false;
      }

      return true;
    } catch (e) {
      if (kDebugMode) print('Session validation error: $e');
      return false;
    }
  }

  void _storeSession(String schoolId, String username) {
    try {
      final sessionData = json.encode({
        'schoolId': schoolId,
        'username': username,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      });
      html.window.sessionStorage[_sessionKey] = sessionData;
    } catch (e) {
      if (kDebugMode) print('Session storage error: $e');
    }
  }

  void clearSession() {
    try {
      html.window.sessionStorage.remove(_sessionKey);
    } catch (e) {
      if (kDebugMode) print('Session clear error: $e');
    }
  }

  String? getCurrentUsername(String schoolId) {
    try {
      if (!isAuthenticated(schoolId)) return null;
      
      final sessionData = html.window.sessionStorage[_sessionKey];
      if (sessionData == null) return null;

      final session = json.decode(sessionData) as Map<String, dynamic>;
      return session['username'] as String?;
    } catch (e) {
      if (kDebugMode) print('Get username error: $e');
      return null;
    }
  }

  Future<String?> getAccessMode(String schoolId) async {
    try {
      final accessMode = await _firestoreService.getLeaderboardAccessMode(schoolId);
      print('PublicAuthService: Access mode for $schoolId: $accessMode');
      return accessMode;
    } catch (e) {
      if (kDebugMode) print('Get access mode error: $e');
      return null;
    }
  }
}
