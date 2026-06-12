import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_search_bar.dart';
import '../../../core/widgets/avatar_widget.dart';
import '../../../core/widgets/animated_progress_bar.dart';
import '../../../core/widgets/count_up_text.dart';
import '../../../core/widgets/gradient_card.dart';
import '../../../injection/injection.dart';
import '../../cubits/auth/auth_cubit.dart';
import '../../cubits/course/course_cubit.dart';
import '../../widgets/course_card.dart';
import '../../widgets/course_card_shimmer.dart';

/// Home tab. Provides its own [CourseCubit] and triggers an initial load.
class HomePage extends StatelessWidget {
  const HomePage({super.key, this.onNavigateToTab});

  /// Lets the home screen ask the shell to switch tabs (e.g. "See all").
  final ValueChanged<int>? onNavigateToTab;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<CourseCubit>()..load(),
      child: _HomeView(onNavigateToTab: onNavigateToTab),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView({this.onNavigateToTab});

  final ValueChanged<int>? onNavigateToTab;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.primary,
      backgroundColor: AppColors.surface,
      onRefresh: () => context.read<CourseCubit>().refresh(),
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          const _HomeAppBar(),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              100, // clear the floating bottom nav
            ),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                GestureDetector(
                  onTap: () => onNavigateToTab?.call(1),
                  child: const AbsorbPointer(
                    child: AppSearchBar(
                      recentSearches: ['ChatGPT', 'Neyron tarmoq', 'Python'],
                    ),
                  ),
                ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.2),
                const SizedBox(height: AppSpacing.lg),
                _ContinueHeroCard(onSeeCourses: () => onNavigateToTab?.call(1))
                    .animate()
                    .fadeIn(delay: 150.ms, duration: 400.ms)
                    .slideY(begin: 0.2),
                const SizedBox(height: AppSpacing.xl),
                _SectionHeader(
                  title: 'Mashhur kurslar',
                  onSeeAll: () => onNavigateToTab?.call(1),
                ).animate().fadeIn(delay: 300.ms).slideX(begin: -0.1),
                const SizedBox(height: AppSpacing.md),
                const _PopularCourses(),
                const SizedBox(height: AppSpacing.xl),
                Text('Statistikangiz', style: AppTextStyles.h2)
                    .animate()
                    .fadeIn(delay: 450.ms)
                    .slideX(begin: -0.1),
                const SizedBox(height: AppSpacing.md),
                const _StatsRow()
                    .animate()
                    .fadeIn(delay: 600.ms, duration: 400.ms)
                    .slideY(begin: 0.2),
                const SizedBox(height: AppSpacing.xl),
                Text("So'nggi faollik", style: AppTextStyles.h2)
                    .animate()
                    .fadeIn(delay: 750.ms)
                    .slideX(begin: -0.1),
                const SizedBox(height: AppSpacing.md),
                const _RecentActivityList(),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

// ── App bar (collapsing) ───────────────────────────────────
class _HomeAppBar extends StatelessWidget {
  const _HomeAppBar();

  @override
  Widget build(BuildContext context) {
    final user = context.select((AuthCubit c) => c.state.user);
    final name = user?.displayName ?? 'Talaba';
    return SliverAppBar(
      pinned: true,
      expandedHeight: 100,
      toolbarHeight: 72,
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.md,
        ),
        title: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Assalomu alaykum 👋', style: AppTextStyles.body2),
                  const SizedBox(height: 2),
                  ShaderMask(
                    shaderCallback: (b) =>
                        AppColors.primaryGradient.createShader(b),
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.h2.copyWith(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
            const _NotificationBell(),
            const SizedBox(width: AppSpacing.sm),
            AvatarWidget(name: name, size: 42, isOnline: true),
          ],
        ),
      ),
    );
  }
}

