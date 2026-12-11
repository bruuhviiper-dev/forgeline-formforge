import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark()  => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary:          AppColors.accent,
      onPrimary:        AppColors.textOnAccent,
      primaryContainer: isDark ? AppColors.accentDark : const Color(0xFFCCFBF1),
      onPrimaryContainer: isDark ? AppColors.textOnAccent : AppColors.accentDark,
      secondary:        AppColors.accentLight,
      onSecondary:      AppColors.textOnAccent,
      secondaryContainer: isDark ? const Color(0xFF134E4A) : const Color(0xFFF0FDFA),
      onSecondaryContainer: isDark ? AppColors.textOnAccent : AppColors.accentDark,
      surface:          isDark ? AppColors.surfaceDark  : AppColors.surfaceLight,
      onSurface:        isDark ? Colors.white           : AppColors.textPrimary,
      surfaceContainerHighest: isDark ? AppColors.cardDark : AppColors.cardLight,
      onSurfaceVariant: AppColors.textSecondary,
      error:            AppColors.error,
      onError:          Colors.white,
      outline:          isDark ? const Color(0xFF475569) : AppColors.divider,
    );

    final base = GoogleFonts.interTextTheme();

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      textTheme: base.apply(
        bodyColor:    colorScheme.onSurface,
        displayColor: colorScheme.onSurface,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: GoogleFonts.inter(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: colorScheme.onSurface,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colorScheme.surface,
        indicatorColor: AppColors.accent.withValues(alpha: 0.15),
        labelTextStyle: WidgetStateProperty.all(
          GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w500),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: colorScheme.surfaceContainerHighest,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: AppColors.textOnAccent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.divider, thickness: 1),
    );
  }
}
