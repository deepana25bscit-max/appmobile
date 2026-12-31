import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db;

  FirestoreService({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get users => _db.collection('users');
  CollectionReference<Map<String, dynamic>> get services =>
      _db.collection('services');
  CollectionReference<Map<String, dynamic>> get applications =>
      _db.collection('applications');
  CollectionReference<Map<String, dynamic>> get documents =>
      _db.collection('documents');
}
