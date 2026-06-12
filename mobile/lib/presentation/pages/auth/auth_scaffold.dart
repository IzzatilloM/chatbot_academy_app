import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';

/// Shared shell for the auth screens: slowly breathing aurora glows behind a
/// centred frosted-glass panel. Keeps login/register visually identical and
/// properly centred on any width (phone, tablet, desktop, web).
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 480;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _AuroraBackground(),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(isWide ? AppSpacing.lg : AppSpacing.md),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 430),
                  child: _GlassPanel(
                    padding: EdgeInsets.symmetric(
                      horizontal: isWide ? AppSpacing.xl : AppSpacing.lg,
                      vertical: AppSpacing.xl,
                    ),
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Frosted-glass card: backdrop blur + faint white gradient + hairline border.
class _GlassPanel extends StatelessWidget {
  const _GlassPanel({required this.child, required this.padding});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: AppColors.glassBorder),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white.withValues(alpha: 0.07),
                Colors.white.withValues(alpha: 0.02),
              ],
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Three soft radial glows that drift in and out, offset from each other so
/// the background never feels static but stays calm enough to read over.
class _AuroraBackground extends StatelessWidget {
  const _AuroraBackground();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        _glow(
          alignment: const Alignment(-1.3, -1.1),
          color: AppColors.primary,
          size: 460,
        ),
        _glow(
          alignment: const Alignment(1.4, -0.3),
          color: AppColors.secondary,
          size: 380,
          delay: 900,
        ),
        _glow(
          alignment: const Alignment(-0.5, 1.3),
          color: const Color(0xFF38F9D7),
          size: 420,
          delay: 1800,
          alpha: 0.12,
        ),
      ],
    );
  }

  Widget _glow({
    required Alignment alignment,
    required Color color,
    required double size,
    int delay = 0,
    double alpha = 0.22,
  }) {
    return Align(
      alignment: alignment,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withValues(alpha: alpha),
              color.withValues(alpha: 0),
            ],
          ),
        ),
      )
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .scale(
            begin: const Offset(0.8, 0.8),
            end: const Offset(1.2, 1.2),
            duration: 7.seconds,
            delay: delay.ms,
            curve: Curves.easeInOut,
          ),
    );
  }
}

/// "─── yoki ───" separator between the primary and demo actions.
class OrDivider extends StatelessWidget {
  const OrDivider({super.key, this.label = 'yoki'});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: AppColors.border, height: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Text(
            label,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
        ),
        const Expanded(child: Divider(color: AppColors.border, height: 1)),
      ],
    );
  }
}

/// Circular glass back button used instead of an AppBar on auth pages.
class GlassBackButton extends StatelessWidget {
  const GlassBackButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.06),
          border: Border.all(color: AppColors.glassBorder),
        ),
        child: const Icon(
          Icons.arrow_back_rounded,
          color: AppColors.textPrimary,
          size: 20,
        ),
      ),
    );
  }
}
