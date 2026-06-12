import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/datasources/course_remote_datasource.dart';
import '../../../data/models/course_detail_model.dart';
import '../../../data/repositories/course_repository.dart';

part 'course_detail_state.dart';

/// Drives a single course detail screen: load, enroll, checkout, mark-complete.
class CourseDetailCubit extends Cubit<CourseDetailState> {
  CourseDetailCubit(this._repository, this.slug)
      : super(const CourseDetailState());

  final CourseRepository _repository;
  final String slug;

  Future<void> load() async {
    emit(state.copyWith(status: DetailStatus.loading));
    try {
      final detail = await _repository.getCourseDetail(slug);
      emit(state.copyWith(status: DetailStatus.loaded, detail: detail));
    } catch (e) {
      emit(state.copyWith(status: DetailStatus.error, message: '$e'));
    }
  }

  /// Enroll in a free course. Returns true on success, false if payment is
  /// required (the UI then routes to checkout).
  Future<bool> enroll() async {
    emit(state.copyWith(action: DetailAction.working));
    try {
      await _repository.enroll(slug);
      await load();
      emit(state.copyWith(action: DetailAction.enrolled));
      return true;
    } on PaymentRequiredException {
      emit(state.copyWith(action: DetailAction.paymentRequired));
      return false;
    } catch (e) {
      emit(state.copyWith(action: DetailAction.failed, message: '$e'));
      return false;
    }
  }

  /// Complete a mock checkout, unlocking the course.
  Future<bool> checkout(String method) async {
    emit(state.copyWith(action: DetailAction.working));
    try {
      await _repository.checkout(slug, method: method);
      await load();
      emit(state.copyWith(action: DetailAction.purchased));
      return true;
    } catch (e) {
      emit(state.copyWith(action: DetailAction.failed, message: '$e'));
      return false;
    }
  }

  Future<void> markLessonComplete(int lessonId) async {
    try {
      await _repository.markLessonComplete(slug, lessonId);
      await load();
    } catch (_) {/* ignore transient progress write failures */}
  }

  Future<void> submitReview(int rating, String comment) async {
    await _repository.submitReview(slug, rating, comment);
    await load();
  }
}
