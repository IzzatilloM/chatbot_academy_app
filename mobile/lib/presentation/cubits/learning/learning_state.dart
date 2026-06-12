part of 'learning_cubit.dart';

enum LearningStatus { initial, loading, loaded, error }

class LearningState extends Equatable {
  const LearningState({
    this.status = LearningStatus.initial,
    this.enrollments = const [],
    this.message,
  });

  final LearningStatus status;
  final List<EnrollmentModel> enrollments;
  final String? message;

  List<EnrollmentModel> get inProgress =>
      enrollments.where((e) => !e.isCompleted).toList();
  List<EnrollmentModel> get completed =>
      enrollments.where((e) => e.isCompleted).toList();

  /// The most recently touched in-progress course, for "Continue learning".
  EnrollmentModel? get continueLearning =>
      inProgress.isNotEmpty ? inProgress.first : null;

  LearningState copyWith({
    LearningStatus? status,
    List<EnrollmentModel>? enrollments,
    String? message,
  }) {
    return LearningState(
      status: status ?? this.status,
      enrollments: enrollments ?? this.enrollments,
      message: message,
    );
  }

  @override
  List<Object?> get props => [status, enrollments, message];
}
