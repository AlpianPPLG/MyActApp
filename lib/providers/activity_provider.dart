import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/activity_model.dart';
import '../services/activity_service.dart';

// Activity Service Provider
final activityServiceProvider = Provider((ref) => ActivityService());

// Activity State
class ActivityState {
  final bool isLoading;
  final List<ActivityModel> activities;
  final String? error;

  ActivityState({
    this.isLoading = false,
    this.activities = const [],
    this.error,
  });

  ActivityState copyWith({
    bool? isLoading,
    List<ActivityModel>? activities,
    String? error,
  }) {
    return ActivityState(
      isLoading: isLoading ?? this.isLoading,
      activities: activities ?? this.activities,
      error: error,
    );
  }
}

// Activity Provider
class ActivityNotifier extends StateNotifier<ActivityState> {
  final ActivityService _activityService;

  ActivityNotifier(this._activityService) : super(ActivityState()) {
    loadActivities();
  }

  Future<void> loadActivities() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final activities = await _activityService.getAllActivities();
      state = state.copyWith(
        isLoading: false,
        activities: activities,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> createActivity({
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
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _activityService.createActivity(
        title: title,
        description: description,
        categoryId: categoryId,
        locationName: locationName,
        latitude: latitude,
        longitude: longitude,
        durationMinutes: durationMinutes,
        moodScore: moodScore,
        tagIds: tagIds,
        imageUrls: imageUrls,
      );
      await loadActivities();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      rethrow;
    }
  }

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
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _activityService.updateActivity(
        id: id,
        title: title,
        description: description,
        categoryId: categoryId,
        locationName: locationName,
        latitude: latitude,
        longitude: longitude,
        durationMinutes: durationMinutes,
        moodScore: moodScore,
        tagIds: tagIds,
        imageUrls: imageUrls,
      );
      await loadActivities();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      rethrow;
    }
  }

  Future<void> deleteActivity(int id) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _activityService.deleteActivity(id);
      await loadActivities();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      rethrow;
    }
  }

  Future<String> uploadImage(String filePath) async {
    return await _activityService.uploadImage(filePath);
  }
}

final activityProvider = StateNotifierProvider<ActivityNotifier, ActivityState>((ref) {
  return ActivityNotifier(ref.read(activityServiceProvider));
});
