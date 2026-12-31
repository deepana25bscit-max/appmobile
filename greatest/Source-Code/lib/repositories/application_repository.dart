import 'dart:io';

import 'package:uuid/uuid.dart';

import '../models/gov_service.dart';
import '../models/service_application.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';

class ApplicationRepository {
  final FirestoreService _firestoreService;
  final StorageService _storageService;
  final Uuid _uuid = const Uuid();

  ApplicationRepository({
    FirestoreService? firestoreService,
    StorageService? storageService,
  })  : _firestoreService = firestoreService ?? FirestoreService(),
        _storageService = storageService ?? StorageService();

  Stream<List<ServiceApplication>> watchUserApplications(String userId) {
    return _firestoreService.applications
        .where('userId', isEqualTo: userId)
        .orderBy('submittedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ServiceApplication.fromMap(doc.data(), docId: doc.id))
            .toList());
  }

  Future<ServiceApplication> submitApplication({
    required String userId,
    required GovService service,
    required String applicantName,
    required String applicantPhone,
    required String applicantAddress,
    String notes = '',
    List<File> attachments = const [],
    List<String> attachmentFileNames = const [],
  }) async {
    final appId = 'APP-${_uuid.v4().substring(0, 8).toUpperCase()}';
    final urls = <String>[];
    final names = <String>[];

    for (var i = 0; i < attachments.length; i++) {
      final file = attachments[i];
      final rawName = i < attachmentFileNames.length
          ? attachmentFileNames[i]
          : 'attachment_${i + 1}';
      final path = 'users/$userId/applications/$appId/${DateTime.now().millisecondsSinceEpoch}_$rawName';
      final result = await _storageService.uploadFile(file: file, path: path);
      urls.add(result.downloadUrl);
      names.add(rawName);
    }

    final now = DateTime.now();
    final application = ServiceApplication(
      id: appId,
      userId: userId,
      serviceId: service.id,
      serviceTitle: service.title,
      department: service.department,
      applicantName: applicantName.trim(),
      applicantPhone: applicantPhone.trim(),
      applicantAddress: applicantAddress.trim(),
      notes: notes.trim(),
      status: ApplicationStatus.submitted,
      feePaid: service.fee,
      attachmentUrls: urls,
      attachmentNames: names,
      remarks: 'Application submitted successfully. Under initial screening.',
      submittedAt: now,
      updatedAt: now,
    );

    await _firestoreService.applications.doc(appId).set(application.toMap());
    return application;
  }

  Future<void> cancelApplication(String applicationId) async {
    await _firestoreService.applications.doc(applicationId).delete();
  }
}
