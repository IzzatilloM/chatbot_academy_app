import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/category_model.dart';
import '../../../data/models/course_model.dart';
import '../../../data/repositories/course_repository.dart';

part 'course_state.dart';

/// Drives the Home screen: loads featured + popular courses and categories.
class CourseCubit extends Cubit<CourseState> {
  CourseCubit(this._repository) : super(const CourseState());

  final CourseRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(status: CourseStatus.loading));
    try {
      // Fetch in parallel — fewer round trips, faster first paint.
      final results = await Future.wait([
        _repository.getCourses(featured: true),
        _repository.getCourses(),
        _repository.getCategories(),
      ]);
      emit(state.copyWith(
        status: CourseStatus.loaded,
        featured: results[0] as List<CourseModel>,
        popular: results[1] as List<CourseModel>,
        categories: results[2] as List<CategoryModel>,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: CourseStatus.error,
        message: 'Kurslarni yuklab bo\'lmadi: $e',
      ));
    }
  }

  Future<void> refresh() => load();
}
