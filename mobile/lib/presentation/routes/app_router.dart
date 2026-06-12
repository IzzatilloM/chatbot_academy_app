import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/course_detail_model.dart';
import '../../injection/injection.dart';
import '../cubits/auth/auth_cubit.dart';
import '../pages/auth/login_page.dart';
import '../pages/auth/register_page.dart';
import '../pages/bot_builder/bot_builder_page.dart';
import '../pages/certificates/certificate_detail_page.dart';
import '../pages/certificates/certificates_page.dart';
import '../pages/checkout/checkout_page.dart';
import '../pages/course_detail/course_detail_page.dart';
import '../pages/lesson/lesson_player_page.dart';
import '../pages/main_shell.dart';
import '../pages/onboarding/onboarding_page.dart';
import '../pages/profile/edit_profile_page.dart';
import '../pages/splash/splash_page.dart';
import '../pages/template/template_detail_page.dart';
import '../pages/tutor/tutor_page.dart';
import '../../data/models/certificate_model.dart';

/// Centralised route table with an auth-aware redirect.
abstract final class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/splash',
    refreshListenable: GoRouterRefreshStream(sl<AuthCubit>().stream),
    redirect: _redirect,
    routes: [
      GoRoute(
        path: '/splash',
        pageBuilder: (c, s) => _fade(s, const SplashPage()),
      ),
      GoRoute(
        path: '/onboarding',
        pageBuilder: (c, s) => _fade(s, const OnboardingPage()),
      ),
      GoRoute(
        path: '/login',
        pageBuilder: (c, s) => _fade(s, const LoginPage()),
      ),
      GoRoute(
        path: '/register',
        pageBuilder: (c, s) => _fadeSlide(s, const RegisterPage()),
      ),
      GoRoute(
        path: '/main',
        pageBuilder: (c, s) => _fade(s, const MainShell()),
      ),
      GoRoute(
        path: '/course/:slug',
        pageBuilder: (c, s) => _fadeSlide(
          s,
          CourseDetailPage(slug: s.pathParameters['slug']!),
        ),
      ),
      GoRoute(
        path: '/checkout/:slug',
        pageBuilder: (c, s) => _fadeSlide(
          s,
          CheckoutPage(detail: s.extra as CourseDetailModel),
        ),
      ),
      GoRoute(
        path: '/lesson',
        pageBuilder: (c, s) {
          final args = s.extra as LessonPlayerArgs;
          return _fadeSlide(s, LessonPlayerPage(args: args));
        },
      ),
      GoRoute(
        path: '/tutor',
        pageBuilder: (c, s) => _fadeSlide(s, const TutorPage()),
      ),
      GoRoute(
        path: '/template/:slug',
        pageBuilder: (c, s) => _fadeSlide(
          s,
          TemplateDetailPage(slug: s.pathParameters['slug']!),
        ),
      ),
      GoRoute(
        path: '/bot/:id',
        pageBuilder: (c, s) => _fadeSlide(
          s,
          BotBuilderPage(projectId: int.parse(s.pathParameters['id']!)),
        ),
      ),
      GoRoute(
        path: '/certificates',
        pageBuilder: (c, s) => _fadeSlide(s, const CertificatesPage()),
      ),
      GoRoute(
        path: '/certificate',
        pageBuilder: (c, s) => _fadeSlide(
          s,
          CertificateDetailPage(certificate: s.extra as CertificateModel),
        ),
      ),
      GoRoute(
        path: '/profile/edit',
        pageBuilder: (c, s) => _fadeSlide(s, const EditProfilePage()),
      ),
    ],
  );

  /// Gate routes behind auth + onboarding state.
  static String? _redirect(BuildContext context, GoRouterState state) {
    final auth = sl<AuthCubit>().state;
    final loc = state.matchedLocation;
    const gateRoutes = {'/login', '/register', '/onboarding', '/splash'};

    // Still restoring the session → hold on splash.
    if (auth.status == AuthStatus.initial ||
        auth.status == AuthStatus.checking) {
      return loc == '/splash' ? null : '/splash';
    }

    final authed = auth.status == AuthStatus.authenticated;

    if (!authed) {
      if (!auth.onboarded) return loc == '/onboarding' ? null : '/onboarding';
      if (loc == '/splash') return '/login';
      return gateRoutes.contains(loc) ? null : '/login';
    }

    // Authenticated users shouldn't sit on splash/auth/onboarding screens.
    if (gateRoutes.contains(loc)) return '/main';
    return null;
  }

  static CustomTransitionPage<void> _fade(GoRouterState state, Widget child) {
    return CustomTransitionPage<void>(
      key: state.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 300),
      transitionsBuilder: (c, a, s, ch) =>
          FadeTransition(opacity: a, child: ch),
    );
  }

  static CustomTransitionPage<void> _fadeSlide(
    GoRouterState state,
    Widget child,
  ) {
    return CustomTransitionPage<void>(
      key: state.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 350),
      transitionsBuilder: (context, animation, secondary, child) {
        final curved =
            CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, 0.04),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }
}

/// Bridges a [Stream] (the AuthCubit stream) to a [Listenable] so GoRouter
/// re-evaluates `redirect` whenever auth state changes.
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _sub = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
