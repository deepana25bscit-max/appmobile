abstract final class AppConstants {
  static const String appName = 'Citizen Services';
  static const String portalSubtitle = 'Government Services Portal';
  static const String helplineNumber = '1800-000-1234';
  static const String supportEmail = 'support@citizenservices.gov';

  // Firestore collections
  static const String usersCollection = 'users';
  static const String servicesCollection = 'services';
  static const String applicationsCollection = 'applications';
  static const String documentsCollection = 'documents';

  // Supported upload formats
  static const List<String> allowedDocumentExtensions = [
    'pdf',
    'jpg',
    'jpeg',
    'png',
  ];
}
