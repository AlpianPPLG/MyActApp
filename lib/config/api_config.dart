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
  static const String activities = '/activity';
  static const String createActivity = '/activity';
  static String updateActivity(int id) => '/activity/$id';
  static String deleteActivity(int id) => '/activity/$id';
  static const String uploadImage = '/activity/upload';
  
  // Tag Endpoints
  static const String tags = '/tag';
  static const String createTag = '/tag';
  static String deleteTag(int id) => '/tag/$id';
  
  // Category Endpoints
  static const String categories = '/category';
  static const String createCategory = '/category';
  static String updateCategory(int id) => '/category/$id';
  static String deleteCategory(int id) => '/category/$id';
  
  // Goal Endpoints
  static const String goals = '/goal';
  static const String createGoal = '/goal';
  static String deleteGoal(int id) => '/goal/$id';
  
  // Analytics Endpoints
  static const String moodTrend = '/analytics/mood-trend';
  static const String categoryDistribution = '/analytics/category-distribution';
  static const String activityHeatmap = '/analytics/heatmap';
  
  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
