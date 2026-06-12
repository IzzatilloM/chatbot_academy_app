import 'package:equatable/equatable.dart';

import 'user_model.dart';

/// A 1–5 star review on a course. Mirrors the backend `ReviewSerializer`.
class ReviewModel extends Equatable {
  const ReviewModel({
    required this.id,
    required this.user,
    this.rating = 5,
    this.comment = '',
    this.createdAt,
  });

  final int id;
  final UserModel? user;
  final int rating;
  final String comment;
  final DateTime? createdAt;

  String get authorName => user?.displayName ?? 'Foydalanuvchi';

  factory ReviewModel.fromJson(Map<String, dynamic> json) => ReviewModel(
        id: json['id'] as int,
        user: json['user'] is Map<String, dynamic>
            ? UserModel.fromJson(json['user'] as Map<String, dynamic>)
            : null,
        rating: json['rating'] as int? ?? 5,
        comment: json['comment'] as String? ?? '',
        createdAt: json['created_at'] != null
            ? DateTime.tryParse(json['created_at'] as String)
            : null,
      );

  @override
  List<Object?> get props => [id, rating, comment];
}
