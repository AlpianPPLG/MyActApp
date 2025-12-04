import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../models/activity_model.dart';
import '../services/activity_service.dart';

// Activity Service Provider
final activityServiceProvider = Provider((ref) => ActivityService());

// Activity State
class ActivityState {
  final bool isLoading;
  final List<ActivityModel> activities;
  final String? error;
  final int currentPage;
  final int totalPages;
  final int total;
  final bool hasMore;

  ActivityState({
    this.isLoading = false,
    this.activities = const [],
    this.error,
    this.currentPage = 1,
    this.totalPages = 1,
    this.total = 0,
    this.hasMore = false,
  });

  ActivityState copyWith({
    bool? isLoading,
    List<ActivityModel>? activities,
    String? error,
    int? currentPage,
    int? totalPages,
    int? total,
    bool? hasMore,
  }) {
    return ActivityState(
      isLoading: isLoading ?? this.isLoading,
      activities: activities ?? this.activities,
      error: error,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      total: total ?? this.total,
      hasMore: hasMore ?? this.hasMore,
    );
  }
}

// Activity Provider
class ActivityNotifier extends StateNotifier<ActivityState> {
  final ActivityService _activityService;

  ActivityNotifier(this._activityService) : super(ActivityState()) {
    loadActivities();
  }

  Future<void> loadActivities({
    int page = 1,
    int limit = 10,
    String? search,
    int? categoryId,
    int? moodScore,
    String? startDate,
    String? endDate,
    List<int>? tagIds,
    bool append = false,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final result = await _activityService.getAllActivities(
        page: page,
        limit: limit,
        search: search,
        categoryId: categoryId,
        moodScore: moodScore,
        startDate: startDate,
        endDate: endDate,
        tagIds: tagIds,
      );

      final activities = result['activities'] as List<ActivityModel>;
      final pagination = result['pagination'] as Map<String, dynamic>;

      // Safe int conversion
      final currentPageNum = pagination['page'] is int 
          ? pagination['page'] as int
          : int.tryParse(pagination['page']?.toString() ?? '1') ?? 1;
      final totalPagesNum = pagination['pages'] is int 
          ? pagination['pages'] as int
          : int.tryParse(pagination['pages']?.toString() ?? '1') ?? 1;
      final totalCount = pagination['total'] is int 
          ? pagination['total'] as int
          : int.tryParse(pagination['total']?.toString() ?? '0') ?? 0;

      state = state.copyWith(
        isLoading: false,
        activities: append 
            ? [...state.activities, ...activities]
            : activities,
        currentPage: currentPageNum,
        totalPages: totalPagesNum,
        total: totalCount,
        hasMore: currentPageNum < totalPagesNum,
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

  Future<String> uploadImage(XFile file) async {
    return await _activityService.uploadImage(file);
  }
}

final activityProvider = StateNotifierProvider<ActivityNotifier, ActivityState>((ref) {
  return ActivityNotifier(ref.read(activityServiceProvider));
});
