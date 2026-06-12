import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/youtube.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/avatar_widget.dart';
import '../../../core/widgets/badge_widget.dart';
import '../../../data/models/course_detail_model.dart';
import '../../../data/models/lesson_model.dart';
import '../../../injection/injection.dart';
import '../../cubits/auth/auth_cubit.dart';
import '../../cubits/course_detail/course_detail_cubit.dart';
import '../lesson/lesson_player_page.dart';
import 'widgets/review_sheet.dart';

/// Full course detail: hero trailer, instructor, curriculum, reviews and a
/// sticky enroll / buy / continue action bar.
class CourseDetailPage extends StatelessWidget {
  const CourseDetailPage({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<CourseDetailCubit>(param1: slug)..load(),
      child: const _DetailView(),
    );
  }
}

class _DetailView extends StatelessWidget {
  const _DetailView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<CourseDetailCubit, CourseDetailState>(
        listenWhen: (p, c) => p.action != c.action,
        listener: _onAction,
        builder: (context, state) {
          if (state.status == DetailStatus.loading ||
              state.status == DetailStatus.initial) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }
          if (state.status == DetailStatus.error || state.detail == null) {
            return _ErrorView(onRetry: () => context.read<CourseDetailCubit>().load());
          }
          return _Loaded(detail: state.detail!);
        },
      ),
    );
  }

  void _onAction(BuildContext context, CourseDetailState state) {
    final messenger = ScaffoldMessenger.of(context);
    switch (state.action) {
      case DetailAction.enrolled:
        messenger.showSnackBar(const SnackBar(
          content: Text('✅ Kursga muvaffaqiyatli yozildingiz!'),
          backgroundColor: AppColors.success,
        ));
        context.read<AuthCubit>().refreshUser();
      case DetailAction.purchased:
        messenger.showSnackBar(const SnackBar(
          content: Text('🎉 To\'lov muvaffaqiyatli! Kurs ochildi.'),
          backgroundColor: AppColors.success,
        ));
        context.read<AuthCubit>().refreshUser();
      case DetailAction.paymentRequired:
        final detail = state.detail;
        if (detail != null) {
          context.push('/checkout/${detail.slug}', extra: detail).then((_) {
            if (context.mounted) context.read<CourseDetailCubit>().load();
          });
        }
      case DetailAction.failed:
        messenger.showSnackBar(SnackBar(
          content: Text(state.message ?? 'Xatolik yuz berdi'),
          backgroundColor: AppColors.error,
        ));
      default:
        break;
    }
  }
}

class _Loaded extends StatelessWidget {
  const _Loaded({required this.detail});

  final CourseDetailModel detail;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            _HeroAppBar(detail: detail),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md, AppSpacing.md, AppSpacing.md, 120),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _Header(detail: detail),
                  const SizedBox(height: AppSpacing.md),
                  _MetaRow(detail: detail),
                  const SizedBox(height: AppSpacing.lg),
                  _InstructorCard(detail: detail),
                  const SizedBox(height: AppSpacing.lg),
                  Text('Kurs haqida', style: AppTextStyles.h3),
                  const SizedBox(height: AppSpacing.sm),
                  Text(detail.description, style: AppTextStyles.body1
                      .copyWith(color: AppColors.textSecondary)),
                  const SizedBox(height: AppSpacing.lg),
                  _CurriculumSection(detail: detail),
                  const SizedBox(height: AppSpacing.lg),
                  _ReviewsSection(detail: detail),
                ]),
              ),
            ),
          ],
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: _ActionBar(detail: detail),
        ),
      ],
    );
  }
}

// ── Hero app bar with trailer thumbnail ────────────────────
class _HeroAppBar extends StatelessWidget {
  const _HeroAppBar({required this.detail});
  final CourseDetailModel detail;

  @override
  Widget build(BuildContext context) {
    final vid = detail.trailerYoutubeId;
    return SliverAppBar(
      pinned: true,
      expandedHeight: 240,
      backgroundColor: AppColors.surface,
      leading: _CircleBtn(
        icon: Icons.arrow_back_rounded,
        onTap: () => context.pop(),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            if (vid.isNotEmpty)
              CachedNetworkImage(
                imageUrl: YouTubeThumbs.hq(vid),
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) => const _HeroFallback(),
              )
            else
              const _HeroFallback(),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, AppColors.background],
                  stops: [0.4, 1],
                ),
              ),
            ),
            Center(
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.92),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 20,
                    ),
                  ],
                ),
                child: const Icon(Icons.play_arrow_rounded,
                    color: AppColors.primary, size: 40),
              ),
            ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(
                  begin: const Offset(1, 1),
                  end: const Offset(1.08, 1.08),
                  duration: 1200.ms,
                ),
          ],
        ),
      ),
    );
  }
}

