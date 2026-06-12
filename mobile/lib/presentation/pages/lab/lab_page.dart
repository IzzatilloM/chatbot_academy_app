import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/assistant_models.dart';
import '../../../injection/injection.dart';
import '../../cubits/lab/lab_cubit.dart';

/// AI-Lab tab: the thesis centrepiece. Entry to the adaptive tutor, the
/// no-code↔code project templates, and the learner's own bots.
class LabPage extends StatelessWidget {
  const LabPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<LabCubit>()..load(),
      child: const _LabView(),
    );
  }
}

IconData iconForTemplate(String name) => switch (name) {
      'storefront' => Icons.storefront_rounded,
      'health' => Icons.local_hospital_rounded,
      'school' => Icons.school_rounded,
      'restaurant' => Icons.restaurant_rounded,
      'support' => Icons.support_agent_rounded,
      _ => Icons.smart_toy_rounded,
    };

class _LabView extends StatelessWidget {
  const _LabView();

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.primary,
      backgroundColor: AppColors.surface,
      onRefresh: () => context.read<LabCubit>().load(),
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        slivers: [
          SliverAppBar(
            pinned: true,
            backgroundColor: AppColors.background,
            surfaceTintColor: Colors.transparent,
            toolbarHeight: 64,
            title: Text('AI Laboratoriya', style: AppTextStyles.h2),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, 110),
            sliver: BlocBuilder<LabCubit, LabState>(
              builder: (context, state) {
                return SliverList(
                  delegate: SliverChildListDelegate([
                    const _TutorCard()
                        .animate()
                        .fadeIn(duration: 400.ms)
                        .slideY(begin: 0.1),
                    const SizedBox(height: AppSpacing.lg),
                    Text('Loyiha andozalari', style: AppTextStyles.h3),
                    Text('No-code’da quring → haqiqiy Python kodida ko‘ring',
                        style: AppTextStyles.body2),
                    const SizedBox(height: AppSpacing.sm),
                    if (state.status == LabStatus.loading)
                      const _LoadingRow()
                    else
                      ...state.templates.asMap().entries.map((e) =>
                          _TemplateTile(template: e.value)
                              .animate()
                              .fadeIn(delay: (60 * e.key).ms)
                              .slideX(begin: 0.1)),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Mening botlarim', style: AppTextStyles.h3),
                        if (state.projects.isNotEmpty)
                          Text('${state.projects.length} ta', style: AppTextStyles.body2),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    if (state.projects.isEmpty && state.status == LabStatus.loaded)
                      const _EmptyBots()
                    else
                      ...state.projects.map((p) => _ProjectTile(project: p)),
                  ]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _TutorCard extends StatelessWidget {
  const _TutorCard();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/tutor'),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: AppRadius.rLg,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.18),
                borderRadius: AppRadius.rMd,
              ),
              child: const Icon(Icons.psychology_rounded, color: Colors.white, size: 32),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('AI-tyutor', style: AppTextStyles.h3.copyWith(color: Colors.white)),
                  const SizedBox(height: 2),
                  Text("Darajangizga moslashadi. Chatbot qurish bo‘yicha savol bering.",
                      style: AppTextStyles.body2.copyWith(color: Colors.white70)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_rounded, color: Colors.white),
          ],
        ),
      ),
    );
  }
}

class _TemplateTile extends StatelessWidget {
  const _TemplateTile({required this.template});
  final ProjectTemplate template;

  @override
  Widget build(BuildContext context) {
    final color = _hex(template.color);
    return GestureDetector(
      onTap: () => context.push('/template/${template.slug}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.rMd,
          border: Border.all(color: AppColors.border, width: 0.5),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.16),
                borderRadius: AppRadius.rSm,
              ),
              child: Icon(iconForTemplate(template.icon), color: color, size: 24),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(template.title, style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(template.summary,
                      style: AppTextStyles.body2, maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 6),
                  Row(children: [
                    _Chip(template.platform, AppColors.telegram),
                    const SizedBox(width: 6),
                    _Chip(_difficultyLabel(template.difficulty),
                        AppColors.difficulty(template.difficulty)),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProjectTile extends StatelessWidget {
  const _ProjectTile({required this.project});
  final BotProject project;

  @override
  Widget build(BuildContext context) {
    final score = project.lastScore;
    return GestureDetector(
      onTap: () => context.push('/bot/${project.id}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.rMd,
          border: Border.all(color: AppColors.border, width: 0.5),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.15),
                borderRadius: AppRadius.rSm,
              ),
              child: const Icon(Icons.smart_toy_rounded, color: AppColors.primaryLight, size: 24),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(project.name, style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text('${project.intentsCount} ta intent', style: AppTextStyles.body2),
                ],
              ),
            ),
            if (score != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: _scoreColor(score).withValues(alpha: 0.16),
                  borderRadius: AppRadius.rSm,
                ),
                child: Text('$score/100',
                    style: AppTextStyles.body2.copyWith(
                        color: _scoreColor(score), fontWeight: FontWeight.w700)),
              ),
            const SizedBox(width: AppSpacing.sm),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}

class _EmptyBots extends StatelessWidget {
  const _EmptyBots();
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.rMd,
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        children: [
          const Icon(Icons.science_outlined, color: AppColors.textSecondary, size: 36),
          const SizedBox(height: AppSpacing.sm),
          Text("Hali bot qurmadingiz", style: AppTextStyles.body1),
          const SizedBox(height: 2),
          Text("Yuqoridagi andozalardan birini tanlab boshlang.",
              style: AppTextStyles.body2, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.label, this.color);
  final String label;
  final Color color;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: AppRadius.rSm,
      ),
      child: Text(label, style: AppTextStyles.caption.copyWith(color: color)),
    );
  }
}

class _LoadingRow extends StatelessWidget {
  const _LoadingRow();
  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
}

Color _hex(String value) {
  var v = value.replaceAll('#', '');
  if (v.length == 6) v = 'FF$v';
  return Color(int.tryParse(v, radix: 16) ?? 0xFF6C63FF);
}

Color _scoreColor(int score) => score >= 80
    ? AppColors.accent
    : score >= 60
        ? AppColors.warning
        : AppColors.error;

String _difficultyLabel(String d) => switch (d) {
      'beginner' => 'Boshlang‘ich',
      'intermediate' => 'O‘rta',
      'advanced' => 'Yuqori',
      _ => d,
    };
