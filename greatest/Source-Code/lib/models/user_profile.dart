import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  final String uid;
  final String fullName;
  final String email;
  final String phone;
  final String address;
  final String idNumber;
  final String role;
  final DateTime createdAt;

  const UserProfile({
    required this.uid,
    required this.fullName,
    required this.email,
    this.phone = '',
    this.address = '',
    this.idNumber = '',
    this.role = 'citizen',
    required this.createdAt,
  });

  UserProfile copyWith({
    String? fullName,
    String? phone,
    String? address,
    String? idNumber,
  }) {
    return UserProfile(
      uid: uid,
      fullName: fullName ?? this.fullName,
      email: email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      idNumber: idNumber ?? this.idNumber,
      role: role,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'address': address,
        'idNumber': idNumber,
        'role': role,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    final rawCreated = map['createdAt'];
    DateTime created;
    if (rawCreated is Timestamp) {
      created = rawCreated.toDate();
    } else if (rawCreated is String) {
      created = DateTime.tryParse(rawCreated) ?? DateTime.now();
    } else {
      created = DateTime.now();
    }
    return UserProfile(
      uid: map['uid'] as String? ?? '',
      fullName: map['fullName'] as String? ?? 'Citizen',
      email: map['email'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      address: map['address'] as String? ?? '',
      idNumber: map['idNumber'] as String? ?? '',
      role: map['role'] as String? ?? 'citizen',
      createdAt: created,
    );
  }
}
