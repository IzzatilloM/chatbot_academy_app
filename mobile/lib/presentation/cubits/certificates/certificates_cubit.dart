import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/certificate_model.dart';
import '../../../data/repositories/course_repository.dart';

part 'certificates_state.dart';

/// Drives the "Sertifikatlarim" section.
class CertificatesCubit extends Cubit<CertificatesState> {
  CertificatesCubit(this._repository) : super(const CertificatesState());

  final CourseRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(status: CertStatus.loading));
    try {
      final certs = await _repository.getCertificates();
      emit(state.copyWith(status: CertStatus.loaded, certificates: certs));
    } catch (e) {
      emit(state.copyWith(status: CertStatus.error, message: '$e'));
    }
  }
}
