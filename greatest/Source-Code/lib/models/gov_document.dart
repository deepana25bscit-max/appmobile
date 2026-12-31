import 'package:cloud_firestore/cloud_firestore.dart';

class GovDocument {
  final String id;
  final String userId;
  final String title;
  final String category;
  final String fileName;
  final String downloadUrl;
  final String storagePath;
  final int sizeBytes;
  final DateTime uploadedAt;

  const GovDocument({
    required this.id,
    required this.userId,
    required this.title,
    required this.category,
    required this.fileName,
    required this.downloadUrl,
    required this.storagePath,
    required this.sizeBytes,
    required this.uploadedAt,
  });

  String get formattedSize {
    if (sizeBytes < 1024) return '$sizeBytes B';
    if (sizeBytes < 1024 * 1024) {
      return '${(sizeBytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'title': title,
        'category': category,
        'fileName': fileName,
        'downloadUrl': downloadUrl,
        'storagePath': storagePath,
        'sizeBytes': sizeBytes,
        'uploadedAt': Timestamp.fromDate(uploadedAt),
      };

  factory GovDocument.fromMap(Map<String, dynamic> map, {String? docId}) {
    final rawDate = map['uploadedAt'];
    DateTime uploaded;
    if (rawDate is Timestamp) {
      uploaded = rawDate.toDate();
    } else if (rawDate is String) {
      uploaded = DateTime.tryParse(rawDate) ?? DateTime.now();
    } else {
      uploaded = DateTime.now();
    }

    return GovDocument(
      id: docId ?? map['id'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      title: map['title'] as String? ?? 'Document',
      category: map['category'] as String? ?? 'Identity',
      fileName: map['fileName'] as String? ?? '',
      downloadUrl: map['downloadUrl'] as String? ?? '',
      storagePath: map['storagePath'] as String? ?? '',
      sizeBytes: (map['sizeBytes'] as num?)?.toInt() ?? 0,
      uploadedAt: uploaded,
    );
  }
}
