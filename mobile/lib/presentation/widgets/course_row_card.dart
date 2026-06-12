import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/badge_widget.dart';
import '../../data/models/course_model.dart';

/// Wide horizontal course card for vertical lists (catalogue, search results):
/// thumbnail on the left, metadata on the right. Optionally shows a progress
/// bar (used in the Progress tab via [progress]).
class CourseRowCard extends StatelessWidget {
  const CourseRowCard({
    super.key,
    required this.course,
    this.onTap,
    this.progress,
    this.trailing,
  });

  final CourseModel course;
  final VoidCallback? onTap;
  final double? progress; // 0..1, optional
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.rLg,
          border: Border.all(color: AppColors.border, width: 0.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Thumb(course: course),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      course.categoryName.toUpperCase(),
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.primaryLight,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      course.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.h3,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.person_outline_rounded,
                            size: 13, color: AppColors.textSecondary),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            course.instructorName.isEmpty
                                ? "O'qituvchi"
                                : course.instructorName,
                            style: AppTextStyles.body2,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded,
                            color: AppColors.warning, size: 15),
                        const SizedBox(width: 2),
                        Text(course.averageRating.toStringAsFixed(1),
                            style: AppTextStyles.body2
                                .copyWith(color: AppColors.textPrimary)),
                        const SizedBox(width: AppSpacing.sm),
                        const Icon(Icons.play_circle_outline,
                            size: 14, color: AppColors.textSecondary),
                        const SizedBox(width: 3),
                        Text('${course.lessonsCount} dars',
                            style: AppTextStyles.body2),
                        const Spacer(),
                        trailing ??
                            Text(
                              course.priceLabel,
                              style: AppTextStyles.body1.copyWith(
                                color: course.isFree
                                    ? AppColors.accent
                                    : AppColors.secondary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                      ],
                    ),
                    if (progress != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 6,
                          backgroundColor: AppColors.surfaceVariant,
                          valueColor: const AlwaysStoppedAnimation(
                              AppColors.accent),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({required this.course});
  final CourseModel course;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: AppRadius.rMd,
      child: Stack(
        children: [
          SizedBox(
            width: 104,
            height: 104,
            child: (course.thumbnail != null && course.thumbnail!.isNotEmpty)
                ? CachedNetworkImage(
                    imageUrl: course.thumbnail!,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => const _Placeholder(),
                    errorWidget: (_, __, ___) => const _Placeholder(),
                  )
                : const _Placeholder(),
          ),
          Positioned(
            top: 6,
            left: 6,
            child: BadgeWidget(
              course.difficultyLabel,
              color: AppColors.difficulty(course.difficulty),
              size: BadgeSize.small,
            ),
          ),
        ],
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder();
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.heroGradient),
      alignment: Alignment.center,
      child: Icon(Icons.smart_toy_outlined,
          size: 34, color: AppColors.primaryLight.withValues(alpha: 0.7)),
    );
  }
}
