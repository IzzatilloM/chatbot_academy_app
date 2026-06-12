import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/progress_ring.dart';
import '../../../data/models/enrollment_model.dart';
import '../../../injection/injection.dart';
import '../../cubits/learning/learning_cubit.dart';
import '../../widgets/course_row_card.dart';

/// Progress tab: the user's enrollments split into in-progress and completed,
/// with a "continue learning" hero.
class LearningPage extends StatelessWidget {
  const LearningPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<LearningCubit>()..load(),
      child: const _LearningView(),
    );
  }
}

class _LearningView extends StatelessWidget {
  const _LearningView();

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.primary,
      backgroundColor: AppColors.surface,
      onRefresh: () => context.read<LearningCubit>().refresh(),
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          SliverAppBar(
            pinned: true,
            backgroundColor: AppColors.background,
            surfaceTintColor: Colors.transparent,
            toolbarHeight: 64,
            title: Text("O'qish yo'lim", style: AppTextStyles.h2),
          ),
          BlocBuilder<LearningCubit, LearningState>(
            builder: (context, state) {
              if (state.status == LearningStatus.loading ||
                  state.status == LearningStatus.initial) {
                return const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                );
              }
              if (state.enrollments.isEmpty) {
                return SliverFillRemaining(
                  hasScrollBody: false,
                  child: _Empty(onBrowse: () => context.go('/main')),
                );
              }
              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md, AppSpacing.sm, AppSpacing.md, 110),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _SummaryRow(state: state),
                    const SizedBox(height: AppSpacing.lg),
                    if (state.continueLearning != null) ...[
                      Text('Davom etish', style: AppTextStyles.h3),
                      const SizedBox(height: AppSpacing.sm),
                      _ContinueCard(enrollment: state.continueLearning!),
                      const SizedBox(height: AppSpacing.lg),
                    ],
                    if (state.inProgress.isNotEmpty) ...[
                      Text('Jarayonda (${state.inProgress.length})',
                          style: AppTextStyles.h3),
                      const SizedBox(height: AppSpacing.sm),
                      for (final e in state.inProgress)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.md),
                          child: CourseRowCard(
                            course: e.course,
                            progress: e.progressPercentage / 100,
                            trailing: Text('${e.progressPercentage}%',
                                style: AppTextStyles.body1.copyWith(
                                    color: AppColors.accent,
                                    fontWeight: FontWeight.w700)),
                            onTap: () =>
                                context.push('/course/${e.course.slug}'),
                          ),
                        ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                    if (state.completed.isNotEmpty) ...[
                      Text('Yakunlangan (${state.completed.length})',
                          style: AppTextStyles.h3),
                      const SizedBox(height: AppSpacing.sm),
                      for (final e in state.completed)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.md),
                          child: CourseRowCard(
                            course: e.course,
                            trailing: const Icon(Icons.verified_rounded,
                                color: AppColors.accent, size: 22),
                            onTap: () =>
                                context.push('/course/${e.course.slug}'),
                          ),
                        ),
                    ],
                  ]),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.state});
  final LearningState state;

  @override
  Widget build(BuildContext context) {
    final total = state.enrollments.length;
    final done = state.completed.length;
    final avg = total == 0
        ? 0.0
        : state.enrollments
                .map((e) => e.progressPercentage)
                .fold<int>(0, (a, b) => a + b) /
            (total * 100);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: AppRadius.rLg,
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Row(
        children: [
          ProgressRing(value: avg, size: 72),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Umumiy progress', style: AppTextStyles.body2),
                const SizedBox(height: 4),
                Text('$done / $total kurs yakunlandi',
                    style: AppTextStyles.h3),
                const SizedBox(height: 4),
                Text('Davom eting — har kuni bir oz! 💪',
                    style: AppTextStyles.body2),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1);
  }
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({required this.enrollment});
  final EnrollmentModel enrollment;

  @override
  Widget build(BuildContext context) {
    final c = enrollment.course;
    return GestureDetector(
      onTap: () => context.push('/course/${c.slug}'),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.rLg,
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.4)),
        ),
        child: Row(
          children: [
            ProgressRing(value: enrollment.progressPercentage / 100, size: 56),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(c.title,
                      style: AppTextStyles.body1
                          .copyWith(fontWeight: FontWeight.w600),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Text('${c.instructorName} · ${c.lessonsCount} dars',
                      style: AppTextStyles.body2),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            AppButton(
              'Davom',
              expand: false,
              icon: Icons.play_arrow_rounded,
              onPressed: () => context.push('/course/${c.slug}'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.onBrowse});
  final VoidCallback onBrowse;
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.school_rounded,
                  size: 48, color: AppColors.primaryLight),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Hali kurslar yo\'q', style: AppTextStyles.h2),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Birinchi kursingizni tanlang va\no\'rganishni boshlang',
              style: AppTextStyles.body2,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton('Kurslarni ko\'rish',
                expand: false,
                icon: Icons.explore_rounded,
                onPressed: onBrowse),
          ],
        ),
      ),
    );
  }
}
