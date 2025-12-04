import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/goal_model.dart';
import '../services/goal_service.dart';

// Goal Service Provider
final goalServiceProvider = Provider((ref) => GoalService());

// Goal State
class GoalState {
  final bool isLoading;
  final List<GoalModel> goals;
  final String? error;

  GoalState({
    this.isLoading = false,
    this.goals = const [],
    this.error,
  });

  GoalState copyWith({
    bool? isLoading,
    List<GoalModel>? goals,
    String? error,
  }) {
    return GoalState(
      isLoading: isLoading ?? this.isLoading,
      goals: goals ?? this.goals,
      error: error,
    );
  }
}

// Goal Provider
class GoalNotifier extends StateNotifier<GoalState> {
  final GoalService _goalService;

  GoalNotifier(this._goalService) : super(GoalState()) {
    loadGoals();
  }

  Future<void> loadGoals() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final goals = await _goalService.getAllGoals();
      state = state.copyWith(
        isLoading: false,
        goals: goals,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> createGoal({
    required String title,
    int? categoryId,
    required int targetCount,
    required int targetDurationMinutes,
    required String periodType,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _goalService.createGoal(
        title: title,
        categoryId: categoryId,
        targetCount: targetCount,
        targetDurationMinutes: targetDurationMinutes,
        periodType: periodType,
        startDate: startDate,
        endDate: endDate,
      );
      await loadGoals();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      rethrow;
    }
  }

  Future<void> deleteGoal(int id) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _goalService.deleteGoal(id);
      await loadGoals();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      rethrow;
    }
  }
}

final goalProvider = StateNotifierProvider<GoalNotifier, GoalState>((ref) {
  return GoalNotifier(ref.read(goalServiceProvider));
});