class _HeroFallback extends StatelessWidget {
  const _HeroFallback();
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.heroGradient),
      alignment: Alignment.center,
      child: Icon(Icons.smart_toy_rounded,
          size: 64, color: AppColors.primaryLight.withValues(alpha: 0.5)),
    );
  }
}

class _CircleBtn extends StatelessWidget {
  const _CircleBtn({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Material(
        color: Colors.black.withValues(alpha: 0.35),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
        ),
      ),
    );
  }
}

// ── Title + badges ─────────────────────────────────────────
class _Header extends StatelessWidget {
  const _Header({required this.detail});
  final CourseDetailModel detail;

  @override
  Widget build(BuildContext context) {
    final c = detail.course;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            BadgeWidget(c.categoryName, color: AppColors.primary),
            const SizedBox(width: AppSpacing.sm),
            BadgeWidget(c.difficultyLabel,
                color: AppColors.difficulty(c.difficulty)),
            const Spacer(),
            if (detail.hasAccess)
              const BadgeWidget('OCHIQ',
                  color: AppColors.accent, filled: true, icon: Icons.lock_open_rounded),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(c.title, style: AppTextStyles.h1),
      ],
    );
  }
}

// ── Rating / lessons / duration ────────────────────────────
class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.detail});
  final CourseDetailModel detail;

  @override
  Widget build(BuildContext context) {
    final c = detail.course;
    return Row(
      children: [
        _meta(Icons.star_rounded, c.averageRating.toStringAsFixed(1),
            '${c.reviewsCount} sharh', AppColors.warning),
        _divider(),
        _meta(Icons.play_circle_outline_rounded, '${c.lessonsCount}',
            'dars', AppColors.primaryLight),
        _divider(),
        _meta(Icons.schedule_rounded, c.durationLabel, 'davomiyligi',
            AppColors.accent),
      ],
    );
  }

  Widget _divider() => Container(
        width: 1,
        height: 34,
        color: AppColors.border,
        margin: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      );

  Widget _meta(IconData icon, String value, String label, Color color) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(value, style: AppTextStyles.body1
              .copyWith(fontWeight: FontWeight.w700)),
          Text(label, style: AppTextStyles.caption),
        ],
      ),
    );
  }
}

// ── Instructor ─────────────────────────────────────────────
class _InstructorCard extends StatelessWidget {
  const _InstructorCard({required this.detail});
  final CourseDetailModel detail;

