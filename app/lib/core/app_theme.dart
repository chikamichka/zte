import 'package:flutter/material.dart';

/// Single source of truth for every design token used across the app.
/// Palette: ZTE Cyan (#00AEEF) as primary accent,
/// OneClick-style deep navy surfaces, with supporting semantic colours.
abstract final class AppColors {
  // ── ZTE Brand ─────────────────────────────────────────────────────────────
  static const cyan       = Color(0xFF00AEEF); // ZTE primary
  static const cyanLight  = Color(0xFF33BFFF); // hover / lighter tint
  static const cyanDark   = Color(0xFF0077B6); // pressed / gradient end
  static const cyanGlow   = Color(0x2900AEEF); // 16 % opacity for glows

  // ── Semantic ──────────────────────────────────────────────────────────────
  static const green      = Color(0xFF10B981); // confirmed
  static const greenBg    = Color(0x1A10B981); // 10 % fill
  static const amber      = Color(0xFFF59E0B); // pending
  static const amberBg    = Color(0x1AF59E0B);
  static const red        = Color(0xFFEF4444); // rejected
  static const redBg      = Color(0x1AEF4444);

  // ── Dark surfaces  (OneClick-style deep navy) ─────────────────────────────
  static const darkBg     = Color(0xFF0D1117); // page background
  static const darkSurface= Color(0xFF161B22); // card / sheet surface
  static const darkSurface2= Color(0xFF1C2333); // elevated card / input
  static const darkBorder = Color(0xFF30363D); // subtle borders
  static const darkSub    = Color(0xFF8B949E); // secondary text

  // ── Light surfaces ────────────────────────────────────────────────────────
  static const lightBg    = Color(0xFFF0F4F8);
  static const lightCard  = Colors.white;
  static const lightSurface2= Color(0xFFF6F8FA);
  static const lightBorder= Color(0xFFE1E4E8);
  static const lightFg    = Color(0xFF0D1117);
  static const lightSub   = Color(0xFF6E7781);
}

abstract final class AppRadius {
  static const xs  = Radius.circular(8);
  static const sm  = Radius.circular(12);
  static const md  = Radius.circular(16);
  static const lg  = Radius.circular(20);
  static const xl  = Radius.circular(24);
  static const xxl = Radius.circular(32);

  static const bxs  = BorderRadius.all(xs);
  static const bsm  = BorderRadius.all(sm);
  static const bmd  = BorderRadius.all(md);
  static const blg  = BorderRadius.all(lg);
  static const bxl  = BorderRadius.all(xl);
  static const bxxl = BorderRadius.all(xxl);
}

/// Convenience accessor — call [AppTheme.of(context)] anywhere.
class AppTheme {
  final bool isDark;
  const AppTheme._(this.isDark);

  factory AppTheme.of(BuildContext context) =>
      AppTheme._(Theme.of(context).brightness == Brightness.dark);

  // Core surfaces
  Color get bg       => isDark ? AppColors.darkBg      : AppColors.lightBg;
  Color get surface  => isDark ? AppColors.darkSurface  : AppColors.lightCard;
  Color get surface2 => isDark ? AppColors.darkSurface2 : AppColors.lightSurface2;

  // Aliases kept for back-compat with existing widget refs
  Color get card     => surface;

  // Text
  Color get fg       => isDark ? Colors.white           : AppColors.lightFg;
  Color get sub      => isDark ? AppColors.darkSub      : AppColors.lightSub;

  // Borders & inputs
  Color get borderColor => isDark ? AppColors.darkBorder : AppColors.lightBorder;
  Color get inputFill   => surface2;

  // Card shadow — only visible in light mode
  BoxShadow get cardShadow => BoxShadow(
        color: Colors.black.withOpacity(isDark ? 0.0 : 0.06),
        blurRadius: 16,
        offset: const Offset(0, 4),
      );

  // Cyan glow used on the hero card
  BoxShadow get glowShadow => BoxShadow(
        color: AppColors.cyan.withOpacity(isDark ? 0.28 : 0.22),
        blurRadius: 28,
        offset: const Offset(0, 10),
      );
}

