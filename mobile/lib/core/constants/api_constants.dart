import 'package:flutter/foundation.dart';

/// Backend endpoints and base configuration.
///
/// During local development the Django API runs on port 8013. Override
/// [baseUrl] at build time when deploying:
///   flutter build apk --dart-define=API_BASE_URL=https://api.chatbot.academy
abstract final class ApiConstants {
  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');

  /// Deployed API used by release builds when no --dart-define is given, so
  /// an APK built without arguments still talks to the live server.
  static const String _productionBaseUrl =
      'https://chatbot-academy-api.onrender.com/api/v1';

  static String get baseUrl {
    if (_envBaseUrl.isNotEmpty) return _envBaseUrl;
    if (kReleaseMode) return _productionBaseUrl;
    // Debug: the Android emulator reaches the host machine via 10.0.2.2,
    // everything else (web/desktop/iOS sim) via localhost.
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8013/api/v1';
    }
    return 'http://127.0.0.1:8013/api/v1';
  }

  // Auth
  static const String register = '/auth/register/';
  static const String login = '/auth/login/';
  static const String refresh = '/auth/token/refresh/';
  static const String me = '/auth/me/';

  // Courses
  static const String courses = '/courses/';
  static const String categories = '/courses/categories/';
  static const String enrollments = '/courses/enrollments/';
  static const String certificates = '/courses/certificates/';
  static const String payments = '/courses/payments/';

  static String courseDetail(String slug) => '/courses/$slug/';
  static String courseEnroll(String slug) => '/courses/$slug/enroll/';
  static String courseCheckout(String slug) => '/courses/$slug/checkout/';
  static String courseProgress(String slug) => '/courses/$slug/progress/';
  static String courseReview(String slug) => '/courses/$slug/review/';
  static String certificateDetail(String number) =>
      '/courses/certificates/$number/';

  // AI assistant: adaptive tutor, bot evaluator, no-code↔code bridge
  static const String templates = '/assistant/templates/';
  static const String tutorThreads = '/assistant/tutor/threads/';
  static const String botProjects = '/assistant/projects/';
  static const String botFromTemplate = '/assistant/projects/from-template/';

  static String templateDetail(String slug) => '/assistant/templates/$slug/';
  static String tutorMessage(int id) => '/assistant/tutor/threads/$id/message/';
  static String botProjectDetail(int id) => '/assistant/projects/$id/';
  static String botChat(int id) => '/assistant/projects/$id/chat/';
  static String botEvaluate(int id) => '/assistant/projects/$id/evaluate/';
  static String botReports(int id) => '/assistant/projects/$id/reports/';
  static String botCode(int id) => '/assistant/projects/$id/code/';

  static const Duration connectTimeout = Duration(seconds: 12);
  static const Duration receiveTimeout = Duration(seconds: 12);
}

/// Public social links surfaced on the profile and course screens.
abstract final class SocialLinks {
  static const String telegramBot = 'chatbotacademy_bot';
  static const String telegramChannel = 'chatbotacademy';
  static const String youtubeChannelId = 'UCxxxxxxxxxxxxxxxxxxx';
  static const String instagramUsername = 'chatbot.academy';
}
