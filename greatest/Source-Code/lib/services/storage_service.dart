import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';

class UploadResult {
  final String downloadUrl;
  final String storagePath;

  const UploadResult({
    required this.downloadUrl,
    required this.storagePath,
  });
}

class StorageService {
  final FirebaseStorage _storage;

  StorageService({FirebaseStorage? storage})
      : _storage = storage ?? FirebaseStorage.instance;

  Future<UploadResult> uploadFile({
    required File file,
    required String path,
    String? contentType,
  }) async {
    final ref = _storage.ref().child(path);
    final metadata =
        contentType != null ? SettableMetadata(contentType: contentType) : null;
    final task = await ref.putFile(file, metadata);
    final url = await task.ref.getDownloadURL();
    return UploadResult(downloadUrl: url, storagePath: path);
  }

  Future<void> deleteFile(String storagePath) async {
    if (storagePath.isEmpty) return;
    await _storage.ref().child(storagePath).delete();
  }
}
