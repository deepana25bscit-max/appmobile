import 'package:cloud_firestore/cloud_firestore.dart';

enum ApplicationStatus {
  submitted,
  inReview,
  approved,
  rejected;

  String get label {
    switch (this) {
      case ApplicationStatus.submitted:
        return 'Submitted';
      case ApplicationStatus.inReview:
        return 'In Review';
      case ApplicationStatus.approved:
        return 'Approved';
      case ApplicationStatus.rejected:
        return 'Rejected';
    }
  }

  static ApplicationStatus fromString(String? value) {
    switch (value?.toLowerCase()) {
      case 'inreview':
      case 'in_review':
      case 'in review':
        return ApplicationStatus.inReview;
      case 'approved':
        return ApplicationStatus.approved;
      case 'rejected':
        return ApplicationStatus.rejected;
      default:
        return ApplicationStatus.submitted;
    }
  }
}

class ServiceApplication {
  final String id;
  final String userId;
  final String serviceId;
  final String serviceTitle;
  final String department;
  final String applicantName;
  final String applicantPhone;
  final String applicantAddress;
  final String notes;
  final ApplicationStatus status;
  final double feePaid;
  final List<String> attachmentUrls;
  final List<String> attachmentNames;
  final String remarks;
  final DateTime submittedAt;
  final DateTime updatedAt;

  const ServiceApplication({
    required this.id,
    required this.userId,
    required this.serviceId,
    required this.serviceTitle,
    required this.department,
    required this.applicantName,
    required this.applicantPhone,
    required this.applicantAddress,
    this.notes = '',
    this.status = ApplicationStatus.submitted,
    this.feePaid = 0,
    this.attachmentUrls = const [],
    this.attachmentNames = const [],
    this.remarks = 'Application received and queued for verification.',
    required this.submittedAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'serviceId': serviceId,
        'serviceTitle': serviceTitle,
        'department': department,
        'applicantName': applicantName,
        'applicantPhone': applicantPhone,
        'applicantAddress': applicantAddress,
        'notes': notes,
        'status': status.name,
        'feePaid': feePaid,
        'attachmentUrls': attachmentUrls,
        'attachmentNames': attachmentNames,
        'remarks': remarks,
        'submittedAt': Timestamp.fromDate(submittedAt),
        'updatedAt': Timestamp.fromDate(updatedAt),
      };

  factory ServiceApplication.fromMap(Map<String, dynamic> map, {String? docId}) {
    DateTime parseDate(dynamic raw) {
      if (raw is Timestamp) return raw.toDate();
      if (raw is String) return DateTime.tryParse(raw) ?? DateTime.now();
      return DateTime.now();
    }

    return ServiceApplication(
      id: docId ?? map['id'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      serviceId: map['serviceId'] as String? ?? '',
      serviceTitle: map['serviceTitle'] as String? ?? '',
      department: map['department'] as String? ?? '',
      applicantName: map['applicantName'] as String? ?? '',
      applicantPhone: map['applicantPhone'] as String? ?? '',
      applicantAddress: map['applicantAddress'] as String? ?? '',
      notes: map['notes'] as String? ?? '',
      status: ApplicationStatus.fromString(map['status'] as String?),
      feePaid: (map['feePaid'] as num?)?.toDouble() ?? 0,
      attachmentUrls: List<String>.from(map['attachmentUrls'] ?? const []),
      attachmentNames: List<String>.from(map['attachmentNames'] ?? const []),
      remarks: map['remarks'] as String? ?? '',
      submittedAt: parseDate(map['submittedAt']),
      updatedAt: parseDate(map['updatedAt']),
    );
  }
}
