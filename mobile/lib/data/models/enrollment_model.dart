import 'course_model.dart';

/// A user's enrollment in a course, with progress. Mirrors the backend
/// `EnrollmentSerializer`.
class EnrollmentModel {
  const EnrollmentModel({
    required this.id,
    required this.course,
    this.progressPercentage = 0,
    this.completedLessons = const [],
    this.certificateIssued = false,
    this.enrolledAt,
    this.completedAt,
  });

  final int id;
  final CourseModel course;
  final int progressPercentage;
  final List<int> completedLessons;
  final bool certificateIssued;
  final DateTime? enrolledAt;
  final DateTime? completedAt;

  bool get isCompleted => completedAt != null || progressPercentage >= 100;

  factory EnrollmentModel.fromJson(Map<String, dynamic> json) => EnrollmentModel(
        id: json['id'] as int,
        course: CourseModel.fromJson(json['course'] as Map<String, dynamic>),
        progressPercentage: json['progress_percentage'] as int? ?? 0,
        completedLessons: (json['completed_lessons'] as List? ?? [])
            .whereType<int>()
            .toList(),
        certificateIssued: json['certificate_issued'] as bool? ?? false,
        enrolledAt: json['enrolled_at'] != null
            ? DateTime.tryParse(json['enrolled_at'] as String)
            : null,
        completedAt: json['completed_at'] != null
            ? DateTime.tryParse(json['completed_at'] as String)
            : null,
      );
}
