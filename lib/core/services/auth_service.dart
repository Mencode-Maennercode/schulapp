import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/teacher.dart';

final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  return FirebaseAuth.instance;
});

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(firebaseAuthProvider).authStateChanges();
});

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(ref);
});

class AuthService {
  final Ref _ref;

  AuthService(this._ref);

  FirebaseAuth get _auth => _ref.read(firebaseAuthProvider);
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  /// Sucht die Schul-ID anhand der Email-Adresse in allen Whitelists.
  /// Gibt null zurück wenn keine Schule gefunden.
  Future<String?> lookupSchoolByEmail(String email) async {
    final schoolsSnapshot = await _firestore.collection('schools').get();
    for (final school in schoolsSnapshot.docs) {
      final whitelistDoc = await _firestore
          .collection('schools')
          .doc(school.id)
          .collection('whitelist')
          .doc(email.toLowerCase())
          .get();
      if (whitelistDoc.exists) return school.id;
    }
    return null;
  }

  /// Login – Schul-ID wird automatisch anhand der Email ermittelt.
  /// Gibt die gefundene schoolId zurück.
  Future<({UserCredential credential, String schoolId})> signInWithEmail(
    String email,
    String password,
  ) async {
    // Zuerst anmelden, dann Schule suchen
    final userCredential = await _auth.signInWithEmailAndPassword(
      email: email.toLowerCase(),
      password: password,
    );

    final schoolId = await lookupSchoolByEmail(email);
    if (schoolId == null) {
      await signOut();
      throw WhitelistException(
        'Ihre E-Mail-Adresse ($email) ist keiner Schule zugeordnet. Bitte kontaktieren Sie Ihren Administrator.',
      );
    }

    await _ensureTeacherProfile(schoolId, userCredential.user!);
    return (credential: userCredential, schoolId: schoolId);
  }

  /// Registrierung – Schul-ID wird automatisch anhand der Email ermittelt.
  /// Gibt die gefundene schoolId zurück.
  /// Name ist optional - wird aus Whitelist gelesen falls nicht angegeben.
  Future<({UserCredential credential, String schoolId})> registerWithEmail(
    String email,
    String password,
    String? name,
  ) async {
    // Schule anhand Email suchen
    final schoolId = await lookupSchoolByEmail(email);
    if (schoolId == null) {
      throw WhitelistException(
        'Ihre E-Mail-Adresse ($email) ist nicht freigeschaltet. Bitte kontaktieren Sie Ihren Administrator.',
      );
    }

    // Whitelist-Eintrag lesen für isInitialAdmin und Namen
    final whitelistDoc = await _firestore
        .collection('schools')
        .doc(schoolId)
        .collection('whitelist')
        .doc(email.toLowerCase())
        .get();

    // Account erstellen
    final userCredential = await _auth.createUserWithEmailAndPassword(
      email: email.toLowerCase(),
      password: password,
    );

    // Name aus Whitelist oder Parameter verwenden
    final whitelistData = whitelistDoc.data();
    final displayName = name ?? whitelistData?['name'] as String? ?? email.split('@').first;
    await userCredential.user?.updateDisplayName(displayName);

    final isInitialAdmin = whitelistData?['isInitialAdmin'] ?? false;
    await _ensureTeacherProfile(
      schoolId,
      userCredential.user!,
      isAdmin: isInitialAdmin,
      name: displayName,
    );

    return (credential: userCredential, schoolId: schoolId);
  }

  Future<void> _ensureTeacherProfile(
    String schoolId,
    User user, {
    bool isAdmin = false,
    String? name,
  }) async {
    final teacherRef = _firestore
        .collection('schools')
        .doc(schoolId)
        .collection('users')
        .doc(user.uid);

    final doc = await teacherRef.get();
    
    if (!doc.exists) {
      // Check if there's an orphaned profile with matching email (admin-created but never logged in)
      final orphanedProfile = await _findOrphanedProfileByEmail(schoolId, user.email ?? '');
      
      if (orphanedProfile != null) {
        // Merge orphaned profile data with user data
        // Use the admin-set name from whitelist/orphaned profile unless user explicitly provides one
        final orphanedData = orphanedProfile['data'] as Map<String, dynamic>;
        final orphanedId = orphanedProfile['id'] as String;
        
        // Prefer: whitelist name > orphaned profile name > user-provided name > displayName
        final whitelistDoc = await _firestore
            .collection('schools')
            .doc(schoolId)
            .collection('whitelist')
            .doc((user.email ?? '').toLowerCase())
            .get();
        final whitelistName = whitelistDoc.data()?['name'] as String?;
        
        final resolvedName = (whitelistName != null && whitelistName.isNotEmpty)
            ? whitelistName
            : (orphanedData['name'] as String? ?? name ?? user.displayName ?? user.email ?? 'Unbekannt');
        
        // Create new profile with correct UID, inheriting admin rights from orphaned profile
        await teacherRef.set({
          'name': resolvedName,
          'email': user.email ?? '',
          'isAdmin': isAdmin || (orphanedData['isAdmin'] ?? false),
          'assignedClassIds': orphanedData['assignedClassIds'] ?? [],
          'createdAt': orphanedData['createdAt'] ?? DateTime.now().millisecondsSinceEpoch,
          'hasRegistered': true,
          'lastLoginAt': DateTime.now().millisecondsSinceEpoch,
        });
        
        // Delete the orphaned profile
        await _firestore
            .collection('schools')
            .doc(schoolId)
            .collection('users')
            .doc(orphanedId)
            .delete();
      } else {
        // No orphaned profile, create fresh
        // Check whitelist for admin-set name
        final whitelistDoc = await _firestore
            .collection('schools')
            .doc(schoolId)
            .collection('whitelist')
            .doc((user.email ?? '').toLowerCase())
            .get();
        final whitelistData = whitelistDoc.data();
        final whitelistName = whitelistData?['name'] as String?;
        final whitelistIsAdmin = whitelistData?['isInitialAdmin'] ?? false;
        
        final resolvedName = (whitelistName != null && whitelistName.isNotEmpty)
            ? whitelistName
            : (name ?? user.displayName ?? user.email ?? 'Unbekannt');
        
        await teacherRef.set({
          'name': resolvedName,
          'email': user.email ?? '',
          'isAdmin': isAdmin || whitelistIsAdmin,
          'assignedClassIds': [],
          'createdAt': DateTime.now().millisecondsSinceEpoch,
          'hasRegistered': true,
          'lastLoginAt': DateTime.now().millisecondsSinceEpoch,
        });
      }
    } else {
      // Profile exists, ensure email is current and update registration status
      final updateData = <String, dynamic>{
        'email': user.email ?? '',
        'hasRegistered': true,
        'lastLoginAt': DateTime.now().millisecondsSinceEpoch,
      };
      if (name != null && name.isNotEmpty) {
        updateData['name'] = name;
      }
      await teacherRef.update(updateData);
    }
  }

