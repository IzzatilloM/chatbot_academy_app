import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';

/// Hero "glassmorphism" card: a gradient base, a soft blurred light blob and
/// a frosted border. Used for the home "Continue watching" hero and other
/// featured surfaces. Compose any [child] (badges, progress bars, buttons)
/// on top.
class GradientCard extends StatelessWidget {
  const GradientCard({
    super.key,
    required this.child,
    this.gradient = AppColors.heroGradient,
    this.height,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.onTap,
  });

  final Widget child;
  final Gradient gradient;
  final double? height;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: AppRadius.rXl,
        child: Container(
          height: height,
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: AppRadius.rXl,
            border: Border.all(color: AppColors.glassBorder),
          ),
          child: Stack(
            children: [
              // Decorative blurred highlight in the top-right corner.
              Positioned(
                top: -40,
                right: -30,
                child: _blurBlob(AppColors.primary.withValues(alpha: 0.45)),
              ),
              Positioned(
                bottom: -50,
                left: -40,
                child: _blurBlob(AppColors.secondary.withValues(alpha: 0.30)),
              ),
              // Frosted glass overlay so text stays legible over the blobs.
              Positioned.fill(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                  child: const SizedBox.shrink(),
                ),
              ),
              Padding(padding: padding, child: child),
            ],
          ),
        ),
      ),
    );
  }

  Widget _blurBlob(Color color) => Container(
        width: 160,
        height: 160,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          boxShadow: [BoxShadow(color: color, blurRadius: 60, spreadRadius: 30)],
        ),
      );
}