  @override
  Widget build(BuildContext context) {
    final i = detail.instructor;
    final name = i?.displayName ?? detail.course.instructorName;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.rLg,
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Row(
        children: [
          AvatarWidget(name: name, imageUrl: i?.avatar, size: 52),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("O'qituvchi", style: AppTextStyles.caption),
                Text(name.isEmpty ? 'ChatBot Academy' : name,
                    style: AppTextStyles.h3),
                if ((i?.bio ?? '').isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(i!.bio,
                      style: AppTextStyles.body2,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Curriculum ─────────────────────────────────────────────
class _CurriculumSection extends StatelessWidget {
  const _CurriculumSection({required this.detail});
  final CourseDetailModel detail;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('Dasturlar', style: AppTextStyles.h3),
            const Spacer(),
            Text('${detail.lessons.length} ta dars',
                style: AppTextStyles.body2),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        for (var i = 0; i < detail.lessons.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: _LessonTile(
              detail: detail,
              lesson: detail.lessons[i],
              index: i + 1,
            ),
          ),
      ],
    );
  }
}

class _LessonTile extends StatelessWidget {
  const _LessonTile({
    required this.detail,
    required this.lesson,
    required this.index,
  });

  final CourseDetailModel detail;
  final LessonModel lesson;
  final int index;

  void _open(BuildContext context) {
    if (lesson.isLocked) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('🔒 Bu dars qulflangan. Kursni xarid qiling.'),
        backgroundColor: AppColors.surfaceVariant,
      ));
      return;
    }
    context.push(
      '/lesson',
      extra: LessonPlayerArgs(
        slug: detail.slug,
        lessons: detail.lessons,
        startLesson: lesson,
        cubit: context.read<CourseDetailCubit>(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locked = lesson.isLocked;
    return GestureDetector(
      onTap: () => _open(context),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.rMd,
          border: Border.all(color: AppColors.border, width: 0.5),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: locked
                    ? AppColors.surfaceVariant
                    : AppColors.primary.withValues(alpha: 0.15),
                borderRadius: AppRadius.rSm,
              ),
              alignment: Alignment.center,
              child: Icon(
                locked
                    ? Icons.lock_rounded
                    : Icons.play_arrow_rounded,
                color: locked ? AppColors.textHint : AppColors.primaryLight,
                size: 22,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('$index. ${lesson.title}',
                      style: AppTextStyles.body1,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Text(lesson.durationLabel, style: AppTextStyles.caption),
                      if (lesson.isPreview) ...[
                        const SizedBox(width: AppSpacing.sm),
                        const BadgeWidget('BEPUL',
                            color: AppColors.accent, size: BadgeSize.small),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Reviews ────────────────────────────────────────────────
class _ReviewsSection extends StatelessWidget {
  const _ReviewsSection({required this.detail});
  final CourseDetailModel detail;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('Sharhlar', style: AppTextStyles.h3),
            const Spacer(),
            if (detail.isEnrolled)
              AppButton.text('Sharh qoldirish', onPressed: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (_) => ReviewSheet(
                    onSubmit: (rating, comment) => context
                        .read<CourseDetailCubit>()
                        .submitReview(rating, comment),
                  ),
                );
              }),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (detail.reviews.isEmpty)
          Text('Hali sharhlar yo\'q. Birinchi bo\'ling!',
              style: AppTextStyles.body2)
        else
          for (final r in detail.reviews)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: AppRadius.rMd,
                  border: Border.all(color: AppColors.border, width: 0.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        AvatarWidget(name: r.authorName, size: 34),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(r.authorName,
                              style: AppTextStyles.body1
                                  .copyWith(fontWeight: FontWeight.w600)),
                        ),
                        Row(
                          children: List.generate(
                            5,
                            (i) => Icon(
                              i < r.rating
                                  ? Icons.star_rounded
                                  : Icons.star_border_rounded,
                              size: 15,
                              color: AppColors.warning,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (r.comment.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Text(r.comment, style: AppTextStyles.body2),
                    ],
                  ],
                ),
              ),
            ),
      ],
    );
  }
}

// ── Sticky action bar ──────────────────────────────────────
class _ActionBar extends StatelessWidget {
  const _ActionBar({required this.detail});
  final CourseDetailModel detail;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CourseDetailCubit>().state;
    final working = state.isWorking;
    final cubit = context.read<CourseDetailCubit>();

    String label;
    IconData icon;
    VoidCallback onTap;

    if (detail.hasAccess) {
      label = detail.progressPercentage > 0 ? 'Davom etish' : 'Boshlash';
      icon = Icons.play_arrow_rounded;
      onTap = () => _continue(context);
    } else if (detail.isFree) {
      label = 'Bepul boshlash';
      icon = Icons.lock_open_rounded;
      onTap = () => cubit.enroll();
    } else {
      label = 'Sotib olish · ${detail.course.priceLabel}';
      icon = Icons.shopping_cart_checkout_rounded;
      onTap = () async {
        await context.push('/checkout/${detail.slug}', extra: detail);
        // Reload so a successful purchase unlocks the curriculum here.
        if (context.mounted) context.read<CourseDetailCubit>().load();
      };
    }

    return Container(
      padding: EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md,
          AppSpacing.md + MediaQuery.of(context).padding.bottom),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          if (detail.hasAccess && detail.progressPercentage > 0) ...[
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('${detail.progressPercentage}%',
                    style: AppTextStyles.h3
                        .copyWith(color: AppColors.accent)),
                Text('tugallandi', style: AppTextStyles.caption),
              ],
            ),
            const SizedBox(width: AppSpacing.md),
          ],
          Expanded(
            child: AppButton(
              label,
              icon: icon,
              isLoading: working,
              onPressed: onTap,
            ),
          ),
        ],
      ),
    );
  }

  void _continue(BuildContext context) {
    // Jump to the first not-yet-completed unlocked lesson (or the first one).
    final unlocked = detail.lessons.where((l) => !l.isLocked).toList();
    if (unlocked.isEmpty) return;
    final start = unlocked.first;
    context.push(
      '/lesson',
      extra: LessonPlayerArgs(
        slug: detail.slug,
        lessons: detail.lessons,
        startLesson: start,
        cubit: context.read<CourseDetailCubit>(),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.onRetry});
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cloud_off_rounded,
              size: 56, color: AppColors.textHint),
          const SizedBox(height: AppSpacing.md),
          Text('Kursni yuklab bo\'lmadi', style: AppTextStyles.h3),
          const SizedBox(height: AppSpacing.md),
          AppButton.outline('Qayta urinish', expand: false, onPressed: onRetry),
        ],
      ),
    );
  }
}
