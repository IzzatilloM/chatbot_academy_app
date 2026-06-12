import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/avatar_widget.dart';
import '../../cubits/auth/auth_cubit.dart';

/// Community tab: leaderboard + official social channels.
class CommunityPage extends StatelessWidget {
  const CommunityPage({super.key});

  static Future<void> _open(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final me = context.select((AuthCubit c) => c.state.user);
    final myName = me?.displayName ?? 'Siz';
    final myXp = me?.xp ?? 0;

    // Static leaderboard with the live user spliced in.
    final board = <_LbEntry>[
      const _LbEntry('Dilshod R.', 9820, '🥇'),
      const _LbEntry('Madina Y.', 7640, '🥈'),
      const _LbEntry('Jamshid T.', 5210, '🥉'),
      _LbEntry(myName, myXp, '4'),
      const _LbEntry('Sardor A.', 1980, '5'),
    ]..sort((a, b) => b.xp.compareTo(a.xp));

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverAppBar(
          pinned: true,
          backgroundColor: AppColors.background,
          surfaceTintColor: Colors.transparent,
          toolbarHeight: 64,
          title: Text('Jamoa', style: AppTextStyles.h2),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.md, AppSpacing.sm, AppSpacing.md, 110),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              _Banner().animate().fadeIn(duration: 400.ms).slideY(begin: 0.1),
              const SizedBox(height: AppSpacing.lg),
              Text('Reyting · Top o\'quvchilar', style: AppTextStyles.h3),
              const SizedBox(height: AppSpacing.sm),
              for (var i = 0; i < board.length; i++)
                _LeaderTile(
                  rank: i + 1,
                  entry: board[i],
                  highlight: board[i].name == myName,
                ),
              const SizedBox(height: AppSpacing.lg),
              Text('Bizning kanallar', style: AppTextStyles.h3),
              const SizedBox(height: AppSpacing.sm),
              _SocialTile(
                icon: Icons.telegram,
                color: AppColors.telegram,
                title: 'Telegram kanal',
                subtitle: 'Yangiliklar va qo\'llab-quvvatlash',
                onTap: () => _open('https://t.me/chatbotacademy'),
              ),
              _SocialTile(
                icon: Icons.play_circle_fill_rounded,
                color: AppColors.youtube,
                title: 'YouTube kanal',
                subtitle: 'Bepul video darslar',
                onTap: () => _open('https://youtube.com/@3blue1brown'),
              ),
              _SocialTile(
                icon: Icons.camera_alt_rounded,
                color: AppColors.instagram,
                title: 'Instagram',
                subtitle: '@chatbot.academy',
                onTap: () => _open('https://instagram.com/chatbot.academy'),
              ),
            ]),
          ),
        ),
      ],
    );
  }
}

class _LbEntry {
  const _LbEntry(this.name, this.xp, this.medal);
  final String name;
  final int xp;
  final String medal;
}

class _Banner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: AppRadius.rLg,
      ),
      child: Row(
        children: [
          const Icon(Icons.groups_rounded, color: Colors.white, size: 40),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('10 000+ o\'quvchi',
                    style: AppTextStyles.h3.copyWith(color: Colors.white)),
                const SizedBox(height: 2),
                Text('AI ni birga o\'rganamiz. Bizga qo\'shiling!',
                    style: AppTextStyles.body2
                        .copyWith(color: Colors.white70)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LeaderTile extends StatelessWidget {
  const _LeaderTile({
    required this.rank,
    required this.entry,
    required this.highlight,
  });

  final int rank;
  final _LbEntry entry;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: highlight
            ? AppColors.primary.withValues(alpha: 0.12)
            : AppColors.surface,
        borderRadius: AppRadius.rMd,
        border: Border.all(
          color: highlight ? AppColors.primary : AppColors.border,
          width: highlight ? 1.2 : 0.5,
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            child: Text(
              rank <= 3 ? ['🥇', '🥈', '🥉'][rank - 1] : '$rank',
              style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          AvatarWidget(name: entry.name, size: 36),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              highlight ? '${entry.name} (Siz)' : entry.name,
              style: AppTextStyles.body1
                  .copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          Row(
            children: [
              const Icon(Icons.bolt_rounded,
                  color: AppColors.accent, size: 16),
              const SizedBox(width: 2),
              Text('${entry.xp}',
                  style: AppTextStyles.body1
                      .copyWith(fontWeight: FontWeight.w700)),
            ],
          ),
        ],
      ),
    );
  }
}

class _SocialTile extends StatelessWidget {
  const _SocialTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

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
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: AppRadius.rSm,
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.body1),
                  Text(subtitle, style: AppTextStyles.body2),
                ],
              ),
            ),
            const Icon(Icons.open_in_new_rounded,
                size: 18, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}
