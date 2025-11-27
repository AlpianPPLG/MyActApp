import '../config/api_config.dart';
import '../models/tag_model.dart';
import 'api_client.dart';

class TagService {
  final ApiClient _apiClient = ApiClient();

  Future<List<TagModel>> getAllTags() async {
    final response = await _apiClient.get(ApiConfig.tags);

    if (response.data['success'] == true) {
      final List<dynamic> data = response.data['data'] as List<dynamic>;
      return data.map((json) => TagModel.fromJson(json)).toList();
    } else {
      throw response.data['message'] ?? 'Failed to load tags';
    }
  }

  Future<TagModel> createTag(String name) async {
    final response = await _apiClient.post(
      ApiConfig.createTag,
      data: {'name': name},
    );

    if (response.data['success'] == true) {
      return TagModel.fromJson(response.data['data']);
    } else {
      throw response.data['message'] ?? 'Failed to create tag';
    }
  }

  Future<void> deleteTag(int id) async {
    final response = await _apiClient.delete(ApiConfig.deleteTag(id));

    if (response.data['success'] != true) {
      throw response.data['message'] ?? 'Failed to delete tag';
    }
  }
}
