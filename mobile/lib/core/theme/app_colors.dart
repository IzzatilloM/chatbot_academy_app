import 'package:flutter/material.dart';

/// ChatBot Academy colour system.
///
/// Single source of truth for every colour and gradient in the app. Values
/// match the product design spec exactly — do not hard-code colours elsewhere.
abstract final class AppColors {
  // ── Surfaces & background ──────────────────────────────
  static const Color background = Color(0xFF0D0D1A); // app background
  static const Color surface = Color(0xFF1A1A2E); // cards
  static const Color surfaceVariant = Color(0xFF16213E); // secondary surface
  static const Color border = Color(0xFF2A2A4A); // hairline borders

  // ── Brand ──────────────────────────────────────────────
  static const Color primary = Color(0xFF6C63FF);
  static const Color primaryLight = Color(0xFF9D96FF);
  static const Color secondary = Color(0xFFFF6584); // accent pink
  static const Color accent = Color(0xFF43E97B); // success green

  // ── Text ───────────────────────────────────────────────
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF8888AA);
  static const Color textHint = Color(0xFF44446A);

  // ── Semantic ───────────────────────────────────────────
  static const Color success = Color(0xFF43E97B);
  static const Color warning = Color(0xFFFFB547);
  static const Color error = Color(0xFFFF5C5C);
  static const Color info = Color(0xFF4FC3F7);

  // ── Brand social colours ───────────────────────────────
  static const Color telegram = Color(0xFF229ED9);
  static const Color youtube = Color(0xFFFF0000);
  static const Color instagram = Color(0xFFE1306C);

  // ── Gradients ──────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF6C63FF), Color(0xFFFF6584)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroGradient = LinearGradient(
    colors: [Color(0xFF1A1040), Color(0xFF2A1060)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: [Color(0xFF43E97B), Color(0xFF38F9D7)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Glass fill used on translucent cards over the dark background.
  static const Color glassFill = Color(0x14FFFFFF); // white @ 8%
  static const Color glassBorder = Color(0x26FFFFFF); // white @ 15%

  /// Difficulty badge colour keyed by the backend's `difficulty` string.
  static Color difficulty(String value) => switch (value) {
        'beginner' => accent,
        'intermediate' => warning,
        'advanced' => secondary,
        _ => primary,
      };
}
