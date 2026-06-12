import 'package:flutter/foundation.dart';

import '../datasources/course_remote_datasource.dart';
import '../models/category_model.dart';
import '../models/certificate_model.dart';
import '../models/course_detail_model.dart';
import '../models/course_model.dart';
import '../models/enrollment_model.dart';

/// Mediates between the UI and the remote data source.
///
/// Catalogue reads fall back to a small bundled sample set if the API is
/// unreachable, so the app still renders something. Authenticated actions
/// (enroll, checkout, progress) propagate errors to the caller — they must not
/// silently "succeed" offline.
class CourseRepository {
  CourseRepository(this._remote);

  final CourseRemoteDataSource _remote;

  Future<List<CourseModel>> getCourses({
    bool? featured,
    String? categorySlug,
    String? difficulty,
    String? search,
  }) async {
    try {
      final courses = await _remote.fetchCourses(
        isFeatured: featured,
        categorySlug: categorySlug,
        difficulty: difficulty,
        search: search,
      );
      if (courses.isEmpty && categorySlug == null && search == null) {
        return _sample(featured: featured);
      }
      return courses;
    } catch (e) {
      debugPrint('CourseRepository: API unavailable, using sample data ($e)');
      return _sample(featured: featured);
    }
  }

  Future<List<CategoryModel>> getCategories() async {
    try {
      final cats = await _remote.fetchCategories();
      return cats.isEmpty ? _sampleCategories : cats;
    } catch (_) {
      return _sampleCategories;
    }
  }

  Future<CourseDetailModel> getCourseDetail(String slug) =>
      _remote.fetchCourseDetail(slug);

  Future<void> enroll(String slug) => _remote.enroll(slug);

  Future<void> checkout(String slug, {String method = 'card'}) =>
      _remote.checkout(slug, method: method);

  Future<EnrollmentModel> markLessonComplete(String slug, int lessonId) =>
      _remote.markLessonComplete(slug, lessonId);

  Future<List<EnrollmentModel>> getEnrollments() => _remote.fetchEnrollments();

  Future<List<CertificateModel>> getCertificates() =>
      _remote.fetchCertificates();

  Future<void> submitReview(String slug, int rating, String comment) =>
      _remote.submitReview(slug, rating, comment);

  // ── Offline fallback catalogue ─────────────────────────
  List<CourseModel> _sample({bool? featured}) {
    final all = [
      const CourseModel(
        id: 1,
        title: "Sun'iy intellektga kirish",
        slug: 'suniy-intellektga-kirish',
        category: CategoryModel(
            id: 1, name: "Sun'iy intellekt asoslari", slug: 'ai'),
        instructorName: 'Aziz Karimov',
        isFree: true,
        isFeatured: true,
        difficulty: 'beginner',
        averageRating: 4.9,
        reviewsCount: 124,
        lessonsCount: 4,
        totalDurationSeconds: 3840,
      ),
      const CourseModel(
        id: 2,
        title: 'Katta til modellari (LLM) chuqur',
        slug: 'katta-til-modellari-llm-chuqur',
        category: CategoryModel(id: 2, name: 'LLM va GPT', slug: 'llm'),
        instructorName: 'Dilshod Rahimov',
        isFree: false,
        price: 149000,
        isFeatured: true,
        difficulty: 'intermediate',
        averageRating: 4.9,
        reviewsCount: 87,
        lessonsCount: 4,
        totalDurationSeconds: 20580,
      ),
      const CourseModel(
        id: 3,
        title: 'Machine Learning hammaga',
        slug: 'machine-learning-hammaga',
        category: CategoryModel(id: 3, name: 'Machine Learning', slug: 'ml'),
        instructorName: "Jamshid To'xtayev",
        isFree: true,
        isFeatured: true,
        difficulty: 'beginner',
        averageRating: 4.8,
        reviewsCount: 210,
        lessonsCount: 3,
        totalDurationSeconds: 21600,
      ),
      const CourseModel(
        id: 4,
        title: 'Neyron tarmoqlarni noldan quramiz',
        slug: 'neyron-tarmoqlarni-noldan-quramiz',
        category: CategoryModel(id: 4, name: 'Neyron tarmoqlar', slug: 'nn'),
        instructorName: 'Dilshod Rahimov',
        isFree: false,
        price: 149000,
        isFeatured: true,
        difficulty: 'intermediate',
        averageRating: 4.7,
        reviewsCount: 53,
        lessonsCount: 4,
        totalDurationSeconds: 10980,
      ),
    ];
    if (featured == true) return all.where((c) => c.isFeatured).toList();
    return all;
  }

  static const List<CategoryModel> _sampleCategories = [
    CategoryModel(
        id: 1, name: "Sun'iy intellekt asoslari", slug: 'ai', icon: 'sparkles'),
    CategoryModel(id: 2, name: 'Neyron tarmoqlar', slug: 'nn', icon: 'network'),
    CategoryModel(id: 3, name: 'LLM va GPT', slug: 'llm', icon: 'robot'),
    CategoryModel(
        id: 4, name: 'Machine Learning', slug: 'ml', icon: 'chart'),
    CategoryModel(id: 5, name: 'AI dasturlash', slug: 'python', icon: 'code'),
  ];
}
