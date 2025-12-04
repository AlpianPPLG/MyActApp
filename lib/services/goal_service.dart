import '../config/api_config.dart';
import '../models/goal_model.dart';
import 'api_client.dart';

class GoalService {
  final ApiClient _apiClient = ApiClient();

  // Get All Goals
  Future<List<GoalModel>> getAllGoals() async {
    final response = await _apiClient.get(ApiConfig.goals);

    if (response.data['success'] == true) {
      final List<dynamic> data = response.data['data'] as List<dynamic>;
      return data.map((json) => GoalModel.fromJson(json)).toList();
    } else {
      throw response.data['message'] ?? 'Failed to load goals';
    }
  }

  // Create Goal
  Future<void> createGoal({
    required String title,
    int? categoryId,
    required int targetCount,
    required int targetDurationMinutes,
    required String periodType,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final data = {
      'title': title,
      'category_id': categoryId,
      'target_count': targetCount,
      'target_duration_minutes': targetDurationMinutes,
      'period_type': periodType,
      'start_date': startDate?.toIso8601String(),
      'end_date': endDate?.toIso8601String(),
    };

    final response = await _apiClient.post(
      ApiConfig.createGoal,
      data: data,
    );

    if (response.data['success'] != true) {
      throw response.data['message'] ?? 'Failed to create goal';
    }
  }

  // Delete Goal
  Future<void> deleteGoal(int id) async {
    final response = await _apiClient.delete(ApiConfig.deleteGoal(id));

    if (response.data['success'] != true) {
      throw response.data['message'] ?? 'Failed to delete goal';
    }
  }
}
