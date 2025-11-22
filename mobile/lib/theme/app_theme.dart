import 'package:flutter/material.dart';
import 'colors.dart';
import 'spacing.dart';
import 'typography.dart';
import 'radius.dart';

/// Main app theme following token-based design system
/// Combines all design tokens into a cohesive Flutter theme
class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary500,
        onPrimary: AppColors.neutral0,
        secondary: AppColors.primary700,
        error: AppColors.error500,
        onError: AppColors.neutral0,
        surface: AppColors.neutral0,
        onSurface: AppColors.neutral800,
      ),
      scaffoldBackgroundColor: AppColors.neutral0,

      // AppBar Theme
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.neutral0,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.neutral800),
        titleTextStyle: AppTypography.h4(),
        centerTitle: false,
      ),

      // Text Theme
      textTheme: TextTheme(
        displayLarge: AppTypography.h1(),
        displayMedium: AppTypography.h1(fontWeight: AppTypography.semiBold),
        displaySmall: AppTypography.h4(),
        headlineMedium: AppTypography.h4(),
        headlineSmall: AppTypography.h4(fontWeight: AppTypography.medium),
        titleLarge: AppTypography.body(fontWeight: AppTypography.semiBold),
        titleMedium: AppTypography.body(fontWeight: AppTypography.medium),
        bodyLarge: AppTypography.body(),
        bodyMedium: AppTypography.body(),
        bodySmall: AppTypography.caption(),
        labelLarge: AppTypography.button(),
        labelMedium: AppTypography.button(fontWeight: AppTypography.regular),
        labelSmall: AppTypography.caption(),
      ),

      // Button Themes
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary500,
          foregroundColor: AppColors.neutral0,
          padding: AppSpacing.symmetric(
            horizontal: AppSpacing.spacing5,
            vertical: AppSpacing.spacing3,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.all(AppRadius.medium),
          ),
          elevation: 0,
          textStyle: AppTypography.button(),
          minimumSize: const Size(88, 44), // Minimum touch target
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary500,
          padding: AppSpacing.symmetric(
            horizontal: AppSpacing.spacing4,
            vertical: AppSpacing.spacing2,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.all(AppRadius.medium),
          ),
          textStyle: AppTypography.button(color: AppColors.primary500),
          minimumSize: const Size(88, 44),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary500,
          side: const BorderSide(color: AppColors.primary500, width: 1),
          padding: AppSpacing.symmetric(
            horizontal: AppSpacing.spacing5,
            vertical: AppSpacing.spacing3,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.all(AppRadius.medium),
          ),
          textStyle: AppTypography.button(color: AppColors.primary500),
          minimumSize: const Size(88, 44),
        ),
      ),

      // Input Decoration Theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.neutral0,
        border: OutlineInputBorder(
          borderRadius: AppRadius.all(AppRadius.medium),
          borderSide: const BorderSide(color: AppColors.neutral200, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.all(AppRadius.medium),
          borderSide: const BorderSide(color: AppColors.neutral200, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.all(AppRadius.medium),
          borderSide: const BorderSide(color: AppColors.primary500, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.all(AppRadius.medium),
          borderSide: const BorderSide(color: AppColors.error500, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadius.all(AppRadius.medium),
          borderSide: const BorderSide(color: AppColors.error500, width: 2),
        ),
        contentPadding: AppSpacing.all(AppSpacing.spacing4),
        hintStyle: AppTypography.input(color: AppColors.neutral500),
      ),

      // Card Theme
      cardTheme: CardThemeData(
        color: AppColors.neutral0,
        elevation: 0,
        shadowColor: Colors.black.withValues(alpha: 0.12),
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.all(AppRadius.large),
        ),
        margin: AppSpacing.all(AppSpacing.spacing4),
      ),

      // Chip Theme
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.neutral100,
        selectedColor: AppColors.primary500,
        labelStyle: AppTypography.caption(),
        padding: AppSpacing.symmetric(
          horizontal: AppSpacing.spacing2,
          vertical: AppSpacing.spacing1,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.all(AppRadius.full),
        ),
      ),

      // Divider Theme
      dividerTheme: const DividerThemeData(
        color: AppColors.neutral200,
        thickness: 1,
        space: 1,
      ),
    );
  }

  static ThemeData get darkTheme {
    // Dark theme implementation (can be added later)
    // For now, return light theme
    return lightTheme;
  }
}
