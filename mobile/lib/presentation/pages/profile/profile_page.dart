import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/avatar_widget.dart';
import '../../../core/widgets/badge_widget.dart';
import '../../../data/models/user_model.dart';
import '../../cubits/auth/auth_cubit.dart';

/// Profile tab: identity header, level/XP, stats grid and a settings menu.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        final user = state.user;
        if (user == null) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }
        return CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverAppBar(
              pinned: true,
              backgroundColor: AppColors.background,
              surfaceTintColor: Colors.transparent,
              toolbarHeight: 64,
              title: Text('Profil', style: AppTextStyles.h2),
              actions: [
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => context.push('/profile/edit'),
                ),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md, AppSpacing.sm, AppSpacing.md, 110),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _IdentityCard(user: user)
                      .animate()
                      .fadeIn(duration: 400.ms)
                      .slideY(begin: 0.1),
                  const SizedBox(height: AppSpacing.md),
                  _StatsGrid(user: user),
                  const SizedBox(height: AppSpacing.lg),
                  _MenuList(user: user),
                ]),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _IdentityCard extends StatelessWidget {
  const _IdentityCard({required this.user});
  final UserModel user;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: AppRadius.rXl,
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Column(
        children: [
          Row(
            children: [
              AvatarWidget(
                name: user.displayName,
                imageUrl: user.avatar,
                size: 72,
                borderColor: AppColors.primaryLight,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(user.displayName,
                              style: AppTextStyles.h2,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                        ),
                        if (user.isPremium) ...[
                          const SizedBox(width: AppSpacing.sm),
                          const BadgeWidget('PREMIUM',
                              color: AppColors.warning,
                              filled: true,
                              size: BadgeSize.small),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text('@${user.username}', style: AppTextStyles.body2),
                    const SizedBox(height: 2),
                    Text(user.email,
                        style: AppTextStyles.caption,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ],
          ),
          if (user.bio.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(user.bio,
                  style: AppTextStyles.body2
                      .copyWith(color: AppColors.textPrimary)),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          // Level + XP progress.
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.25),
                  borderRadius: AppRadius.rFull,
                ),
                child: Text('LEVEL ${user.level}',
                    style: AppTextStyles.caption.copyWith(
                        color: Colors.white, fontWeight: FontWeight.w700)),
              ),
              const Spacer(),
              Text('${user.xp} / ${user.xpForNextLevel} XP',
                  style: AppTextStyles.caption.copyWith(color: Colors.white)),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: user.levelProgress,
              minHeight: 8,
              backgroundColor: Colors.white.withValues(alpha: 0.15),
              valueColor: const AlwaysStoppedAnimation(AppColors.accent),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.user});
  final UserModel user;

  @override
  Widget build(BuildContext context) {
    final s = user.stats;
    final items = [
      (Icons.menu_book_rounded, '${s.enrolledCourses}', 'Kurslar',
          AppColors.primary),
      (Icons.verified_rounded, '${s.completedCourses}', 'Yakunlangan',
          AppColors.accent),
      (Icons.workspace_premium_rounded, '${s.certificates}', 'Sertifikat',
          AppColors.warning),
      (Icons.local_fire_department_rounded, '${user.streakDays}', 'Streak',
          AppColors.secondary),
    ];
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: AppSpacing.md,
      crossAxisSpacing: AppSpacing.md,
      childAspectRatio: 1.9,
      children: [
        for (final it in items)
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.rLg,
              border: Border.all(color: AppColors.border, width: 0.5),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: it.$4.withValues(alpha: 0.15),
                    borderRadius: AppRadius.rMd,
                  ),
                  child: Icon(it.$1, color: it.$4, size: 22),
                ),
                const SizedBox(width: AppSpacing.sm),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(it.$2,
                        style: AppTextStyles.h2
                            .copyWith(fontWeight: FontWeight.w700)),
                    Text(it.$3, style: AppTextStyles.caption),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _MenuList extends StatelessWidget {
  const _MenuList({required this.user});
  final UserModel user;

  Future<void> _open(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.rLg),
        title: Text('Chiqish', style: AppTextStyles.h3),
        content: Text('Hisobingizdan chiqmoqchimisiz?',
            style: AppTextStyles.body2),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('Bekor qilish', style: AppTextStyles.body2),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<AuthCubit>().logout();
            },
            child: Text('Chiqish',
                style: AppTextStyles.body1.copyWith(color: AppColors.error)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _MenuTile(
          icon: Icons.workspace_premium_rounded,
          color: AppColors.warning,
          title: 'Sertifikatlarim',
          trailing: user.stats.certificates > 0
              ? BadgeWidget('${user.stats.certificates}',
                  color: AppColors.warning, filled: true, size: BadgeSize.small)
              : null,
          onTap: () => context.push('/certificates'),
        ),
        _MenuTile(
          icon: Icons.edit_rounded,
          color: AppColors.primary,
          title: 'Profilni tahrirlash',
          onTap: () => context.push('/profile/edit'),
        ),
        _MenuTile(
          icon: Icons.notifications_none_rounded,
          color: AppColors.info,
          title: 'Bildirishnomalar',
          onTap: () => _comingSoon(context),
        ),
        _MenuTile(
          icon: Icons.help_outline_rounded,
          color: AppColors.accent,
          title: 'Yordam va qo\'llab-quvvatlash',
          onTap: () => _open('https://t.me/chatbotacademy'),
        ),
        _MenuTile(
          icon: Icons.info_outline_rounded,
          color: AppColors.textSecondary,
          title: 'Ilova haqida',
          onTap: () => _about(context),
        ),
        const SizedBox(height: AppSpacing.md),
        AppButton.outline(
          'Chiqish',
          icon: Icons.logout_rounded,
          onPressed: () => _confirmLogout(context),
        ),
        const SizedBox(height: AppSpacing.md),
        Text('ChatBot Academy · v1.0.0', style: AppTextStyles.caption),
      ],
    );
  }

  void _comingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('Tez orada qo\'shiladi 🔜'),
    ));
  }

  void _about(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'ChatBot Academy',
      applicationVersion: '1.0.0',
      applicationIcon: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.smart_toy_rounded, color: Colors.white),
      ),
      children: [
        const SizedBox(height: AppSpacing.sm),
        Text(
          "Sun'iy intellektni o'rganish platformasi. Video darslar, "
          'sertifikatlar va jonli jamoa.',
          style: AppTextStyles.body2,
        ),
      ],
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.onTap,
    this.trailing,
  });

  final IconData icon;
  final Color color;
  final String title;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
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
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: AppRadius.rSm,
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: Text(title, style: AppTextStyles.body1)),
            if (trailing != null) ...[
              trailing!,
              const SizedBox(width: AppSpacing.sm),
            ],
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}
