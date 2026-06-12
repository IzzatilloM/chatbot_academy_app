part of 'catalog_cubit.dart';

enum CatalogStatus { initial, loading, loaded, error }

class CatalogState extends Equatable {
  const CatalogState({
    this.status = CatalogStatus.initial,
    this.categories = const [],
    this.courses = const [],
    this.selectedCategory,
    this.query = '',
    this.message,
  });

  final CatalogStatus status;
  final List<CategoryModel> categories;
  final List<CourseModel> courses;
  final String? selectedCategory;
  final String query;
  final String? message;

  CatalogState copyWith({
    CatalogStatus? status,
    List<CategoryModel>? categories,
    List<CourseModel>? courses,
    String? selectedCategory,
    bool clearCategory = false,
    String? query,
    String? message,
  }) {
    return CatalogState(
      status: status ?? this.status,
      categories: categories ?? this.categories,
      courses: courses ?? this.courses,
      selectedCategory:
          clearCategory ? null : (selectedCategory ?? this.selectedCategory),
      query: query ?? this.query,
      message: message,
    );
  }

  @override
  List<Object?> get props =>
      [status, categories, courses, selectedCategory, query, message];
}
