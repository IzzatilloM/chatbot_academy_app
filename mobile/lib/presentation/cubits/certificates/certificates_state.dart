part of 'certificates_cubit.dart';

enum CertStatus { initial, loading, loaded, error }

class CertificatesState extends Equatable {
  const CertificatesState({
    this.status = CertStatus.initial,
    this.certificates = const [],
    this.message,
  });

  final CertStatus status;
  final List<CertificateModel> certificates;
  final String? message;

  CertificatesState copyWith({
    CertStatus? status,
    List<CertificateModel>? certificates,
    String? message,
  }) {
    return CertificatesState(
      status: status ?? this.status,
      certificates: certificates ?? this.certificates,
      message: message,
    );
  }

  @override
  List<Object?> get props => [status, certificates, message];
}
