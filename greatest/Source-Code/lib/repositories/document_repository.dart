import 'dart:io';

import 'package:uuid/uuid.dart';

import '../models/gov_document.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';

class DocumentRepository {
  final FirestoreService _firestoreService;
  final StorageService _storageService;
  final Uuid _uuid = const Uuid();

  DocumentRepository({
    FirestoreService? firestoreService,
    StorageService? storageService,
  })  : _firestoreService = firestoreService ?? FirestoreService(),
        _storageService = storageService ?? StorageService();

  Stream<List<GovDocument>> watchUserDocuments(String userId) {
    return _firestoreService.documents
        .where('userId', isEqualTo: userId)
        .orderBy('uploadedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => GovDocument.fromMap(doc.data(), docId: doc.id))
            .toList());
  }

  Future<GovDocument> uploadDocument({
    required String userId,
    required String title,
    required String category,
    required File file,
    required String fileName,
  }) async {
    final docId = _uuid.v4();
    final storagePath =
        'users/$userId/documents/${DateTime.now().millisecondsSinceEpoch}_$fileName';
    final result =
        await _storageService.uploadFile(file: file, path: storagePath);
    final sizeBytes = await file.length();

    final document = GovDocument(
      id: docId,
      userId: userId,
      title: title.trim(),
      category: category,
      fileName: fileName,
      downloadUrl: result.downloadUrl,
      storagePath: result.storagePath,
      sizeBytes: sizeBytes,
      uploadedAt: DateTime.now(),
    );

    await _firestoreService.documents.doc(docId).set(document.toMap());
    return document;
  }

  Future<void> deleteDocument(GovDocument document) async {
    await _storageService.deleteFile(document.storagePath);
    await _firestoreService.documents.doc(document.id).delete();
  }
}
