import 'package:equatable/equatable.dart';

/// A course category (Telegram Bots, AI & LLM, ...). Mirrors the backend
/// `CategorySerializer`.
class CategoryModel extends Equatable {
  const CategoryModel({
    required this.id,
    required this.name,
    required this.slug,
    this.icon = '',
    this.color = '#6C63FF',
    this.coursesCount = 0,
  });

  final int id;
  final String name;
  final String slug;
  final String icon;
  final String color;
  final int coursesCount;

  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
        id: json['id'] as int,
        name: json['name'] as String? ?? '',
        slug: json['slug'] as String? ?? '',
        icon: json['icon'] as String? ?? '',
        color: json['color'] as String? ?? '#6C63FF',
        coursesCount: json['courses_count'] as int? ?? 0,
      );

  @override
  List<Object?> get props => [id, slug];
}
