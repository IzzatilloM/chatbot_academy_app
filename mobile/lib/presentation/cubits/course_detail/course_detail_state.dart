part of 'course_detail_cubit.dart';

enum DetailStatus { initial, loading, loaded, error }

enum DetailAction {
  idle,
  working,
  enrolled,
  purchased,
  paymentRequired,
  failed,
}

class CourseDetailState extends Equatable {
  const CourseDetailState({
    this.status = DetailStatus.initial,
    this.detail,
    this.action = DetailAction.idle,
    this.message,
  });

  final DetailStatus status;
  final CourseDetailModel? detail;
  final DetailAction action;
  final String? message;

  bool get isWorking => action == DetailAction.working;

  CourseDetailState copyWith({
    DetailStatus? status,
    CourseDetailModel? detail,
    DetailAction? action,
    String? message,
  }) {
    return CourseDetailState(
      status: status ?? this.status,
      detail: detail ?? this.detail,
      action: action ?? this.action,
      message: message,
    );
  }

  @override
  List<Object?> get props => [status, detail, action, message];
}