  /// Find orphaned teacher profile created by admin but never logged in
  /// These profiles don't have a valid Firebase Auth UID
  Future<Map<String, dynamic>?> _findOrphanedProfileByEmail(
    String schoolId,
    String email,
  ) async {
    if (email.isEmpty) return null;
    
    final usersSnapshot = await _firestore
        .collection('schools')
        .doc(schoolId)
        .collection('users')
        .where('email', isEqualTo: email.toLowerCase())
        .get();
    
    // Look for profiles that are placeholders or have non-standard UIDs
    for (final doc in usersSnapshot.docs) {
      final data = doc.data();
      // Check for placeholder flag (set by MegaAdmin) or non-standard UID
      if (data['isPlaceholder'] == true || 
          doc.id.startsWith('_placeholder_') ||
          doc.id.length != 28) {
        return {
          'id': doc.id,
          'data': data,
        };
      }
    }
    
    return null;
  }

  Future<Teacher?> getCurrentTeacher(String schoolId) async {
    final user = currentUser;
    if (user == null) return null;

    final doc = await _firestore
        .collection('schools')
        .doc(schoolId)
        .collection('users')
        .doc(user.uid)
        .get();

    if (!doc.exists) return null;
    return Teacher.fromMap(doc.data()!, user.uid);
  }

  Stream<Teacher?> teacherStream(String schoolId) {
    final user = currentUser;
    if (user == null) return Stream.value(null);

    return _firestore
        .collection('schools')
        .doc(schoolId)
        .collection('users')
        .doc(user.uid)
        .snapshots()
        .map((doc) {
      if (!doc.exists) return null;
      return Teacher.fromMap(doc.data()!, user.uid);
    });
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email.toLowerCase());
  }
}

class WhitelistException implements Exception {
  final String message;
  WhitelistException(this.message);

  @override
  String toString() => message;
}

/// Konvertiert Firebase-Fehler in benutzerfreundliche deutsche Nachrichten
String getFirebaseErrorMessage(Object error, {bool isRegister = false}) {
  final errorString = error.toString().toLowerCase();
  
  // Auth-Fehler
  if (errorString.contains('invalid-credential') || 
      errorString.contains('wrong-password') ||
      errorString.contains('user-not-found')) {
    return isRegister
        ? 'Registrierung fehlgeschlagen: E-Mail oder Passwort ist ungültig. Bitte überprüfen Sie Ihre Eingaben.'
        : 'Anmeldung fehlgeschlagen: E-Mail oder Passwort ist falsch. Bitte überprüfen Sie Ihre Eingaben oder nutzen Sie "Passwort vergessen?".';
  }
  
  if (errorString.contains('email-already-in-use')) {
    return 'Registrierung fehlgeschlagen: Diese E-Mail-Adresse ist bereits registriert. Bitte melden Sie sich an oder verwenden Sie eine andere E-Mail.';
  }
  
  if (errorString.contains('weak-password')) {
    return 'Registrierung fehlgeschlagen: Das Passwort ist zu schwach. Bitte verwenden Sie mindestens 6 Zeichen.';
  }
  
  if (errorString.contains('too-many-requests')) {
    return 'Zu viele Anmeldeversuche. Bitte warten Sie einige Minuten und versuchen Sie es erneut.';
  }
  
  if (errorString.contains('network-request-failed')) {
    return 'Verbindungsfehler: Bitte überprüfen Sie Ihre Internetverbindung und versuchen Sie es erneut.';
  }
  
  // Firestore-Fehler
  if (errorString.contains('permission-denied')) {
    return 'Zugriff verweigert: Sie haben keine Berechtigung für diese Aktion. Bitte kontaktieren Sie Ihren Administrator.';
  }
  
  if (errorString.contains('not-found')) {
    return 'Daten nicht gefunden: Die angeforderten Daten konnten nicht geladen werden. Bitte versuchen Sie es erneut.';
  }
  
  if (errorString.contains('unavailable')) {
    return 'Dienst nicht verfügbar: Der Server ist vorübergehend nicht erreichbar. Bitte versuchen Sie es in wenigen Minuten erneut.';
  }
  
  // Allgemeiner Fallback
  return isRegister
      ? 'Registrierung fehlgeschlagen: Ein unerwarteter Fehler ist aufgetreten. Bitte versuchen Sie es erneut oder kontaktieren Sie den Support.'
      : 'Anmeldung fehlgeschlagen: Ein unerwarteter Fehler ist aufgetreten. Bitte versuchen Sie es erneut oder kontaktieren Sie den Support.';
}
