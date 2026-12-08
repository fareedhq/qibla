import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../localization/app_language.dart';
import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static const double radiusMd = 20;
  static const double radiusLg = 24;

  static ThemeData light(AppLanguage language) =>
      _build(Brightness.light, language);

  static ThemeData dark(AppLanguage language) =>
      _build(Brightness.dark, language);

  static ThemeData _build(Brightness brightness, AppLanguage language) {
    final isDark = brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrimary =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final accent = isDark ? AppColors.darkAccent : AppColors.lightAccent;
    final amber = isDark ? AppColors.darkAmber : AppColors.lightAmber;

    final baseTextTheme = _textTheme(
      isArabic: language == AppLanguage.ar,
      primary: textPrimary,
      secondary: textSecondary,
    );

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: accent,
      onPrimary: isDark ? const Color(0xFF042016) : Colors.white,
      secondary: amber,
      onSecondary: Colors.black,
      error: isDark ? AppColors.dangerDark : AppColors.danger,
      onError: Colors.white,
      surface: surface,
      onSurface: textPrimary,
      outline: border,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: bg,
      canvasColor: bg,
      fontFamily: language == AppLanguage.ar ? 'Cairo' : null,
      textTheme: baseTextTheme,
      extensions: [
        isDark ? QiblaThemeExtension.dark : QiblaThemeExtension.light,
      ],
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        foregroundColor: textPrimary,
        titleTextStyle: baseTextTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: textPrimary,
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusLg),
          side: BorderSide(color: border, width: 1),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusLg),
          side: BorderSide(color: border, width: 1),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: border,
        thickness: 1,
        space: 1,
      ),
      splashFactory: InkSparkle.splashFactory,
    );
  }

  static TextTheme _textTheme({
    required bool isArabic,
    required Color primary,
    required Color secondary,
  }) {
    final base = TextTheme(
      displayLarge: TextStyle(
        fontSize: 40,
        fontWeight: FontWeight.w700,
        letterSpacing: isArabic ? 0 : -1.2,
        height: 1.15,
        color: primary,
      ),
      displayMedium: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        letterSpacing: isArabic ? 0 : -0.8,
        height: 1.2,
        color: primary,
      ),
      headlineMedium: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        letterSpacing: isArabic ? 0 : -0.5,
        height: 1.25,
        color: primary,
      ),
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: isArabic ? 0 : -0.3,
        color: primary,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        letterSpacing: isArabic ? 0 : -0.2,
        color: primary,
      ),
      bodyLarge: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        height: 1.5,
        color: primary,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: secondary,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: primary,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: isArabic ? 0 : 0.2,
        color: secondary,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        letterSpacing: isArabic ? 0 : 0.3,
        color: secondary,
      ),
    );

    if (isArabic) {
      return base.apply(fontFamily: 'Cairo');
    }

    return GoogleFonts.plusJakartaSansTextTheme(base);
  }

  /// Helper for tabular numeric typography (clocks, countdowns, compass degrees).
  static TextStyle tabular(TextStyle? style) {
    return (style ?? const TextStyle()).copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  /// Helper for Arabic script using bundled local Cairo font.
  static TextStyle arabicText({
    double fontSize = 26,
    FontWeight fontWeight = FontWeight.w700,
    Color? color,
    double height = 1.6,
  }) {
    return TextStyle(
      fontFamily: 'Cairo',
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
    );
  }
}
