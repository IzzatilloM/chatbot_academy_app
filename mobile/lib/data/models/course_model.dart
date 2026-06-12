import 'package:equatable/equatable.dart';

import 'category_model.dart';

/// Course summary used by catalogue grids/carousels. Mirrors the backend
/// `CourseListSerializer`. Detail-only fields (lessons, reviews) are fetched
/// separately and live on a richer detail model added in the Courses slice.
class CourseModel extends Equatable {
  const CourseModel({
    required this.id,
    required this.title,
    required this.slug,
    this.thumbnail,
    this.category,
    this.instructorName = '',
    this.price = 0,
    this.isFree = true,
    this.isFeatured = false,
    this.difficulty = 'beginner',
    this.averageRating = 0,
    this.reviewsCount = 0,
    this.lessonsCount = 0,
    this.totalDurationSeconds = 0,
  });

  final int id;
  final String title;
  final String slug;
  final String? thumbnail;
  final CategoryModel? category;
  final String instructorName;
  final double price;
  final bool isFree;
  final bool isFeatured;
  final String difficulty;
  final double averageRating;
  final int reviewsCount;
  final int lessonsCount;
  final int totalDurationSeconds;

  String get categoryName => category?.name ?? 'Umumiy';

  /// "2 soat 30 daqiqa" style label for the total runtime.
  String get durationLabel {
    final h = totalDurationSeconds ~/ 3600;
    final m = (totalDurationSeconds % 3600) ~/ 60;
    if (h > 0) return '$h soat ${m > 0 ? '$m daq' : ''}'.trim();
    return '$m daqiqa';
  }

  /// Price formatted with thousands separators, e.g. "149 000 so'm".
  String get priceLabel {
    if (isFree) return 'Bepul';
    final s = price.round().toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(' ');
      buf.write(s[i]);
    }
    return "${buf.toString()} so'm";
  }

  /// Human label for the difficulty, localised to Uzbek.
  String get difficultyLabel => switch (difficulty) {
        'beginner' => 'Boshlang\'ich',
        'intermediate' => 'O\'rta',
        'advanced' => 'Yuqori',
        _ => difficulty,
      };

  factory CourseModel.fromJson(Map<String, dynamic> json) => CourseModel(
        id: json['id'] as int,
        title: json['title'] as String? ?? '',
        slug: json['slug'] as String? ?? '',
        thumbnail: json['thumbnail'] as String?,
        category: json['category'] is Map<String, dynamic>
            ? CategoryModel.fromJson(json['category'] as Map<String, dynamic>)
            : null,
        instructorName: json['instructor_name'] as String? ?? '',
        price: _toDouble(json['price']),
        isFree: json['is_free'] as bool? ?? true,
        isFeatured: json['is_featured'] as bool? ?? false,
        difficulty: json['difficulty'] as String? ?? 'beginner',
        averageRating: _toDouble(json['average_rating']),
        reviewsCount: json['reviews_count'] as int? ?? 0,
        lessonsCount: json['lessons_count'] as int? ?? 0,
        totalDurationSeconds: json['total_duration_seconds'] as int? ?? 0,
      );

  /// price comes back as a string (DecimalField) or number depending on client.
  static double _toDouble(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0;
  }

  @override
  List<Object?> get props => [id, slug];
}
