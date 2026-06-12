import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../cubits/auth/auth_cubit.dart';

class _Slide {
  const _Slide(this.icon, this.color, this.title, this.subtitle);
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
}

/// Three-screen intro shown once before the first login.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _controller = PageController();
  int _page = 0;

  static const _slides = [
    _Slide(
      Icons.smart_toy_rounded,
      AppColors.primary,
      "Sun'iy intellektni o'rgan",
      "ChatGPT, neyron tarmoqlar va LLM'lar — barchasi bitta ilovada, oddiy o'zbek tilida.",
    ),
    _Slide(
      Icons.play_circle_fill_rounded,
      AppColors.secondary,
      'Video darslar',
      "Har bir dars YouTube video, davomiyligi va o'qituvchisi bilan. O'z tezligingizda o'rganing.",
    ),
    _Slide(
      Icons.workspace_premium_rounded,
      AppColors.accent,
      'Sertifikat oling',
      "Kursni 100% yakunlang va shaxsiy sertifikatingizni 'Sertifikatlarim' bo'limidan oling.",
    ),
  ];

  void _next() {
    if (_page < _slides.length - 1) {
      _controller.nextPage(
        duration: AppDurations.medium,
        curve: Curves.easeOutCubic,
      );
    } else {
      _finish();
    }
  }

  Future<void> _finish() async {
    await context.read<AuthCubit>().completeOnboarding();
    if (mounted) context.go('/login');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: TextButton(
                  onPressed: _finish,
                  child: Text("O'tkazib yuborish",
                      style: AppTextStyles.body2),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _slides.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (_, i) => _SlideView(slide: _slides[i]),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            SmoothPageIndicator(
              controller: _controller,
              count: _slides.length,
              effect: const ExpandingDotsEffect(
                activeDotColor: AppColors.primary,
                dotColor: AppColors.border,
                dotHeight: 8,
                dotWidth: 8,
                expansionFactor: 3,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: AppButton(
                _page == _slides.length - 1 ? 'Boshlash' : 'Keyingisi',
                icon: _page == _slides.length - 1
                    ? Icons.rocket_launch_rounded
                    : Icons.arrow_forward_rounded,
                onPressed: _next,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SlideView extends StatelessWidget {
  const _SlideView({required this.slide});
  final _Slide slide;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 160,
            height: 160,
            decoration: BoxDecoration(
              color: slide.color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
              border: Border.all(color: slide.color.withValues(alpha: 0.3)),
            ),
            child: Icon(slide.icon, size: 72, color: slide.color),
          ),
          const SizedBox(height: AppSpacing.xxl),
          Text(slide.title,
              style: AppTextStyles.h1, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.md),
          Text(
            slide.subtitle,
            style: AppTextStyles.body1.copyWith(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
