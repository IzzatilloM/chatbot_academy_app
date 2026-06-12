// Deterministic unit + widget tests for the core data layer and design
// system. The full app boots fine (verified via `flutter build web`); these
// tests avoid runtime font fetches / live network so they stay hermetic.
import 'package:chatbot_academy/core/network/dio_client.dart';
import 'package:chatbot_academy/core/storage/token_storage.dart';
import 'package:chatbot_academy/core/widgets/badge_widget.dart';
import 'package:chatbot_academy/core/widgets/count_up_text.dart';
import 'package:chatbot_academy/data/datasources/course_remote_datasource.dart';
import 'package:chatbot_academy/data/repositories/course_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CourseRepository', () {
    test('falls back to bundled sample data when the API is unreachable',
        () async {
      // No backend reachable from the test VM → repository must degrade
      // gracefully instead of throwing.
      final repo =
          CourseRepository(CourseRemoteDataSource(DioClient(TokenStorage())));

      final all = await repo.getCourses();
      final featured = await repo.getCourses(featured: true);

      expect(all, isNotEmpty);
      expect(featured.every((c) => c.isFeatured), isTrue);
      expect(featured.length, lessThanOrEqualTo(all.length));
    });
  });

  group('BadgeWidget', () {
    testWidgets('renders its label', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: Center(child: BadgeWidget('BEPUL'))),
        ),
      );
      expect(find.text('BEPUL'), findsOneWidget);
    });
  });

  group('CountUpText', () {
    testWidgets('animates up to its target value', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: CountUpText(42, style: TextStyle(fontSize: 14)),
            ),
          ),
        ),
      );
      // Drain the count-up animation, then assert the final value is shown.
      await tester.pumpAndSettle(const Duration(seconds: 2));
      expect(find.text('42'), findsOneWidget);
    });
  });
}
