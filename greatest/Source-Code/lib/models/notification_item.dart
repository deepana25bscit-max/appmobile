import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationItem {
  final String id;
  final String title;
  final String message;
  final bool isRead;
  final DateTime createdAt;

  const NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    this.isRead = false,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'message': message,
        'isRead': isRead,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  factory NotificationItem.fromMap(Map<String, dynamic> map, {String? docId}) {
    final rawDate = map['createdAt'];
    final DateTime created = rawDate is Timestamp
        ? rawDate.toDate()
        : DateTime.tryParse(rawDate?.toString() ?? '') ?? DateTime.now();

    return NotificationItem(
      id: docId ?? map['id'] as String? ?? '',
      title: map['title'] as String? ?? 'Notification',
      message: map['message'] as String? ?? '',
      isRead: map['isRead'] as bool? ?? false,
      createdAt: created,
    );
  }
}
