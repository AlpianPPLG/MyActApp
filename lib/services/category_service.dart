import '../config/api_config.dart';
import '../models/category_model.dart';
import 'api_client.dart';

class CategoryService {
  final ApiClient _apiClient = ApiClient();

  Future<List<CategoryModel>> getAllCategories() async {
    final response = await _apiClient.get(ApiConfig.categories);

    if (response.data['success'] == true) {
      final List<dynamic> data = response.data['data'] as List<dynamic>;
      return data.map((json) => CategoryModel.fromJson(json)).toList();
    } else {
      throw response.data['message'] ?? 'Failed to load categories';
    }
  }

  Future<CategoryModel> createCategory({
    required String name,
    String? icon,
    String? color,
  }) async {
    final response = await _apiClient.post(
      ApiConfig.createCategory,
      data: {
        'name': name,
        'icon': icon ?? 'category',
        'color': color ?? '0xFF2196F3',
      },
    );

    if (response.data['success'] == true) {
      return CategoryModel.fromJson(response.data['data']);
    } else {
      throw response.data['message'] ?? 'Failed to create category';
    }
  }

  Future<void> updateCategory({
    required int id,
    required String name,
    String? icon,
    String? color,
  }) async {
    final response = await _apiClient.put(
      ApiConfig.updateCategory(id),
      data: {
        'name': name,
        'icon': icon,
        'color': color,
      },
    );

    if (response.data['success'] != true) {
      throw response.data['message'] ?? 'Failed to update category';
    }
  }

  Future<void> deleteCategory(int id) async {
    final response = await _apiClient.delete(ApiConfig.deleteCategory(id));

    if (response.data['success'] != true) {
      throw response.data['message'] ?? 'Failed to delete category';
    }
  }
}
