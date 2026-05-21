import 'package:flutter/material.dart';

/// Single source of truth for every design token used across the app.
/// Import this instead of scattering `Color(0xFF00AEEF)` everywhere.
abstract final class AppColors {
  // ── Brand ──────────────────────────────────────────────────────────────────
  static const cyan    = Color(0xFF00AEEF);
  static const cyanDark= Color(0xFF0077B6);

  // ── Semantic ───────────────────────────────────────────────────────────────
  static const green   = Color(0xFF22C55E);
  static const amber   = Color(0xFFF59E0B);
  static const red     = Colors.red;

  // ── Dark surfaces ──────────────────────────────────────────────────────────
  static const darkBg    = Color(0xFF111111);
  static const darkCard  = Color(0xFF1E1E1E);
  static const darkCard2 = Color(0xFF1A1A1A);

  // ── Light surfaces ─────────────────────────────────────────────────────────
  static const lightBg   = Color(0xFFF5F7FA);
  static const lightCard = Colors.white;
  static const lightFg   = Color(0xFF1A1A2E);
}

abstract final class AppRadius {
  static const xs  = Radius.circular(8);
  static const sm  = Radius.circular(12);
  static const md  = Radius.circular(16);
  static const lg  = Radius.circular(20);
  static const xl  = Radius.circular(24);
  static const xxl = Radius.circular(28);

  static const bsm  = BorderRadius.all(sm);
  static const bmd  = BorderRadius.all(md);
  static const blg  = BorderRadius.all(lg);
  static const bxl  = BorderRadius.all(xl);
  static const bxxl = BorderRadius.all(xxl);
}

/// Resolves the four most-used theme colours from the current [BuildContext].
class AppTheme {
  final bool isDark;
  const AppTheme._(this.isDark);

  factory AppTheme.of(BuildContext context) =>
      AppTheme._(Theme.of(context).brightness == Brightness.dark);

  Color get bg   => isDark ? AppColors.darkBg    : AppColors.lightBg;
  Color get card => isDark ? AppColors.darkCard   : AppColors.lightCard;
  Color get fg   => isDark ? Colors.white         : AppColors.lightFg;
  Color get sub  => Colors.grey[500]!;

  Color get inputFill   => isDark ? AppColors.darkCard2 : const Color(0xFFF9FAFB);
  Color get borderColor => isDark
      ? Colors.white.withOpacity(0.08)
      : Colors.black.withOpacity(0.08);

  BoxShadow get cardShadow => BoxShadow(
        color: Colors.black.withOpacity(isDark ? 0.0 : 0.05),
        blurRadius: 20,
      );
}

/// Status colour / icon helpers shared by tiles and detail screens.
abstract final class StatusStyle {
  static Color color(String status) => switch (status) {
        'confirmed' => AppColors.green,
        'pending'   => AppColors.amber,
        'rejected'  => AppColors.red,
        _           => AppColors.cyan,
      };

  static IconData icon(String status) => switch (status) {
        'confirmed' => Icons.check_circle_rounded,
        'pending'   => Icons.schedule_rounded,
        'rejected'  => Icons.cancel_rounded,
        _           => Icons.help_outline_rounded,
      };
}