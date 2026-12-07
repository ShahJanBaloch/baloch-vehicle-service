// App-wide constants for Baloch Vehicle Service

class AppConstants {
  // Storage Keys
  static const String userTokenKey = 'user_token';
  static const String userDataKey = 'user_data';
  static const String onboardingCompleteKey = 'onboarding_complete';
  static const String themeModeKey = 'theme_mode';
  static const String languageKey = 'language';

  // Supabase Table Names
  static const String profilesTable = 'profiles';
  static const String vehiclesTable = 'vehicles';
  static const String serviceCategoriesTable = 'service_categories';
  static const String bookingsTable = 'bookings';
  static const String serviceRecordsTable = 'service_records';
  static const String notificationsTable = 'notifications';

  // Booking Statuses
  static const String statusRequested = 'requested';
  static const String statusConfirmed = 'confirmed';
  static const String statusVehicleReceived = 'vehicle_received';
  static const String statusInProgress = 'in_progress';
  static const String statusCompleted = 'completed';
  static const String statusCancelled = 'cancelled';

  static const List<String> bookingStatuses = [
    statusRequested,
    statusConfirmed,
    statusVehicleReceived,
    statusInProgress,
    statusCompleted,
    statusCancelled,
  ];

  // Vehicle Types
  static const List<String> vehicleTypes = [
    'Car',
    'SUV',
    'Truck',
    'Motorcycle',
    'Van',
    'Other',
  ];

  // Fuel Types
  static const List<String> fuelTypes = [
    'Petrol',
    'Diesel',
    'Electric',
    'Hybrid',
    'CNG',
    'LPG',
  ];

  // Service Categories (Default)
  static const List<Map<String, String>> defaultServiceCategories = [
    {
      'name': 'General Maintenance',
      'description': 'Routine maintenance services'
    },
    {'name': 'Oil Change', 'description': 'Engine oil and filter replacement'},
    {'name': 'Brake Service', 'description': 'Brake inspection and repair'},
    {
      'name': 'Tire Service',
      'description': 'Tire rotation, balancing, replacement'
    },
    {
      'name': 'Battery Service',
      'description': 'Battery testing and replacement'
    },
    {
      'name': 'AC Service',
      'description': 'Air conditioning repair and recharge'
    },
    {
      'name': 'Engine Diagnostics',
      'description': 'Computer diagnostics and repair'
    },
    {
      'name': 'Transmission Service',
      'description': 'Transmission fluid and repair'
    },
    {'name': 'Suspension Service', 'description': 'Shocks, struts, alignment'},
    {'name': 'Electrical Service', 'description': 'Electrical system repair'},
  ];

  // Validation
  static const int minPasswordLength = 8;
  static const int maxServiceDescriptionLength = 500;
  static const int maxVehicleDescriptionLength = 200;

  // Pagination
  static const int defaultPageSize = 20;

  // Image
  static const int maxImageSizeBytes = 5 * 1024 * 1024; // 5MB
  static const List<String> allowedImageExtensions = [
    'jpg',
    'jpeg',
    'png',
    'webp'
  ];

  // Date/Time
  static const String dateFormat = 'dd/MM/yyyy';
  static const String timeFormat = 'HH:mm';
  static const String dateTimeFormat = 'dd/MM/yyyy HH:mm';
  static const String serverDateFormat = 'yyyy-MM-dd';
  static const String serverTimeFormat = 'HH:mm:ss';
  static const String serverDateTimeFormat = 'yyyy-MM-ddTHH:mm:ss';

  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 300);
  static const Duration longAnimation = Duration(milliseconds: 500);

  // Spacing
  static const double spacingXS = 4.0;
  static const double spacingSM = 8.0;
  static const double spacingMD = 16.0;
  static const double spacingLG = 24.0;
  static const double spacingXL = 32.0;
  static const double spacingXXL = 48.0;

  // Border Radius
  static const double radiusSM = 8.0;
  static const double radiusMD = 12.0;
  static const double radiusLG = 16.0;
  static const double radiusXL = 24.0;
  static const double radiusFull = 9999.0;

  // Elevation
  static const double elevationSM = 1.0;
  static const double elevationMD = 4.0;
  static const double elevationLG = 8.0;

  // Booking Reference Prefix
  static const String bookingReferencePrefix = 'BVS';
}
