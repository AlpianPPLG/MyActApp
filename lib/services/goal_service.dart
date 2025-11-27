import '../config/api_config.dart';
import '../models/goal_model.dart';
import 'api_client.dart';

class GoalService {
  final ApiClient _apiClient = ApiClient();

  Future<List<GoalModel>> getAllGoals() async {
    final response = await _apiClient.get(ApiConfig.goals);

    if (response.data['success'] == true) {
      final List<dynamic> data = response.data['data'] as List<dynamic>;
      return data.map((json) => GoalModel.fromJson(json)).toList();
    } else {
      throw response.data['message'] ?? 'Failed to load goals';
    }
  }

  Future<GoalModel> createGoal({
    required String title,
    int? categoryId,
    int? targetCount,
    int? targetDurationMinutes,
    String? periodType,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final response = await _apiClient.post(
      ApiConfig.createGoal,
      data: {
        'title': title,
        'category_id': categoryId,
        'target_count': targetCount ?? 0,
        'target_duration_minutes': targetDurationMinutes ?? 0,
        'period_type': periodType ?? 'weekly',
        'start_date': startDate?.toIso8601String(),
        'end_date': endDate?.toIso8601String(),
      },
    );

    if (response.data['success'] == true) {
      return GoalModel.fromJson(response.data['data']);
    } else {
      throw response.data['message'] ?? 'Failed to create goal';
    }
  }

  Future<void> deleteGoal(int id) async {
    final response = await _apiClient.delete(ApiConfig.deleteGoal(id));

    if (response.data['success'] != true) {
      throw response.data['message'] ?? 'Failed to delete goal';
    }
  }
}
