class ApiConfig {
  // Base URL - Change this to your server IP/domain
  static const String baseUrl = 'http://localhost:3000';
  
  // API Version
  static const String apiVersion = '/api/v1';
  
  // Full API URL
  static String get apiUrl => '$baseUrl$apiVersion';
  
  // Auth Endpoints
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String profile = '/auth/profile';
  static const String updateProfile = '/auth/profile';
  static const String deleteAccount = '/auth/account';
  
  // Activity Endpoints
  static const String activities = '/activity/all';
  static const String createActivity = '/activity/create';
  static String updateActivity(int id) => '/activity/$id';
  static String deleteActivity(int id) => '/activity/$id';
  static const String uploadImage = '/activity/upload';
  
  // Tag Endpoints
  static const String tags = '/tag/all';
  static const String createTag = '/tag/create';
  static String deleteTag(int id) => '/tag/$id';
  
  // Category Endpoints
  static const String categories = '/category/all';
  static const String createCategory = '/category/create';
  static String updateCategory(int id) => '/category/$id';
  static String deleteCategory(int id) => '/category/$id';
  
  // Goal Endpoints
  static const String goals = '/goal/all';
  static const String createGoal = '/goal/create';
  static String deleteGoal(int id) => '/goal/$id';
  
  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
