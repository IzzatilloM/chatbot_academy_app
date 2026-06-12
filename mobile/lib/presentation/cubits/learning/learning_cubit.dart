import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/enrollment_model.dart';
import '../../../data/repositories/course_repository.dart';

part 'learning_state.dart';

/// Drives the Progress tab: the user's enrollments and overall stats.
class LearningCubit extends Cubit<LearningState> {
  LearningCubit(this._repository) : super(const LearningState());

  final CourseRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(status: LearningStatus.loading));
    try {
      final enrollments = await _repository.getEnrollments();
      emit(state.copyWith(
        status: LearningStatus.loaded,
        enrollments: enrollments,
      ));
    } catch (e) {
      emit(state.copyWith(status: LearningStatus.error, message: '$e'));
    }
  }

  Future<void> refresh() => load();
}
