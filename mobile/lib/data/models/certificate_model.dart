import 'package:intl/intl.dart';

/// A completion certificate. Mirrors the backend `CertificateSerializer`.
class CertificateModel {
  const CertificateModel({
    required this.id,
    required this.certificateNumber,
    this.courseTitle = '',
    this.courseSlug = '',
    this.categoryName = '',
    this.instructorName = '',
    this.recipientName = '',
    this.lessonsCount = 0,
    this.issuedAt,
  });

  final int id;
  final String certificateNumber;
  final String courseTitle;
  final String courseSlug;
  final String categoryName;
  final String instructorName;
  final String recipientName;
  final int lessonsCount;
  final DateTime? issuedAt;

  String get issuedDateLabel =>
      issuedAt != null ? DateFormat('d-MMMM, yyyy', 'uz').format(issuedAt!) : '';

  String get issuedDateShort =>
      issuedAt != null ? DateFormat('dd.MM.yyyy').format(issuedAt!) : '';

  factory CertificateModel.fromJson(Map<String, dynamic> json) =>
      CertificateModel(
        id: json['id'] as int,
        certificateNumber: json['certificate_number'] as String? ?? '',
        courseTitle: json['course_title'] as String? ?? '',
        courseSlug: json['course_slug'] as String? ?? '',
        categoryName: json['category_name'] as String? ?? '',
        instructorName: json['instructor_name'] as String? ?? '',
        recipientName: json['recipient_name'] as String? ?? '',
        lessonsCount: json['lessons_count'] as int? ?? 0,
        issuedAt: json['issued_at'] != null
            ? DateTime.tryParse(json['issued_at'] as String)
            : null,
      );
}
