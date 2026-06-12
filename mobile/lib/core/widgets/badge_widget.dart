import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';

enum BadgeSize { small, medium, large }

/// Small pill label with a semantic colour. The fill is a low-opacity tint of
/// [color] with matching text/icon, e.g. difficulty tags or "FREE" markers.
class BadgeWidget extends StatelessWidget {
  const BadgeWidget(
    this.label, {
    super.key,
    this.color = AppColors.primary,
    this.icon,
    this.size = BadgeSize.medium,
    this.filled = false,
  });

  final String label;
  final Color color;
  final IconData? icon;
  final BadgeSize size;
  final bool filled;

  double get _fontSize => switch (size) {
        BadgeSize.small => 9,
        BadgeSize.medium => 11,
        BadgeSize.large => 13,
      };

  EdgeInsets get _padding => switch (size) {
        BadgeSize.small =>
          const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        BadgeSize.medium =>
          const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        BadgeSize.large =>
          const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      };

  @override
  Widget build(BuildContext context) {
    final fg = filled ? Colors.white : color;
    return Container(
      padding: _padding,
      decoration: BoxDecoration(
        color: filled ? color : color.withValues(alpha: 0.15),
        borderRadius: AppRadius.rFull,
        border: Border.all(color: color.withValues(alpha: 0.4), width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: _fontSize + 2, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontSize: _fontSize,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}
