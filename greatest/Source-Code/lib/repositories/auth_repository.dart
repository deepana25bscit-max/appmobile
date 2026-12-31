import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_profile.dart';
import '../services/firebase_auth_service.dart';
import '../services/firestore_service.dart';

class AuthRepository {
  final FirebaseAuthService _authService;
  final FirestoreService _firestoreService;

  AuthRepository({
    FirebaseAuthService? authService,
    FirestoreService? firestoreService,
  })  : _authService = authService ?? FirebaseAuthService(),
        _firestoreService = firestoreService ?? FirestoreService();

  User? get currentUser => _authService.currentUser;

  Stream<User?> get authStateChanges => _authService.authStateChanges;

  Future<UserProfile?> getUserProfile(String uid) async {
    final doc = await _firestoreService.users.doc(uid).get();
    if (!doc.exists || doc.data() == null) return null;
    return UserProfile.fromMap(doc.data()!);
  }

  Stream<UserProfile?> watchUserProfile(String uid) {
    return _firestoreService.users.doc(uid).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return UserProfile.fromMap(doc.data()!);
    });
  }

  Future<UserProfile> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await _authService.signInWithEmail(
      email: email,
      password: password,
    );
    final uid = credential.user!.uid;
    final profile = await getUserProfile(uid);
    if (profile != null) return profile;

    final fallback = UserProfile(
      uid: uid,
      fullName: credential.user?.displayName ?? 'Citizen',
      email: email.trim(),
      createdAt: DateTime.now(),
    );
    await _firestoreService.users.doc(uid).set(fallback.toMap());
    return fallback;
  }

  Future<UserProfile> register({
    required String fullName,
    required String email,
    required String password,
    required String phone,
    String address = '',
    String idNumber = '',
  }) async {
    final credential = await _authService.registerWithEmail(
      email: email,
      password: password,
    );
    await _authService.updateDisplayName(fullName);

    final profile = UserProfile(
      uid: credential.user!.uid,
      fullName: fullName.trim(),
      email: email.trim(),
      phone: phone.trim(),
      address: address.trim(),
      idNumber: idNumber.trim(),
      createdAt: DateTime.now(),
    );
    await _firestoreService.users.doc(profile.uid).set(profile.toMap());
    return profile;
  }

  Future<void> updateProfile(UserProfile profile) async {
    await _firestoreService.users.doc(profile.uid).update({
      'fullName': profile.fullName,
      'phone': profile.phone,
      'address': profile.address,
      'idNumber': profile.idNumber,
    });
    await _authService.updateDisplayName(profile.fullName);
  }

  Future<void> sendPasswordReset(String email) =>
      _authService.sendPasswordReset(email);

  Future<void> signOut() => _authService.signOut();
}