/// Status colour / icon / background — shared across tiles, detail, badges.
abstract final class StatusStyle {
  static Color color(String status) => switch (status) {
        'confirmed' => AppColors.green,
        'pending'   => AppColors.amber,
        'rejected'  => AppColors.red,
        _           => AppColors.cyan,
      };

  static Color bgColor(String status) => switch (status) {
        'confirmed' => AppColors.greenBg,
        'pending'   => AppColors.amberBg,
        'rejected'  => AppColors.redBg,
        _           => AppColors.cyanGlow,
      };

  static IconData icon(String status) => switch (status) {
        'confirmed' => Icons.check_circle_rounded,
        'pending'   => Icons.schedule_rounded,
        'rejected'  => Icons.cancel_rounded,
        _           => Icons.help_outline_rounded,
      };
}

/// Global [ThemeData] factory — pass into [MaterialApp.theme] /
/// [MaterialApp.darkTheme].
abstract final class AppThemeData {
  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark()  => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final bg     = isDark ? AppColors.darkBg      : AppColors.lightBg;
    final card   = isDark ? AppColors.darkSurface  : AppColors.lightCard;
    final fg     = isDark ? Colors.white           : AppColors.lightFg;
    final sub    = isDark ? AppColors.darkSub      : AppColors.lightSub;
    final border = isDark ? AppColors.darkBorder   : AppColors.lightBorder;

    return ThemeData(
      brightness: brightness,
      scaffoldBackgroundColor: bg,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: AppColors.cyan,
        onPrimary: Colors.white,
        secondary: AppColors.cyanDark,
        onSecondary: Colors.white,
        surface: card,
        onSurface: fg,
        error: AppColors.red,
        onError: Colors.white,
      ),
      useMaterial3: true,

      // ── NavigationBar ─────────────────────────────────────────────────────
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: card,
        indicatorColor: AppColors.cyanGlow,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected ? AppColors.cyan : sub,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? AppColors.cyan : sub,
            size: 22,
          );
        }),
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        // Top hairline border
        overlayColor: WidgetStateProperty.all(Colors.transparent),
      ),

      // ── Cards ─────────────────────────────────────────────────────────────
        cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.bmd,
          side: BorderSide(color: border, width: 0.8),
        ),
        margin: EdgeInsets.zero,
      ),

      // ── Inputs ────────────────────────────────────────────────────────────
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? AppColors.darkSurface2 : AppColors.lightSurface2,
        border: OutlineInputBorder(
          borderRadius: AppRadius.bsm,
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.bsm,
          borderSide: BorderSide(color: border, width: 0.8),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.bsm,
          borderSide: const BorderSide(color: AppColors.cyan, width: 1.5),
        ),
        hintStyle: TextStyle(color: sub, fontSize: 14),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),

      // ── FAB ───────────────────────────────────────────────────────────────
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.cyan,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.bmd,
        ),
      ),

      // ── Chips ─────────────────────────────────────────────────────────────
      chipTheme: ChipThemeData(
        backgroundColor: card,
        selectedColor: AppColors.cyanGlow,
        labelStyle: TextStyle(fontSize: 12, color: fg),
        side: BorderSide(color: border, width: 0.8),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      ),

      // ── Divider ───────────────────────────────────────────────────────────
      dividerTheme: DividerThemeData(
        color: border,
        thickness: 0.8,
        space: 0,
      ),

      // ── Text ──────────────────────────────────────────────────────────────
      textTheme: TextTheme(
        displayLarge:  TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: fg, letterSpacing: -1),
        titleLarge:    TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: fg, letterSpacing: -0.3),
        titleMedium:   TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: fg),
        bodyLarge:     TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: fg),
        bodyMedium:    TextStyle(fontSize: 13, fontWeight: FontWeight.w400, color: sub),
        labelSmall:    TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: sub, letterSpacing: 0.4),
      ),
    );
  }
}