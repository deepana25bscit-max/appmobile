import '../models/gov_service.dart';
import '../services/firestore_service.dart';

class ServiceRepository {
  final FirestoreService _firestoreService;

  ServiceRepository({FirestoreService? firestoreService})
      : _firestoreService = firestoreService ?? FirestoreService();

  Stream<List<GovService>> watchServices() {
    return _firestoreService.services
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isEmpty) {
        return GovService.defaultCatalog;
      }
      return snapshot.docs
          .map((doc) => GovService.fromMap(doc.data(), docId: doc.id))
          .toList();
    });
  }

  Future<void> seedDefaultServicesIfEmpty() async {
    final existing = await _firestoreService.services.limit(1).get();
    if (existing.docs.isNotEmpty) return;

    final batch = _firestoreService.services.firestore.batch();
    for (final service in GovService.defaultCatalog) {
      batch.set(_firestoreService.services.doc(service.id), service.toMap());
    }
    await batch.commit();
  }
}
