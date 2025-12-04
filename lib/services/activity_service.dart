import 'package:image_picker/image_picker.dart';
import '../config/api_config.dart';
import '../models/activity_model.dart';
import 'api_client.dart';

class ActivityService {
  final ApiClient _apiClient = ApiClient();

  // Get All Activities with Pagination and Filters
  Future<Map<String, dynamic>> getAllActivities({
    int page = 1,
    int limit = 10,
    String? search,
    int? categoryId,
    int? moodScore,
    String? startDate,
    String? endDate,
    List<int>? tagIds,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page.toString(),
      'limit': limit.toString(),
    };

    if (search != null && search.isNotEmpty) {
      queryParams['search'] = search;
    }
    if (categoryId != null) {
      queryParams['category_id'] = categoryId.toString();
    }
    if (moodScore != null) {
      queryParams['mood_score'] = moodScore.toString();
    }
    if (startDate != null) {
      queryParams['start_date'] = startDate;
    }
    if (endDate != null) {
      queryParams['end_date'] = endDate;
    }
    if (tagIds != null && tagIds.isNotEmpty) {
      queryParams['tags'] = tagIds.join(',');
    }

    final response = await _apiClient.get(
      ApiConfig.activities,
      queryParameters: queryParams,
    );

    if (response.data['success'] == true) {
      final List<dynamic> data = response.data['data'] as List<dynamic>;
      final activities = data.map((json) => ActivityModel.fromJson(json)).toList();
      
      // Safe pagination parsing
      final paginationData = response.data['pagination'] as Map<String, dynamic>?;
      final pagination = <String, dynamic>{};
      
      if (paginationData != null) {
        pagination['page'] = (paginationData['page'] is int) 
            ? paginationData['page'] 
            : int.tryParse(paginationData['page'].toString()) ?? 1;
        pagination['limit'] = (paginationData['limit'] is int) 
            ? paginationData['limit'] 
            : int.tryParse(paginationData['limit'].toString()) ?? 10;
        pagination['total'] = (paginationData['total'] is int) 
            ? paginationData['total'] 
            : int.tryParse(paginationData['total'].toString()) ?? 0;
        pagination['pages'] = (paginationData['pages'] is int) 
            ? paginationData['pages'] 
            : int.tryParse(paginationData['pages'].toString()) ?? 1;
      }
      
      return {
        'activities': activities,
        'pagination': pagination,
      };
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
      final result = await getAllActivities(limit: 1);
      final activities = result['activities'] as List<ActivityModel>;
      return activities.first;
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
  Future<String> uploadImage(XFile file) async {
    final response = await _apiClient.uploadFile(
      ApiConfig.uploadImage,
      file,
      fieldName: 'image',
    );

    if (response.data['success'] == true) {
      return response.data['data']['imageUrl'] as String;
    } else {
      throw response.data['message'] ?? 'Failed to upload image';
    }
  }
}