class _NotificationBell extends StatelessWidget {
  const _NotificationBell();
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.notifications_none_rounded, size: 26),
          color: AppColors.textPrimary,
        ),
        Positioned(
          right: 10,
          top: 10,
          child: Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(
              color: AppColors.secondary,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.background, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Continue-watching hero ─────────────────────────────────
class _ContinueHeroCard extends StatelessWidget {
  const _ContinueHeroCard({required this.onSeeCourses});

  final VoidCallback onSeeCourses;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CourseCubit, CourseState>(
      builder: (context, state) {
        final hero = state.featured.isNotEmpty ? state.featured.first : null;
        return GradientCard(
          height: 188,
          onTap: hero != null
              ? () => context.push('/course/${hero.slug}')
              : onSeeCourses,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: AppRadius.rSm,
                    ),
                    child: const Icon(Icons.auto_awesome_rounded,
                        color: Colors.white, size: 18),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text('TAVSIYA ETAMIZ',
                      style: AppTextStyles.caption.copyWith(
                        color: Colors.white70,
                        letterSpacing: 1,
                      )),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                hero?.title ?? "Sun'iy intellektni o'rganishni boshlang",
                style: AppTextStyles.h2.copyWith(color: Colors.white),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                hero != null
                    ? '${hero.instructorName} · ${hero.lessonsCount} dars'
                    : 'Bepul kursdan boshlang',
                style: AppTextStyles.body2.copyWith(color: Colors.white70),
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const AnimatedProgressBar(value: 0.0),
                        const SizedBox(height: 6),
                        Text('Hoziroq boshlang',
                            style: AppTextStyles.caption
                                .copyWith(color: Colors.white)),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  AppButton(
                    "Ko'rish",
                    expand: false,
                    icon: Icons.play_arrow_rounded,
                    onPressed: hero != null
                        ? () => context.push('/course/${hero.slug}')
                        : onSeeCourses,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

// ── Section header ─────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.onSeeAll});

  final String title;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: AppTextStyles.h2),
        AppButton.text('Barchasi', onPressed: onSeeAll),
      ],
    );
  }
}

// ── Popular courses (horizontal, shimmer while loading) ────
class _PopularCourses extends StatelessWidget {
  const _PopularCourses();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CourseCubit, CourseState>(
      builder: (context, state) {
        final loading = state.status == CourseStatus.loading ||
            state.status == CourseStatus.initial;
        final courses = state.popular;
        return SizedBox(
          height: 252,
          child: loading
              ? ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: 3,
                  separatorBuilder: (_, __) =>
                      const SizedBox(width: AppSpacing.md),
                  itemBuilder: (_, __) => const CourseCardShimmer(),
                )
              : ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: courses.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(width: AppSpacing.md),
                  itemBuilder: (context, i) => CourseCard(
                    course: courses[i],
                    onTap: () =>
                        context.push('/course/${courses[i].slug}'),
                  )
                      .animate()
                      .fadeIn(delay: (100 * i).ms, duration: 350.ms)
                      .slideX(begin: 0.15),
                ),
        );
      },
    );
  }
}

// ── Stats row (real user stats) ────────────────────────────
class _StatsRow extends StatelessWidget {
  const _StatsRow();

  @override
  Widget build(BuildContext context) {
    final user = context.select((AuthCubit c) => c.state.user);
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            icon: Icons.menu_book_rounded,
            value: user?.stats.enrolledCourses ?? 0,
            label: 'Kurslar',
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _StatCard(
            icon: Icons.bolt_rounded,
            value: user?.xp ?? 0,
            label: 'XP',
            color: AppColors.accent,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _StatCard(
            icon: Icons.local_fire_department_rounded,
            value: user?.streakDays ?? 0,
            label: 'Streak',
            suffix: ' kun',
            color: AppColors.secondary,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
    this.suffix = '',
  });

  final IconData icon;
  final int value;
  final String label;
  final Color color;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.md,
        horizontal: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.rLg,
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: AppRadius.rMd,
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: AppSpacing.sm),
          CountUpText(
            value,
            suffix: suffix,
            style: AppTextStyles.h3.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 2),
          Text(label, style: AppTextStyles.caption),
        ],
      ),
    );
  }
}

// ── Recent activity timeline ───────────────────────────────
class _RecentActivityList extends StatelessWidget {
  const _RecentActivityList();

  static const _items = [
    (Icons.check_circle_rounded, AppColors.accent, 'Dars tugallandi',
        '"Neyron tarmoq nima?" · AI asoslari', '2 soat oldin'),
    (Icons.emoji_events_rounded, AppColors.warning, 'Yangi yutuq',
        '"Birinchi qadam" nishoni ochildi', 'Kecha'),
    (Icons.workspace_premium_rounded, AppColors.primary, 'Sertifikat',
        'Machine Learning hammaga yakunlandi', '3 kun oldin'),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < _items.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: _ActivityTile(
              icon: _items[i].$1,
              color: _items[i].$2,
              title: _items[i].$3,
              subtitle: _items[i].$4,
              time: _items[i].$5,
            )
                .animate()
                .fadeIn(delay: (150 * i).ms, duration: 350.ms)
                .slideX(begin: 0.1),
          ),
      ],
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.time,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final String time;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.rMd,
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: AppRadius.rSm,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.body1),
                const SizedBox(height: 2),
                Text(subtitle,
                    style: AppTextStyles.body2,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(time, style: AppTextStyles.caption),
        ],
      ),
    );
  }
}
