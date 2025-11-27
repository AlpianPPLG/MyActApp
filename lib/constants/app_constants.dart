class AppConstants {
  // App Info
  static const String appName = 'My Activity';
  static const String appVersion = '1.0.0';
  
  // Storage Keys
  static const String keyToken = 'auth_token';
  static const String keyUserId = 'user_id';
  static const String keyUsername = 'username';
  static const String keyEmail = 'email';
  static const String keyThemeMode = 'theme_mode';
  
  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;
  
  // Image
  static const int maxImageSize = 5 * 1024 * 1024; // 5MB
  static const int maxImagesPerActivity = 10;
  static const List<String> allowedImageTypes = ['jpg', 'jpeg', 'png', 'webp'];
  
  // Mood Scores
  static const Map<int, String> moodLabels = {
    1: 'Very Bad',
    2: 'Bad',
    3: 'Neutral',
    4: 'Good',
    5: 'Excellent',
  };
  
  static const Map<int, String> moodEmojis = {
    1: '😢',
    2: '😕',
    3: '😐',
    4: '😊',
    5: '😄',
  };
  
  // Goal Period Types
  static const List<String> goalPeriods = ['daily', 'weekly', 'monthly'];
  
  // Default Category Icons
  static const Map<String, String> categoryIcons = {
    'work': 'work',
    'personal': 'person',
    'health': 'favorite',
    'finance': 'attach_money',
    'education': 'school',
    'social': 'people',
    'entertainment': 'movie',
    'food': 'restaurant',
    'travel': 'flight',
    'shopping': 'shopping_cart',
  };
  
  // Default Category Colors
  static const List<String> categoryColors = [
    '0xFF6366F1', // Indigo
    '0xFF8B5CF6', // Purple
    '0xFFEC4899', // Pink
    '0xFFEF4444', // Red
    '0xFFF59E0B', // Amber
    '0xFF10B981', // Green
    '0xFF3B82F6', // Blue
    '0xFF06B6D4', // Cyan
    '0xFF14B8A6', // Teal
    '0xFFF97316', // Orange
  ];
  
  // Validation
  static const int minPasswordLength = 6;
  static const int maxPasswordLength = 50;
  static const int minUsernameLength = 3;
  static const int maxUsernameLength = 30;
  
  // Date Formats
  static const String dateFormat = 'dd MMM yyyy';
  static const String timeFormat = 'HH:mm';
  static const String dateTimeFormat = 'dd MMM yyyy, HH:mm';
  static const String apiDateFormat = 'yyyy-MM-dd';
  
  // Error Messages
  static const String errorNetwork = 'Network error. Please check your connection.';
  static const String errorServer = 'Server error. Please try again later.';
  static const String errorUnknown = 'An unknown error occurred.';
  static const String errorUnauthorized = 'Session expired. Please login again.';
}
