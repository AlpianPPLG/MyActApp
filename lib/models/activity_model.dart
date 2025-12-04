import 'tag_model.dart';
import 'category_model.dart';
import 'activity_image_model.dart';

class LocationData {
  final String? name;
  final double? lat;
  final double? lng;

  LocationData({this.name, this.lat, this.lng});

  factory LocationData.fromJson(Map<String, dynamic> json) {
    return LocationData(
      name: json['name'] as String?,
      lat: json['lat'] != null ? (json['lat'] as num).toDouble() : null,
      lng: json['lng'] != null ? (json['lng'] as num).toDouble() : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'lat': lat,
      'lng': lng,
    };
  }
}

class ActivityMetrics {
  final int? duration;
  final int? mood;

  ActivityMetrics({this.duration, this.mood});

  factory ActivityMetrics.fromJson(Map<String, dynamic> json) {
    return ActivityMetrics(
      duration: json['duration'] is int
          ? json['duration'] as int
          : int.tryParse(json['duration']?.toString() ?? ''),
      mood: json['mood'] is int
          ? json['mood'] as int
          : int.tryParse(json['mood']?.toString() ?? ''),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'duration': duration,
      'mood': mood,
    };
  }
}

class ActivityModel {
  final int id;
  final String title;
  final String? description;
  final CategoryModel? category;
  final LocationData location;
  final ActivityMetrics metrics;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<TagModel> tags;
  final List<ActivityImageModel> images;

  ActivityModel({
    required this.id,
    required this.title,
    this.description,
    this.category,
    required this.location,
    required this.metrics,
    required this.createdAt,
    required this.updatedAt,
    required this.tags,
    required this.images,
  });

  factory ActivityModel.fromJson(Map<String, dynamic> json) {
    return ActivityModel(
      id: json['id'] is int
          ? json['id'] as int
          : int.parse(json['id'].toString()),
      title: json['title'] as String,
      description: json['description'] as String?,
      category: json['category'] != null 
          ? CategoryModel.fromJson(json['category'] as Map<String, dynamic>)
          : null,
      location: LocationData.fromJson(json['location'] as Map<String, dynamic>? ?? {}),
      metrics: ActivityMetrics.fromJson(json['metrics'] as Map<String, dynamic>? ?? {}),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      tags: (json['tags'] as List<dynamic>?)
              ?.map((e) => TagModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      images: (json['images'] as List<dynamic>?)
              ?.map((e) => ActivityImageModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category?.toJson(),
      'location': location.toJson(),
      'metrics': metrics.toJson(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'tags': tags.map((e) => e.toJson()).toList(),
      'images': images.map((e) => e.toJson()).toList(),
    };
  }

  String? get primaryImageUrl {
    if (images.isEmpty) return null;
    final primary = images.firstWhere(
      (img) => img.isPrimary,
      orElse: () => images.first,
    );
    return primary.imageUrl;
  }

  ActivityModel copyWith({
    int? id,
    String? title,
    String? description,
    CategoryModel? category,
    LocationData? location,
    ActivityMetrics? metrics,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<TagModel>? tags,
    List<ActivityImageModel>? images,
  }) {
    return ActivityModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      location: location ?? this.location,
      metrics: metrics ?? this.metrics,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      tags: tags ?? this.tags,
      images: images ?? this.images,
    );
  }
}
