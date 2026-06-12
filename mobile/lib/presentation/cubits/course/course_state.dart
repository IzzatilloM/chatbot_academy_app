part of 'course_cubit.dart';

enum CourseStatus { initial, loading, loaded, error }

class CourseState extends Equatable {
  const CourseState({
    this.status = CourseStatus.initial,
    this.featured = const [],
    this.popular = const [],
    this.categories = const [],
    this.message,
  });

  final CourseStatus status;
  final List<CourseModel> featured;
  final List<CourseModel> popular;
  final List<CategoryModel> categories;
  final String? message;

  bool get isLoading => status == CourseStatus.loading;

  CourseState copyWith({
    CourseStatus? status,
    List<CourseModel>? featured,
    List<CourseModel>? popular,
    List<CategoryModel>? categories,
    String? message,
  }) {
    return CourseState(
      status: status ?? this.status,
      featured: featured ?? this.featured,
      popular: popular ?? this.popular,
      categories: categories ?? this.categories,
      message: message,
    );
  }

  @override
  List<Object?> get props => [status, featured, popular, categories, message];
}
