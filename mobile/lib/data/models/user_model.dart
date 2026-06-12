import 'package:equatable/equatable.dart';

/// Learning counters surfaced on the profile screen.
class UserStats extends Equatable {
  const UserStats({
    this.enrolledCourses = 0,
    this.completedCourses = 0,
    this.inProgressCourses = 0,
    this.certificates = 0,
  });

  final int enrolledCourses;
  final int completedCourses;
  final int inProgressCourses;
  final int certificates;

  factory UserStats.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const UserStats();
    return UserStats(
      enrolledCourses: json['enrolled_courses'] as int? ?? 0,
      completedCourses: json['completed_courses'] as int? ?? 0,
      inProgressCourses: json['in_progress_courses'] as int? ?? 0,
      certificates: json['certificates'] as int? ?? 0,
    );
  }

  @override
  List<Object?> get props =>
      [enrolledCourses, completedCourses, inProgressCourses, certificates];
}

/// The authenticated user. Mirrors the backend `UserSerializer`.
class UserModel extends Equatable {
  const UserModel({
    required this.id,
    required this.email,
    required this.username,
    this.fullName = '',
    this.avatar,
    this.bio = '',
    this.isPremium = false,
    this.xp = 0,
    this.level = 1,
    this.streakDays = 0,
    this.stats = const UserStats(),
    this.createdAt,
  });

  final int id;
  final String email;
  final String username;
  final String fullName;
  final String? avatar;
  final String bio;
  final bool isPremium;
  final int xp;
  final int level;
  final int streakDays;
  final UserStats stats;
  final DateTime? createdAt;

  String get displayName => fullName.isNotEmpty ? fullName : username;

  /// XP needed to reach the next level and progress toward it (0..1).
  int get xpForNextLevel => level * 500;
  double get levelProgress => (xp % 500) / 500.0;

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] as int,
        email: json['email'] as String? ?? '',
        username: json['username'] as String? ?? '',
        fullName: json['full_name'] as String? ?? '',
        avatar: json['avatar'] as String?,
        bio: json['bio'] as String? ?? '',
        isPremium: json['is_premium'] as bool? ?? false,
        xp: json['xp'] as int? ?? 0,
        level: json['level'] as int? ?? 1,
        streakDays: json['streak_days'] as int? ?? 0,
        stats: UserStats.fromJson(json['stats'] as Map<String, dynamic>?),
        createdAt: json['created_at'] != null
            ? DateTime.tryParse(json['created_at'] as String)
            : null,
      );

  @override
  List<Object?> get props => [id, email, xp, streakDays, stats];
}
