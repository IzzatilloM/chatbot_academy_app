import '../../core/constants/api_constants.dart';
import '../../core/network/dio_client.dart';
import '../models/category_model.dart';
import '../models/certificate_model.dart';
import '../models/course_detail_model.dart';
import '../models/course_model.dart';
import '../models/enrollment_model.dart';

/// Raised when a paid course is accessed without payment (HTTP 402).
class PaymentRequiredException implements Exception {
  PaymentRequiredException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Reads the course catalogue and drives enroll / checkout / progress.
class CourseRemoteDataSource {
  CourseRemoteDataSource(this._client);

  final DioClient _client;

  List _unwrap(dynamic data) => (data is Map && data['results'] is List)
      ? data['results'] as List
      : (data as List);

  /// GET /courses/ with optional filters. Returns the paginated `results`.
  Future<List<CourseModel>> fetchCourses({
    bool? isFeatured,
    String? categorySlug,
    String? difficulty,
    String? search,
  }) async {
    final response = await _client.dio.get(
      ApiConstants.courses,
      queryParameters: {
        if (isFeatured != null) 'is_featured': isFeatured,
        if (categorySlug != null) 'category__slug': categorySlug,
        if (difficulty != null) 'difficulty': difficulty,
        if (search != null && search.isNotEmpty) 'search': search,
      },
    );
    return _unwrap(response.data)
        .map((e) => CourseModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<CategoryModel>> fetchCategories() async {
    final response = await _client.dio.get(ApiConstants.categories);
    return _unwrap(response.data)
        .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// GET /courses/{slug}/ — full detail (curriculum, instructor, reviews).
  Future<CourseDetailModel> fetchCourseDetail(String slug) async {
    final response = await _client.dio.get(ApiConstants.courseDetail(slug));
    return CourseDetailModel.fromJson(response.data as Map<String, dynamic>);
  }

  /// POST /courses/{slug}/enroll/. Throws [PaymentRequiredException] on 402.
  Future<void> enroll(String slug) async {
    final res = await _client.dio.post(ApiConstants.courseEnroll(slug));
    if (res.statusCode == 402) {
      throw PaymentRequiredException(
        res.data['detail']?.toString() ?? 'To\'lov talab qilinadi.',
      );
    }
    if (res.statusCode != 200 && res.statusCode != 201) {
      throw Exception('Enroll failed (${res.statusCode})');
    }
  }

  /// POST /courses/{slug}/checkout/ — mock purchase that unlocks the course.
  Future<void> checkout(String slug, {String method = 'card'}) async {
    final res = await _client.dio.post(
      ApiConstants.courseCheckout(slug),
      data: {'method': method},
    );
    if (res.statusCode != 201) {
      throw Exception(res.data['detail']?.toString() ?? 'To\'lov amalga oshmadi.');
    }
  }

  /// POST /courses/{slug}/progress/ {lesson_id} → updated enrollment.
  Future<EnrollmentModel> markLessonComplete(String slug, int lessonId) async {
    final res = await _client.dio.post(
      ApiConstants.courseProgress(slug),
      data: {'lesson_id': lessonId},
    );
    if (res.statusCode == 200 || res.statusCode == 201) {
      return EnrollmentModel.fromJson(res.data as Map<String, dynamic>);
    }
    throw Exception(res.data['detail']?.toString() ?? 'Progress saqlanmadi.');
  }

  /// GET /courses/enrollments/ — the user's enrollments.
  Future<List<EnrollmentModel>> fetchEnrollments() async {
    final res = await _client.dio.get(ApiConstants.enrollments);
    return _unwrap(res.data)
        .map((e) => EnrollmentModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// GET /courses/certificates/ — the user's certificates.
  Future<List<CertificateModel>> fetchCertificates() async {
    final res = await _client.dio.get(ApiConstants.certificates);
    return _unwrap(res.data)
        .map((e) => CertificateModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// POST /courses/{slug}/review/ {rating, comment}.
  Future<void> submitReview(String slug, int rating, String comment) async {
    await _client.dio.post(
      ApiConstants.courseReview(slug),
      data: {'rating': rating, 'comment': comment},
    );
  }
}
