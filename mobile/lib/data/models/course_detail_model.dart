import 'course_model.dart';
import 'lesson_model.dart';
import 'review_model.dart';
import 'user_model.dart';

/// Full course payload for the detail screen. Wraps the compact [CourseModel]
/// and adds curriculum, instructor, reviews and the viewer's access state.
class CourseDetailModel {
  const CourseDetailModel({
    required this.course,
    this.description = '',
    this.trailerYoutubeId = '',
    this.telegramChannelLink = '',
    this.instagramProfile = '',
    this.instructor,
    this.lessons = const [],
    this.reviews = const [],
    this.isEnrolled = false,
    this.hasAccess = false,
    this.progressPercentage = 0,
    this.completedLessonIds = const [],
  });

  final CourseModel course;
  final String description;
  final String trailerYoutubeId;
  final String telegramChannelLink;
  final String instagramProfile;
  final UserModel? instructor;
  final List<LessonModel> lessons;
  final List<ReviewModel> reviews;
  final bool isEnrolled;
  final bool hasAccess;
  final int progressPercentage;
  final List<int> completedLessonIds;

  // Convenience pass-throughs.
  int get id => course.id;
  String get title => course.title;
  String get slug => course.slug;
  bool get isFree => course.isFree;

  int get completedLessonsCount =>
      lessons.where((l) => !l.isLocked).isNotEmpty && progressPercentage > 0
          ? (lessons.length * progressPercentage / 100).round()
          : 0;

  factory CourseDetailModel.fromJson(Map<String, dynamic> json) =>
      CourseDetailModel(
        course: CourseModel.fromJson(json),
        description: json['description'] as String? ?? '',
        trailerYoutubeId: json['trailer_youtube_id'] as String? ?? '',
        telegramChannelLink: json['telegram_channel_link'] as String? ?? '',
        instagramProfile: json['instagram_profile'] as String? ?? '',
        instructor: json['instructor'] is Map<String, dynamic>
            ? UserModel.fromJson(json['instructor'] as Map<String, dynamic>)
            : null,
        lessons: (json['lessons'] as List? ?? [])
            .whereType<Map<String, dynamic>>()
            .map(LessonModel.fromJson)
            .toList(),
        reviews: (json['reviews'] as List? ?? [])
            .whereType<Map<String, dynamic>>()
            .map(ReviewModel.fromJson)
            .toList(),
        isEnrolled: json['is_enrolled'] as bool? ?? false,
        hasAccess: json['has_access'] as bool? ?? false,
        progressPercentage: json['progress_percentage'] as int? ?? 0,
        completedLessonIds:
            (json['completed_lessons'] as List? ?? []).whereType<int>().toList(),
      );
}
