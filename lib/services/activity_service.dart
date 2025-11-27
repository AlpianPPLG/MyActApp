import '../config/api_config.dart';
import '../models/activity_model.dart';
import 'api_client.dart';

class ActivityService {
  final ApiClient _apiClient = ApiClient();

  // Get All Activities
  Future<List<ActivityModel>> getAllActivities() async {
    final response = await _apiClient.get(ApiConfig.activities);

    if (response.data['success'] == true) {
      final List<dynamic> data = response.data['data'] as List<dynamic>;
      return data.map((json) => ActivityModel.fromJson(json)).toList();
    } else {
      throw response.data['message'] ?? 'Failed to load activities';
    }
  }

  // Create Activity
  Future<ActivityModel> createActivity({
    required String title,
    String? description,
    int? categoryId,
    String? locationName,
    double? latitude,
    double? longitude,
    int? durationMinutes,
    int? moodScore,
    List<int>? tagIds,
    List<String>? imageUrls,
  }) async {
    final data = {
      'title': title,
      'description': description,
      'category_id': categoryId,
      'location_name': locationName,
      'latitude': latitude,
      'longitude': longitude,
      'duration_minutes': durationMinutes,
      'mood_score': moodScore,
      'tags': tagIds,
      'images': imageUrls,
    };

    final response = await _apiClient.post(
      ApiConfig.createActivity,
      data: data,
    );

    if (response.data['success'] == true) {
      // Fetch the created activity
      return await getAllActivities().then((list) => list.first);
    } else {
      throw response.data['message'] ?? 'Failed to create activity';
    }
  }

  // Update Activity
  Future<void> updateActivity({
    required int id,
    required String title,
    String? description,
    int? categoryId,
    String? locationName,
    double? latitude,
    double? longitude,
    int? durationMinutes,
    int? moodScore,
    List<int>? tagIds,
    List<String>? imageUrls,
  }) async {
    final data = {
      'title': title,
      'description': description,
      'category_id': categoryId,
      'location_name': locationName,
      'latitude': latitude,
      'longitude': longitude,
      'duration_minutes': durationMinutes,
      'mood_score': moodScore,
      'tags': tagIds,
      'images': imageUrls,
    };

    final response = await _apiClient.put(
      ApiConfig.updateActivity(id),
      data: data,
    );

    if (response.data['success'] != true) {
      throw response.data['message'] ?? 'Failed to update activity';
    }
  }

  // Delete Activity
  Future<void> deleteActivity(int id) async {
    final response = await _apiClient.delete(ApiConfig.deleteActivity(id));

    if (response.data['success'] != true) {
      throw response.data['message'] ?? 'Failed to delete activity';
    }
  }

  // Upload Image
  Future<String> uploadImage(String filePath) async {
    final response = await _apiClient.uploadFile(
      ApiConfig.uploadImage,
      filePath,
      fieldName: 'image',
    );

    if (response.data['success'] == true) {
      return response.data['data']['imageUrl'] as String;
    } else {
      throw response.data['message'] ?? 'Failed to upload image';
    }
  }
}
