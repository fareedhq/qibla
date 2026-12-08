import 'package:flutter/material.dart';

/// Design tokens for Qibla. — Modern Editorial Minimalist / Islamic Contemporary.
class AppColors {
  AppColors._();

  // Light Mode
  static const Color lightBackground = Color(0xFFF8F9FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceSubtle = Color(0xFFF1F3F5);
  static const Color lightBorder = Color(0xFFE9ECEF);
  static const Color lightTextPrimary = Color(0xFF121417);
  static const Color lightTextSecondary = Color(0xFF5C6470);
  static const Color lightTextTertiary = Color(0xFF8B94A3);
  static const Color lightAccent = Color(0xFF10B981); // Emerald Sage
  static const Color lightAmber = Color(0xFFF59E0B); // Warm Amber

  // OLED Dark Mode
  static const Color darkBackground = Color(0xFF0A0C0E);
  static const Color darkSurface = Color(0xFF14181D);
  static const Color darkSurfaceSubtle = Color(0xFF1C2229);
  static const Color darkBorder = Color(0xFF232A33);
  static const Color darkTextPrimary = Color(0xFFF3F4F6);
  static const Color darkTextSecondary = Color(0xFF9CA3AF);
  static const Color darkTextTertiary = Color(0xFF6B7280);
  static const Color darkAccent = Color(0xFF34D399); // Emerald Glow
  static const Color darkAmber = Color(0xFFFBBF24);

  // Semantic
  static const Color danger = Color(0xFFEF4444);
  static const Color dangerDark = Color(0xFFF87171);

  /// Dynamic Sky Hero Card gradients keyed by current time-of-day phase.
  static List<Color> skyGradient(SkyPhase phase, {required bool isDark}) {
    switch (phase) {
      case SkyPhase.fajr:
        return isDark
            ? const [Color(0xFF132238), Color(0xFF1E3A5F), Color(0xFF1A4D4E)]
            : const [Color(0xFF1E3A5F), Color(0xFF2D5B7B), Color(0xFF3C7E7C)];
      case SkyPhase.day:
        return isDark
            ? const [Color(0xFF0F2922), Color(0xFF114232), Color(0xFF0E3A40)]
            : const [Color(0xFF0D6E52), Color(0xFF10B981), Color(0xFF14B8A6)];
      case SkyPhase.maghrib:
        return isDark
            ? const [Color(0xFF2C1B18), Color(0xFF5A2B1D), Color(0xFF7C3F19)]
            : const [Color(0xFF9A3412), Color(0xFFD97706), Color(0xFFF59E0B)];
      case SkyPhase.night:
        return isDark
            ? const [Color(0xFF0C1220), Color(0xFF141E33), Color(0xFF102A2E)]
            : const [Color(0xFF0F172A), Color(0xFF1E293B), Color(0xFF134E4A)];
    }
  }
}

enum SkyPhase { fajr, day, maghrib, night }

/// Custom ThemeExtension for semantic surfaces & borders.
@immutable
class QiblaThemeExtension extends ThemeExtension<QiblaThemeExtension> {
  const QiblaThemeExtension({
    required this.surfaceSubtle,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.accent,
    required this.amber,
    required this.glassFill,
    required this.glassBorder,
  });

  final Color surfaceSubtle;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color accent;
  final Color amber;
  final Color glassFill;
  final Color glassBorder;

  static const light = QiblaThemeExtension(
    surfaceSubtle: AppColors.lightSurfaceSubtle,
    border: AppColors.lightBorder,
    textPrimary: AppColors.lightTextPrimary,
    textSecondary: AppColors.lightTextSecondary,
    textTertiary: AppColors.lightTextTertiary,
    accent: AppColors.lightAccent,
    amber: AppColors.lightAmber,
    glassFill: Color(0xE6FFFFFF),
    glassBorder: Color(0xCCF1F3F5),
  );

  static const dark = QiblaThemeExtension(
    surfaceSubtle: AppColors.darkSurfaceSubtle,
    border: AppColors.darkBorder,
    textPrimary: AppColors.darkTextPrimary,
    textSecondary: AppColors.darkTextSecondary,
    textTertiary: AppColors.darkTextTertiary,
    accent: AppColors.darkAccent,
    amber: AppColors.darkAmber,
    glassFill: Color(0xD914181D),
    glassBorder: Color(0x992A333E),
  );

  @override
  QiblaThemeExtension copyWith({
    Color? surfaceSubtle,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? accent,
    Color? amber,
    Color? glassFill,
    Color? glassBorder,
  }) {
    return QiblaThemeExtension(
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      accent: accent ?? this.accent,
      amber: amber ?? this.amber,
      glassFill: glassFill ?? this.glassFill,
      glassBorder: glassBorder ?? this.glassBorder,
    );
  }

  @override
  QiblaThemeExtension lerp(ThemeExtension<QiblaThemeExtension>? other, double t) {
    if (other is! QiblaThemeExtension) return this;
    return QiblaThemeExtension(
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      border: Color.lerp(border, other.border, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textTertiary: Color.lerp(textTertiary, other.textTertiary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      amber: Color.lerp(amber, other.amber, t)!,
      glassFill: Color.lerp(glassFill, other.glassFill, t)!,
      glassBorder: Color.lerp(glassBorder, other.glassBorder, t)!,
    );
  }
}

extension QiblaThemeContext on BuildContext {
  QiblaThemeExtension get qiblaColors =>
      Theme.of(this).extension<QiblaThemeExtension>() ??
      (Theme.of(this).brightness == Brightness.dark
          ? QiblaThemeExtension.dark
          : QiblaThemeExtension.light);
}
