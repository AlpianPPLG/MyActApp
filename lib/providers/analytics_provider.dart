import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/analytics_service.dart';

// Analytics Service Provider
final analyticsServiceProvider = Provider((ref) => AnalyticsService());

// Analytics State
class AnalyticsState {
  final bool isLoading;
  final List<Map<String, dynamic>> moodTrend;
  final List<Map<String, dynamic>> categoryDistribution;
  final List<Map<String, dynamic>> activityHeatmap;
  final String? error;

  AnalyticsState({
    this.isLoading = false,
    this.moodTrend = const [],
    this.categoryDistribution = const [],
    this.activityHeatmap = const [],
    this.error,
  });

  AnalyticsState copyWith({
    bool? isLoading,
    List<Map<String, dynamic>>? moodTrend,
    List<Map<String, dynamic>>? categoryDistribution,
    List<Map<String, dynamic>>? activityHeatmap,
    String? error,
  }) {
    return AnalyticsState(
      isLoading: isLoading ?? this.isLoading,
      moodTrend: moodTrend ?? this.moodTrend,
      categoryDistribution: categoryDistribution ?? this.categoryDistribution,
      activityHeatmap: activityHeatmap ?? this.activityHeatmap,
      error: error,
    );
  }
}

// Analytics Provider
class AnalyticsNotifier extends StateNotifier<AnalyticsState> {
  final AnalyticsService _analyticsService;

  AnalyticsNotifier(this._analyticsService) : super(AnalyticsState());

  Future<void> loadAllAnalytics() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final results = await Future.wait([
        _analyticsService.getMoodTrend(),
        _analyticsService.getCategoryDistribution(),
        _analyticsService.getActivityHeatmap(),
      ]);

      state = state.copyWith(
        isLoading: false,
        moodTrend: results[0],
        categoryDistribution: results[1],
        activityHeatmap: results[2],
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> loadMoodTrend() async {
    try {
      final data = await _analyticsService.getMoodTrend();
      state = state.copyWith(moodTrend: data);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> loadCategoryDistribution() async {
    try {
      final data = await _analyticsService.getCategoryDistribution();
      state = state.copyWith(categoryDistribution: data);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> loadActivityHeatmap() async {
    try {
      final data = await _analyticsService.getActivityHeatmap();
      state = state.copyWith(activityHeatmap: data);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}

final analyticsProvider = StateNotifierProvider<AnalyticsNotifier, AnalyticsState>((ref) {
  return AnalyticsNotifier(ref.read(analyticsServiceProvider));
});
