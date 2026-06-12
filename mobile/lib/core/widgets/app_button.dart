import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_styles.dart';

enum AppButtonVariant { primary, outline, text }

/// Unified button with three variants, a built-in loading state and a
/// `scale(0.97)` press micro-interaction.
///
/// ```dart
/// AppButton('Davom etish', onPressed: () {});                 // primary
/// AppButton.outline('Bekor qilish', onPressed: () {});        // outline
/// AppButton.text('Parolni unutdingizmi?', onPressed: () {});  // text
/// ```
class AppButton extends StatefulWidget {
  const AppButton(
    this.label, {
    super.key,
    this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expand = true,
    this.variant = AppButtonVariant.primary,
  });

  const AppButton.outline(
    this.label, {
    super.key,
    this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expand = true,
  }) : variant = AppButtonVariant.outline;

  const AppButton.text(
    this.label, {
    super.key,
    this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expand = false,
  }) : variant = AppButtonVariant.text;

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool expand;
  final AppButtonVariant variant;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _pressed = false;

  bool get _enabled => widget.onPressed != null && !widget.isLoading;

  void _setPressed(bool value) {
    if (_enabled) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      onTap: _enabled ? widget.onPressed : null,
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1,
        duration: AppDurations.fast,
        curve: Curves.easeOut,
        child: AnimatedOpacity(
          opacity: _enabled ? 1 : 0.5,
          duration: AppDurations.fast,
          child: _buildByVariant(),
        ),
      ),
    );
  }

  Widget _buildByVariant() => switch (widget.variant) {
        AppButtonVariant.primary => _primary(),
        AppButtonVariant.outline => _outline(),
        AppButtonVariant.text => _text(),
      };

  // ── Primary: gradient fill, shimmer sweep while pressed ──
  Widget _primary() {
    final content = Container(
      height: 54,
      width: widget.expand ? double.infinity : null,
      padding: EdgeInsets.symmetric(
        horizontal: widget.expand ? 0 : AppSpacing.lg,
      ),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: AppRadius.rMd,
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: _label(),
    );

    if (_pressed && _enabled) {
      return Shimmer.fromColors(
        baseColor: Colors.white,
        highlightColor: AppColors.primaryLight,
        period: const Duration(milliseconds: 900),
        child: content,
      );
    }
    return content;
  }

  // ── Outline: border only, soft glow on press ────────────
  Widget _outline() {
    return Container(
      height: 54,
      width: widget.expand ? double.infinity : null,
      padding: EdgeInsets.symmetric(
        horizontal: widget.expand ? 0 : AppSpacing.lg,
      ),
      decoration: BoxDecoration(
        borderRadius: AppRadius.rMd,
        border: Border.all(
          color: _pressed ? AppColors.primary : AppColors.border,
          width: 1.5,
        ),
        boxShadow: _pressed
            ? [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.3),
                  blurRadius: 16,
                ),
              ]
            : null,
      ),
      alignment: Alignment.center,
      child: _label(color: AppColors.textPrimary),
    );
  }

  // ── Text: no chrome, underline while pressed ────────────
  Widget _text() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      child: _label(
        color: AppColors.primaryLight,
        decoration: _pressed ? TextDecoration.underline : null,
      ),
    );
  }

  Widget _label({Color? color, TextDecoration? decoration}) {
    if (widget.isLoading) {
      return SizedBox(
        height: 22,
        width: 22,
        child: CircularProgressIndicator(
          strokeWidth: 2.4,
          valueColor: AlwaysStoppedAnimation(color ?? Colors.white),
        ),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.icon != null) ...[
          Icon(widget.icon, size: 18, color: color ?? Colors.white),
          const SizedBox(width: AppSpacing.sm),
        ],
        Text(
          widget.label,
          style: AppTextStyles.button.copyWith(
            color: color ?? Colors.white,
            decoration: decoration,
            decorationColor: color ?? AppColors.primaryLight,
          ),
        ),
      ],
    );
  }
}
