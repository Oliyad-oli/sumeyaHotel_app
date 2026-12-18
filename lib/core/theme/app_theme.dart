import 'package:flutter/material.dart';
import 'package:sumeya_hotel_app/core/constants/app_colors.dart';
import 'package:sumeya_hotel_app/core/constants/app_spacing.dart';
import 'package:sumeya_hotel_app/core/theme/app_typography.dart';

/// Material Design 3 theme configuration aligned with Sumeya Hotel's web design system.
class AppTheme {
  AppTheme._();

  static ThemeData light() {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.emerald,
      onPrimary: AppColors.white,
      primaryContainer: AppColors.emeraldSoft,
      onPrimaryContainer: AppColors.emeraldDeep,
      secondary: AppColors.gold,
      onSecondary: AppColors.white,
      secondaryContainer: AppColors.goldPale,
      onSecondaryContainer: AppColors.emeraldDeep,
      tertiary: AppColors.crimson,
      onTertiary: AppColors.white,
      error: AppColors.error,
      onError: AppColors.white,
      surface: AppColors.white,
      onSurface: AppColors.slate,
      surfaceContainerHighest: AppColors.sand,
      onSurfaceVariant: AppColors.slateMuted,
      outline: AppColors.border,
      outlineVariant: AppColors.borderWarm,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.ivory,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.emerald,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        titleTextStyle: AppTypography.titleLarge(),
      ),
      cardTheme: CardThemeData(
        color: AppColors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          side: const BorderSide(color: AppColors.borderWarm),
        ),
        margin: EdgeInsets.zero,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.gold,
          foregroundColor: AppColors.white,
          elevation: 0,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
          textStyle: AppTypography.labelLarge(),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.emerald,
          side: const BorderSide(color: AppColors.border),
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
          textStyle: AppTypography.labelLarge(color: AppColors.emerald),
        ),
      ),
      textTheme: TextTheme(
        displayLarge: AppTypography.displayLarge(),
        headlineLarge: AppTypography.headlineLarge(),
        headlineMedium: AppTypography.headlineMedium(),
        titleLarge: AppTypography.titleLarge(),
        titleMedium: AppTypography.titleMedium(),
        bodyLarge: AppTypography.bodyLarge(),
        bodyMedium: AppTypography.bodyMedium(),
        labelLarge: AppTypography.labelLarge(),
        labelSmall: AppTypography.labelSmall(),
      ),
    );
  }

  static ThemeData dark() {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.gold,
      onPrimary: AppColors.emeraldDeep,
      primaryContainer: AppColors.emeraldDeep,
      onPrimaryContainer: AppColors.goldLight,
      secondary: AppColors.goldLight,
      onSecondary: AppColors.emeraldDeep,
      secondaryContainer: Color(0xFF1A3A3B),
      onSecondaryContainer: AppColors.goldPale,
      tertiary: AppColors.crimson,
      onTertiary: AppColors.white,
      error: Color(0xFFF87171),
      onError: AppColors.white,
      surface: Color(0xFF132B2C),
      onSurface: Color(0xFFF3EFE7),
      surfaceContainerHighest: Color(0xFF1A3637),
      onSurfaceVariant: Color(0xFFD6D0C4),
      outline: Color(0xFF355556),
      outlineVariant: Color(0xFF2A4546),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: const Color(0xFF0C1F20),
      appBarTheme: AppBarTheme(
        backgroundColor: const Color(0xFF132B2C),
        foregroundColor: AppColors.goldLight,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        titleTextStyle: AppTypography.titleLarge(color: AppColors.ivory),
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFF132B2C),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          side: const BorderSide(color: Color(0xFF2A4546)),
        ),
        margin: EdgeInsets.zero,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.gold,
          foregroundColor: AppColors.emeraldDeep,
          elevation: 0,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
          textStyle: AppTypography.labelLarge(color: AppColors.emeraldDeep),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.goldLight,
          side: const BorderSide(color: Color(0xFF55706F)),
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
          textStyle: AppTypography.labelLarge(color: AppColors.goldLight),
        ),
      ),
      textTheme: TextTheme(
        displayLarge: AppTypography.displayLarge(color: AppColors.ivory),
        headlineLarge: AppTypography.headlineLarge(color: AppColors.ivory),
        headlineMedium: AppTypography.headlineMedium(color: AppColors.ivory),
        titleLarge: AppTypography.titleLarge(color: AppColors.ivory),
        titleMedium: AppTypography.titleMedium(color: AppColors.ivory),
        bodyLarge: AppTypography.bodyLarge(color: const Color(0xFFD6D0C4)),
        bodyMedium: AppTypography.bodyMedium(color: const Color(0xFFD6D0C4)),
        labelLarge: AppTypography.labelLarge(color: AppColors.goldLight),
        labelSmall: AppTypography.labelSmall(color: const Color(0xFFD6D0C4)),
      ),
      dividerColor: const Color(0xFF2A4546),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF173233),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
      ),
    );
  }
}

