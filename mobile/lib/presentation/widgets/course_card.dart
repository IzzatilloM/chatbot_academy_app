import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/badge_widget.dart';
import '../../data/models/course_model.dart';

/// Catalogue card showing a course thumbnail, category, title, difficulty and
/// rating. Wrapped in a [Hero] so the thumbnail flies into the detail page.
class CourseCard extends StatelessWidget {
  const CourseCard({
    super.key,
    required this.course,
    this.onTap,
    this.width = 260,
  });

  final CourseModel course;
  final VoidCallback? onTap;
  final double width;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.rLg,
          border: Border.all(color: AppColors.border, width: 0.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Thumbnail(course: course),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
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
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    course.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.h3,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded,
                          color: AppColors.warning, size: 16),
                      const SizedBox(width: 3),
                      Text(course.averageRating.toStringAsFixed(1),
                          style: AppTextStyles.body2
                              .copyWith(color: AppColors.textPrimary)),
                      const SizedBox(width: AppSpacing.sm),
                      const Icon(Icons.play_circle_outline,
                          color: AppColors.textSecondary, size: 15),
                      const SizedBox(width: 3),
                      Text('${course.lessonsCount} dars',
                          style: AppTextStyles.body2),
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

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.course});

  final CourseModel course;

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: 'course-${course.id}',
      child: Stack(
        children: [
          SizedBox(
            height: 130,
            width: double.infinity,
            child: (course.thumbnail != null && course.thumbnail!.isNotEmpty)
                ? CachedNetworkImage(
                    imageUrl: course.thumbnail!,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => _GradientPlaceholder(course: course),
                    errorWidget: (_, __, ___) =>
                        _GradientPlaceholder(course: course),
                  )
                : _GradientPlaceholder(course: course),
          ),
          Positioned(
            top: AppSpacing.sm,
            left: AppSpacing.sm,
            child: BadgeWidget(
              course.difficultyLabel,
              color: AppColors.difficulty(course.difficulty),
              size: BadgeSize.small,
            ),
          ),
          Positioned(
            top: AppSpacing.sm,
            right: AppSpacing.sm,
            child: BadgeWidget(
              course.isFree ? 'BEPUL' : '${(course.price / 1000).round()}K',
              color: course.isFree ? AppColors.accent : AppColors.secondary,
              size: BadgeSize.small,
              filled: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _GradientPlaceholder extends StatelessWidget {
  const _GradientPlaceholder({required this.course});

  final CourseModel course;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.heroGradient),
      alignment: Alignment.center,
      child: Icon(
        Icons.smart_toy_outlined,
        size: 46,
        color: AppColors.primaryLight.withValues(alpha: 0.6),
      ),
    );
  }
}
