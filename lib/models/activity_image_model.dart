class ActivityImageModel {
  final int id;
  final int activityId;
  final String imageUrl;
  final bool isPrimary;
  final DateTime createdAt;

  ActivityImageModel({
    required this.id,
    required this.activityId,
    required this.imageUrl,
    required this.isPrimary,
    required this.createdAt,
  });

  factory ActivityImageModel.fromJson(Map<String, dynamic> json) {
    return ActivityImageModel(
      id: json['id'] as int,
      activityId: json['activity_id'] as int? ?? 0,
      imageUrl: json['url'] as String,
      isPrimary: json['is_primary'] is int 
          ? (json['is_primary'] as int) == 1 
          : (json['is_primary'] as bool? ?? false),
      createdAt: DateTime.parse(json['created_at'] as String? ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'activity_id': activityId,
      'url': imageUrl,
      'is_primary': isPrimary,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
