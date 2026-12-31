class GovService {
  final String id;
  final String title;
  final String department;
  final String category;
  final String description;
  final String processingTime;
  final double fee;
  final List<String> requiredDocuments;
  final List<String> eligibility;
  final String iconName;
  final bool isActive;

  const GovService({
    required this.id,
    required this.title,
    required this.department,
    required this.category,
    required this.description,
    required this.processingTime,
    required this.fee,
    required this.requiredDocuments,
    required this.eligibility,
    this.iconName = 'description',
    this.isActive = true,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'department': department,
        'category': category,
        'description': description,
        'processingTime': processingTime,
        'fee': fee,
        'requiredDocuments': requiredDocuments,
        'eligibility': eligibility,
        'iconName': iconName,
        'isActive': isActive,
      };

  factory GovService.fromMap(Map<String, dynamic> map, {String? docId}) {
    return GovService(
      id: docId ?? map['id'] as String? ?? '',
      title: map['title'] as String? ?? 'Government Service',
      department: map['department'] as String? ?? 'General Department',
      category: map['category'] as String? ?? 'General',
      description: map['description'] as String? ?? '',
      processingTime: map['processingTime'] as String? ?? '7-10 working days',
      fee: (map['fee'] as num?)?.toDouble() ?? 0.0,
      requiredDocuments: List<String>.from(map['requiredDocuments'] ?? const []),
      eligibility: List<String>.from(map['eligibility'] ?? const []),
      iconName: map['iconName'] as String? ?? 'description',
      isActive: map['isActive'] as bool? ?? true,
    );
  }

  /// Default catalog used to seed Cloud Firestore on first launch.
  static List<GovService> get defaultCatalog => const [
        GovService(
          id: 'birth-certificate',
          title: 'Birth Certificate',
          department: 'Civil Registration Department',
          category: 'Certificates',
          description:
              'Apply for an official digital birth certificate or request a certified replacement copy.',
          processingTime: '5-7 working days',
          fee: 0,
          requiredDocuments: ['Hospital Birth Record', 'Parents ID Proof', 'Address Proof'],
          eligibility: ['Parent or legal guardian', 'Resident of the municipality'],
          iconName: 'child_care',
        ),
        GovService(
          id: 'income-certificate',
          title: 'Income Certificate',
          department: 'Revenue Department',
          category: 'Certificates',
          description:
              'Official annual household income proof required for scholarships, welfare, and subsidies.',
          processingTime: '7-10 working days',
          fee: 50,
          requiredDocuments: ['ID Proof', 'Address Proof', 'Salary Slip / Self Declaration'],
          eligibility: ['Permanent resident', 'Valid government ID holder'],
          iconName: 'account_balance_wallet',
        ),
        GovService(
          id: 'driving-license',
          title: 'Driving License Renewal',
          department: 'Transport Department',
          category: 'Transport',
          description:
              'Renew an expiring driving license online with digital document verification.',
          processingTime: '10-14 working days',
          fee: 200,
          requiredDocuments: ['Existing Driving License', 'Passport Photo', 'Medical Certificate'],
          eligibility: ['Valid license holder', 'Age 18 years or above'],
          iconName: 'directions_car',
        ),
        GovService(
          id: 'ration-card',
          title: 'Ration Card Update',
          department: 'Food & Civil Supplies',
          category: 'Welfare',
          description:
              'Add or update family members, change address, or apply for a new household ration card.',
          processingTime: '10-15 working days',
          fee: 0,
          requiredDocuments: ['Head of Family ID', 'Address Proof', 'Family Member IDs'],
          eligibility: ['Resident household', 'No duplicate active ration card'],
          iconName: 'shopping_basket',
        ),
        GovService(
          id: 'property-tax',
          title: 'Property Tax Assessment',
          department: 'Municipal Corporation',
          category: 'Tax & Billing',
          description:
              'View assessment details, calculate annual municipal property tax, and submit payment proof.',
          processingTime: '3-5 working days',
          fee: 100,
          requiredDocuments: ['Property Deed / Title', 'Previous Tax Receipt', 'Owner ID Proof'],
          eligibility: ['Registered property owner'],
          iconName: 'home_work',
        ),
        GovService(
          id: 'water-connection',
          title: 'New Water Connection',
          department: 'Water Supply Board',
          category: 'Utilities',
          description:
              'Request a new residential or commercial municipal drinking water pipeline connection.',
          processingTime: '7-12 working days',
          fee: 500,
          requiredDocuments: ['Ownership Proof', 'Site Plan', 'Owner ID Proof'],
          eligibility: ['Property within municipal water zone'],
          iconName: 'water_drop',
        ),
      ];
}
