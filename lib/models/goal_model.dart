import 'category_model.dart';

class GoalModel {
  final int id;
  final int userId;
  final int? categoryId;
  final String title;
  final int targetCount;
  final int targetDurationMinutes;
  final String periodType;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool isActive;
  final DateTime createdAt;
  final CategoryModel? category;

  GoalModel({
    required this.id,
    required this.userId,
    this.categoryId,
    required this.title,
    required this.targetCount,
    required this.targetDurationMinutes,
    required this.periodType,
    this.startDate,
    this.endDate,
    required this.isActive,
    required this.createdAt,
    this.category,
  });

  factory GoalModel.fromJson(Map<String, dynamic> json) {
    return GoalModel(
      id: json['id'] as int,
      userId: json['user_id'] as int,
      categoryId: json['category_id'] as int?,
      title: json['title'] as String,
      targetCount: json['target_count'] as int? ?? 0,
      targetDurationMinutes: json['target_duration_minutes'] as int? ?? 0,
      periodType: json['period_type'] as String? ?? 'weekly',
      startDate: json['start_date'] != null 
          ? DateTime.parse(json['start_date'] as String)
          : null,
      endDate: json['end_date'] != null 
          ? DateTime.parse(json['end_date'] as String)
          : null,
      isActive: json['is_active'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
      category: json['category_name'] != null
          ? CategoryModel(
              id: json['category_id'] as int? ?? 0,
              userId: json['user_id'] as int,
              name: json['category_name'] as String,
              icon: 'flag',
              color: json['category_color'] as String? ?? '0xFF2196F3',
              createdAt: DateTime.now(),
            )
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'category_id': categoryId,
      'title': title,
      'target_count': targetCount,
      'target_duration_minutes': targetDurationMinutes,
      'period_type': periodType,
      'start_date': startDate?.toIso8601String(),
      'end_date': endDate?.toIso8601String(),
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
