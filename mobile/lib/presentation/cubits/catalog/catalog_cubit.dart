import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/category_model.dart';
import '../../../data/models/course_model.dart';
import '../../../data/repositories/course_repository.dart';

part 'catalog_state.dart';

/// Drives the Courses catalogue tab: category filter chips + search.
class CatalogCubit extends Cubit<CatalogState> {
  CatalogCubit(this._repository) : super(const CatalogState());

  final CourseRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(status: CatalogStatus.loading));
    try {
      final categories = await _repository.getCategories();
      final courses = await _repository.getCourses();
      emit(state.copyWith(
        status: CatalogStatus.loaded,
        categories: categories,
        courses: courses,
      ));
    } catch (e) {
      emit(state.copyWith(status: CatalogStatus.error, message: '$e'));
    }
  }

  Future<void> selectCategory(String? slug) async {
    emit(state.copyWith(
      selectedCategory: slug,
      clearCategory: slug == null,
      status: CatalogStatus.loading,
    ));
    final courses = await _repository.getCourses(
      categorySlug: slug,
      search: state.query.isEmpty ? null : state.query,
    );
    emit(state.copyWith(status: CatalogStatus.loaded, courses: courses));
  }

  Future<void> search(String query) async {
    emit(state.copyWith(query: query, status: CatalogStatus.loading));
    final courses = await _repository.getCourses(
      categorySlug: state.selectedCategory,
      search: query.isEmpty ? null : query,
    );
    emit(state.copyWith(status: CatalogStatus.loaded, courses: courses));
  }
}
