import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';

/// Skeleton placeholder shown while courses load, matching [CourseCard]'s
/// shape so the layout doesn't jump when real data arrives.
class CourseCardShimmer extends StatelessWidget {
  const CourseCardShimmer({super.key, this.width = 260});

  final double width;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.surface,
      highlightColor: AppColors.surfaceVariant,
      child: Container(
        width: width,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.rLg,
          border: Border.all(color: AppColors.border, width: 0.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 130,
              decoration: const BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(AppRadius.lg),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _bar(width * 0.4, 10),
                  const SizedBox(height: AppSpacing.sm),
                  _bar(width * 0.85, 14),
                  const SizedBox(height: AppSpacing.xs),
                  _bar(width * 0.6, 14),
                  const SizedBox(height: AppSpacing.md),
                  _bar(width * 0.5, 10),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bar(double w, double h) => Container(
        width: w,
        height: h,
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(4),
        ),
      );
}
