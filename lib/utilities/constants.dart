class AppConstants {
  static const String appName = 'AccessMap';
  static const String tagline = 'Making Public Spaces Accessible';

  // Firestore collections
  static const String usersCollection = 'users';
  static const String reportsCollection = 'reports';
  static const String departmentsCollection = 'departments';
  static const String notificationsCollection = 'notifications';
  static const String assignmentsCollection = 'assignments';

  // Roles
  static const String roleCitizen = 'CITIZEN';
  static const String roleAuthority = 'AUTHORITY';
  static const String roleAdmin = 'ADMIN';

  // Report statuses
  static const String statusPending = 'PENDING';
  static const String statusInProgress = 'IN_PROGRESS';
  static const String statusFixed = 'FIXED';

  // Categories
  static const List<String> categories = [
    'Broken ramps',
    'Blocked footpaths',
    'Missing tactile paving',
    'Out-of-order lifts',
    'Damaged accessible crossings',
    'Other accessibility barriers',
  ];

  static const List<String> defaultDepartments = [
    'Roads and Footpaths',
    'Public Infrastructure',
    'Accessibility Services',
    'Public Transport Facilities',
    'Municipal Maintenance',
  ];

  static const int maxImageSizeBytes = 5 * 1024 * 1024; // 5MB
}
