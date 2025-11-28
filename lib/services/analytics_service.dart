import '../config/api_config.dart';
import 'api_client.dart';

class AnalyticsService {
  final ApiClient _apiClient = ApiClient();

  // Get Mood Trend
  Future<List<Map<String, dynamic>>> getMoodTrend() async {
    final response = await _apiClient.get(ApiConfig.moodTrend);

    if (response.data['success'] == true) {
      final List<dynamic> data = response.data['data'] as List<dynamic>;
      return data.map((item) => item as Map<String, dynamic>).toList();
    } else {
      throw response.data['message'] ?? 'Failed to load mood trend';
    }
  }

  // Get Category Distribution
  Future<List<Map<String, dynamic>>> getCategoryDistribution() async {
    final response = await _apiClient.get(ApiConfig.categoryDistribution);

    if (response.data['success'] == true) {
      final List<dynamic> data = response.data['data'] as List<dynamic>;
      return data.map((item) => item as Map<String, dynamic>).toList();
    } else {
      throw response.data['message'] ?? 'Failed to load category distribution';
    }
  }

  // Get Activity Heatmap
  Future<List<Map<String, dynamic>>> getActivityHeatmap() async {
    final response = await _apiClient.get(ApiConfig.activityHeatmap);

    if (response.data['success'] == true) {
      final List<dynamic> data = response.data['data'] as List<dynamic>;
      return data.map((item) => item as Map<String, dynamic>).toList();
    } else {
      throw response.data['message'] ?? 'Failed to load activity heatmap';
    }
  }
}
