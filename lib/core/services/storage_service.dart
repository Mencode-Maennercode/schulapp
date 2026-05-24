import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService();
});

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String> uploadSchoolLogo(
    String schoolId,
    Uint8List fileBytes,
    String fileName,
  ) async {
    final extension = fileName.split('.').last.toLowerCase();
    final ref = _storage.ref('schools/$schoolId/logo.$extension');

    final metadata = SettableMetadata(
      contentType: _getContentType(extension),
      customMetadata: {'schoolId': schoolId},
    );

    final uploadTask = ref.putData(fileBytes, metadata);
    final snapshot = await uploadTask;
    return await snapshot.ref.getDownloadURL();
  }

  String _getContentType(String extension) {
    switch (extension) {
      case 'png':
        return 'image/png';
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'gif':
        return 'image/gif';
      case 'svg':
        return 'image/svg+xml';
      case 'webp':
        return 'image/webp';
      default:
        return 'application/octet-stream';
    }
  }

  Future<void> deleteSchoolLogo(String schoolId) async {
    try {
      final listResult = await _storage.ref('schools/$schoolId').listAll();
      for (final item in listResult.items) {
        if (item.name.startsWith('logo')) {
          await item.delete();
        }
      }
    } catch (_) {
      // Logo might not exist, that's fine
    }
  }
}
