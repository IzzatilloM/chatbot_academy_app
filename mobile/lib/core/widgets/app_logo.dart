import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_styles.dart';

/// The ChatBot Academy brand mark: a gradient rounded square with a robot
/// glyph, optionally followed by the wordmark.
class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.size = 64,
    this.showWordmark = true,
    this.glow = true,
  });

  final double size;
  final bool showWordmark;
  final bool glow;

  @override
  Widget build(BuildContext context) {
    final mark = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: glow
            ? [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.45),
                  blurRadius: 28,
                  offset: const Offset(0, 10),
                ),
              ]
            : null,
      ),
      child: Icon(Icons.smart_toy_rounded, color: Colors.white, size: size * 0.55),
    );

    if (!showWordmark) return mark;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        const SizedBox(height: AppSpacing.md),
        ShaderMask(
          shaderCallback: (b) => AppColors.primaryGradient.createShader(b),
          child: Text(
            'ChatBot Academy',
            style: AppTextStyles.h1.copyWith(color: Colors.white),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          "Sun'iy intellektni o'rgan",
          style: AppTextStyles.body2,
        ),
      ],
    );
  }
}
