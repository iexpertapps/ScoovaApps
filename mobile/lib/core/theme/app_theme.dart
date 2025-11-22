import 'package:flutter/material.dart';
import '../../theme/colors.dart';
import '../../theme/typography.dart';
import '../../theme/spacing.dart';
import '../../theme/elevation.dart';
import '../../theme/radius.dart';

/// Complete app theme using design tokens
class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary500, // accentCoral500 from Design System v2.5
        secondary: AppColors.primary400, // accentCoral400 for pressed states
        error: AppColors.error500,
        surface: AppColors.surfacePrimary, // surfacePrimary from Design System v2.5
        onPrimary: AppColors.neutral0, // White text on coral
        onSecondary: AppColors.neutral0,
        onError: AppColors.neutral0,
        onSurface: AppColors.textPrimary, // textPrimary from Design System v2.5
      ),
      scaffoldBackgroundColor: AppColors.surfacePrimary,
      
      // AppBar Theme
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.surfacePrimary,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        titleTextStyle: AppTypography.h4(color: AppColors.textPrimary),
      ),
      
      // Text Theme
      textTheme: TextTheme(
        displayLarge: AppTypography.h1(),
        displayMedium: AppTypography.h1(fontWeight: FontWeight.w600),
        displaySmall: AppTypography.h4(),
        headlineMedium: AppTypography.h4(),
        headlineSmall: AppTypography.h4(fontWeight: FontWeight.w500),
        titleLarge: AppTypography.body(fontWeight: FontWeight.w600),
        titleMedium: AppTypography.body(fontWeight: FontWeight.w500),
        bodyLarge: AppTypography.body(),
        bodyMedium: AppTypography.body(),
        bodySmall: AppTypography.caption(),
        labelLarge: AppTypography.button(),
        labelMedium: AppTypography.caption(),
        labelSmall: AppTypography.caption(),
      ),
      
      // Button Themes
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary500,
          foregroundColor: AppColors.neutral0,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.spacing4,
            vertical: AppSpacing.spacing3,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.medium),
          ),
          elevation: AppElevation.getMaterialElevation('elevation.1'),
        ),
      ),
      
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary500,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.spacing4,
            vertical: AppSpacing.spacing3,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.medium),
          ),
        ),
      ),
      
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary500,
          side: const BorderSide(color: AppColors.primary500),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.spacing4,
            vertical: AppSpacing.spacing3,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.medium),
          ),
        ),
      ),
      
      // Input Theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.neutral0,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
          borderSide: const BorderSide(color: AppColors.neutral200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
          borderSide: const BorderSide(color: AppColors.neutral200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
          borderSide: const BorderSide(color: AppColors.primary500, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
          borderSide: const BorderSide(color: AppColors.error500),
        ),
        contentPadding: const EdgeInsets.all(AppSpacing.spacing4),
        hintStyle: AppTypography.input(color: AppColors.neutral500),
      ),
      
      // Card Theme
      cardTheme: CardThemeData(
        elevation: AppElevation.getMaterialElevation('elevation.1'),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.large),
        ),
        margin: const EdgeInsets.all(AppSpacing.spacing2),
      ),
      
      // Chip Theme
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.neutral100,
        selectedColor: AppColors.primary500,
        labelStyle: AppTypography.caption(),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.spacing2,
          vertical: AppSpacing.spacing1,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.full),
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
    return ThemeData(
      useMaterial3: true,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary500Dark, // accentCoral500 (dark) from Design System v2.5
        secondary: AppColors.primary400Dark, // accentCoral400 (dark) for pressed states
        error: AppColors.error500,
        surface: AppColors.surfacePrimaryDark, // surfacePrimary (dark) from Design System v2.5
        onPrimary: AppColors.neutral0,
        onSecondary: AppColors.neutral0,
        onError: AppColors.neutral0,
        onSurface: AppColors.textPrimaryDark, // textPrimary (dark) from Design System v2.5
      ),
      scaffoldBackgroundColor: AppColors.surfacePrimaryDark,
      
      // AppBar Theme
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.surfacePrimaryDark,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimaryDark),
        titleTextStyle: TextStyle(
          color: AppColors.textPrimaryDark,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
      
      // Text Theme (using Design System v2.5 textPrimaryDark)
      textTheme: TextTheme(
        displayLarge: AppTypography.h1(color: AppColors.textPrimaryDark),
        displayMedium: AppTypography.h1(
          color: AppColors.textPrimaryDark,
          fontWeight: FontWeight.w600,
        ),
        displaySmall: AppTypography.h4(color: AppColors.textPrimaryDark),
        headlineMedium: AppTypography.h4(color: AppColors.textPrimaryDark),
        headlineSmall: AppTypography.h4(
          color: AppColors.textPrimaryDark,
          fontWeight: FontWeight.w500,
        ),
        titleLarge: AppTypography.body(
          color: AppColors.textPrimaryDark,
          fontWeight: FontWeight.w600,
        ),
        titleMedium: AppTypography.body(
          color: AppColors.textPrimaryDark,
          fontWeight: FontWeight.w500,
        ),
        bodyLarge: AppTypography.body(color: AppColors.textPrimaryDark),
        bodyMedium: AppTypography.body(color: AppColors.textPrimaryDark),
        bodySmall: AppTypography.caption(color: AppColors.neutral500),
        labelLarge: AppTypography.button(color: AppColors.textPrimaryDark),
        labelMedium: AppTypography.caption(color: AppColors.neutral500),
        labelSmall: AppTypography.caption(color: AppColors.neutral500),
      ),
      
      // Button Themes (using Design System v2.5 dark variants)
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary500Dark,
          foregroundColor: AppColors.neutral0,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.spacing4,
            vertical: AppSpacing.spacing3,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.medium),
          ),
          elevation: AppElevation.getMaterialElevation('elevation.1'),
        ),
      ),
      
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary500Dark,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.spacing4,
            vertical: AppSpacing.spacing3,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.medium),
          ),
        ),
      ),
      
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary500Dark,
          side: const BorderSide(color: AppColors.primary500Dark),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.spacing4,
            vertical: AppSpacing.spacing3,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.medium),
          ),
        ),
      ),
      
      // Input Theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfacePrimaryDark,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
          borderSide: const BorderSide(color: AppColors.neutral500),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
          borderSide: const BorderSide(color: AppColors.neutral500),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
          borderSide: const BorderSide(color: AppColors.primary500Dark, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
          borderSide: const BorderSide(color: AppColors.error500),
        ),
        contentPadding: const EdgeInsets.all(AppSpacing.spacing4),
        hintStyle: AppTypography.input(color: AppColors.neutral500),
      ),
      
      // Card Theme
      cardTheme: CardThemeData(
        elevation: AppElevation.getMaterialElevation('elevation.1'),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.large),
        ),
        margin: const EdgeInsets.all(AppSpacing.spacing2),
        color: AppColors.surfacePrimaryDark,
      ),
      
      // Chip Theme
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.neutral800,
        selectedColor: AppColors.primary500,
        labelStyle: AppTypography.caption(color: AppColors.neutral0),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.spacing2,
          vertical: AppSpacing.spacing1,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
      ),
      
      // Divider Theme
      dividerTheme: const DividerThemeData(
        color: AppColors.neutral500,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
