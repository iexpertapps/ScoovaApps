import 'package:flutter/material.dart';
import '../../theme/colors.dart';
import '../../theme/typography.dart';
import '../../theme/spacing.dart';
import '../../theme/elevation.dart';
import '../../theme/radius.dart';
import '../../features/app_config/domain/entities/app_config.dart';
import '../config/react_config_resolver.dart';

/// Dynamic theme provider that uses ReAct Config Resolver
/// Merges AppConfig API values with Design System v2.5 fallbacks
/// Never breaks UI - always produces a fully resolved, stable config
class DynamicTheme {
  DynamicTheme._();

  /// Create light theme using ReAct Config Resolver
  /// API values override MD design system when available
  static ThemeData createLightTheme(AppConfig? config) {
    // PERCEPTION: Resolve config using ReAct pattern
    final resolved = ReActConfigResolver.resolve(config);
    final colors = resolved.colors;

    // Get colors from resolved config (API + MD merge)
    final primary = colors.getPrimary(isDark: false);
    final secondary = colors.getSecondary(isDark: false);
    final error = colors.getError(isDark: false);
    final background = colors.getBackground(isDark: false);
    final surface = colors.getSurface(isDark: false);
    final textPrimary = colors.getTextPrimary(isDark: false);
    final textSecondary = colors.getTextSecondary(isDark: false);
    final onPrimary = colors.light['on_primary'] ?? AppColors.neutral0;

    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.light(
        primary: primary,
        secondary: secondary,
        error: error,
        surface: surface,
        onPrimary: onPrimary,
        onSecondary: onPrimary,
        onError: onPrimary,
        onSurface: textPrimary,
      ),
      scaffoldBackgroundColor: background,
      
      // AppBar Theme
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        elevation: 0,
        iconTheme: IconThemeData(color: textPrimary),
        titleTextStyle: AppTypography.h4(color: textPrimary),
      ),
      
      // Text Theme
      textTheme: TextTheme(
        displayLarge: AppTypography.h1(color: textPrimary),
        displayMedium: AppTypography.h1(
          color: textPrimary,
          fontWeight: FontWeight.w600,
        ),
        displaySmall: AppTypography.h4(color: textPrimary),
        headlineMedium: AppTypography.h4(color: textPrimary),
        headlineSmall: AppTypography.h4(
          color: textPrimary,
          fontWeight: FontWeight.w500,
        ),
        titleLarge: AppTypography.body(
          color: textPrimary,
          fontWeight: FontWeight.w600,
        ),
        titleMedium: AppTypography.body(
          color: textPrimary,
          fontWeight: FontWeight.w500,
        ),
        bodyLarge: AppTypography.body(color: textPrimary),
        bodyMedium: AppTypography.body(color: textPrimary),
        bodySmall: AppTypography.caption(color: textSecondary),
        labelLarge: AppTypography.button(color: onPrimary),
        labelMedium: AppTypography.caption(color: textSecondary),
        labelSmall: AppTypography.caption(color: textSecondary),
      ),
      
      // Button Themes
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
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
          foregroundColor: primary,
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
          foregroundColor: primary,
          side: BorderSide(color: primary),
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
        fillColor: surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
          borderSide: BorderSide(color: textSecondary.withOpacity(0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
          borderSide: BorderSide(color: textSecondary.withOpacity(0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
          borderSide: BorderSide(color: primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
          borderSide: BorderSide(color: error),
        ),
        contentPadding: const EdgeInsets.all(AppSpacing.spacing4),
        hintStyle: AppTypography.input(color: textSecondary),
      ),
      
      // Card Theme
      cardTheme: CardThemeData(
        elevation: AppElevation.getMaterialElevation('elevation.1'),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.large),
        ),
        margin: const EdgeInsets.all(AppSpacing.spacing2),
        color: surface,
      ),
      
      // Chip Theme
      chipTheme: ChipThemeData(
        backgroundColor: textSecondary.withOpacity(0.1),
        selectedColor: primary,
        labelStyle: AppTypography.caption(color: textPrimary),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.spacing2,
          vertical: AppSpacing.spacing1,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
      ),
      
      // Divider Theme
      dividerTheme: DividerThemeData(
        color: textSecondary.withOpacity(0.3),
        thickness: 1,
        space: 1,
      ),
    );
  }

  /// Create dark theme using ReAct Config Resolver
  /// API values override MD design system when available
  static ThemeData createDarkTheme(AppConfig? config) {
    // PERCEPTION: Resolve config using ReAct pattern
    final resolved = ReActConfigResolver.resolve(config);
    final colors = resolved.colors;

    // Get colors from resolved config (API + MD merge)
    final primary = colors.getPrimary(isDark: true);
    final secondary = colors.getSecondary(isDark: true);
    final error = colors.getError(isDark: true);
    final background = colors.getBackground(isDark: true);
    final surface = colors.getSurface(isDark: true);
    final textPrimary = colors.getTextPrimary(isDark: true);
    final textSecondary = colors.getTextSecondary(isDark: true);
    final onPrimary = colors.dark['on_primary'] ?? AppColors.neutral0;

    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.dark(
        primary: primary,
        secondary: secondary,
        error: error,
        surface: surface,
        onPrimary: onPrimary,
        onSecondary: onPrimary,
        onError: onPrimary,
        onSurface: textPrimary,
      ),
      scaffoldBackgroundColor: background,
      
      // AppBar Theme
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        elevation: 0,
        iconTheme: IconThemeData(color: textPrimary),
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
      
      // Text Theme
      textTheme: TextTheme(
        displayLarge: AppTypography.h1(color: textPrimary),
        displayMedium: AppTypography.h1(
          color: textPrimary,
          fontWeight: FontWeight.w600,
        ),
        displaySmall: AppTypography.h4(color: textPrimary),
        headlineMedium: AppTypography.h4(color: textPrimary),
        headlineSmall: AppTypography.h4(
          color: textPrimary,
          fontWeight: FontWeight.w500,
        ),
        titleLarge: AppTypography.body(
          color: textPrimary,
          fontWeight: FontWeight.w600,
        ),
        titleMedium: AppTypography.body(
          color: textPrimary,
          fontWeight: FontWeight.w500,
        ),
        bodyLarge: AppTypography.body(color: textPrimary),
        bodyMedium: AppTypography.body(color: textPrimary),
        bodySmall: AppTypography.caption(color: textSecondary),
        labelLarge: AppTypography.button(color: onPrimary),
        labelMedium: AppTypography.caption(color: textSecondary),
        labelSmall: AppTypography.caption(color: textSecondary),
      ),
      
      // Button Themes
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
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
          foregroundColor: primary,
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
          foregroundColor: primary,
          side: BorderSide(color: primary),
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
        fillColor: surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
          borderSide: BorderSide(color: textSecondary.withOpacity(0.5)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
          borderSide: BorderSide(color: textSecondary.withOpacity(0.5)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
          borderSide: BorderSide(color: primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
          borderSide: BorderSide(color: error),
        ),
        contentPadding: const EdgeInsets.all(AppSpacing.spacing4),
        hintStyle: AppTypography.input(color: textSecondary),
      ),
      
      // Card Theme
      cardTheme: CardThemeData(
        elevation: AppElevation.getMaterialElevation('elevation.1'),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.large),
        ),
        margin: const EdgeInsets.all(AppSpacing.spacing2),
        color: surface,
      ),
      
      // Chip Theme
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.neutral800,
        selectedColor: primary,
        labelStyle: AppTypography.caption(color: textPrimary),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.spacing2,
          vertical: AppSpacing.spacing1,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
      ),
      
      // Divider Theme
      dividerTheme: DividerThemeData(
        color: textSecondary.withOpacity(0.5),
        thickness: 1,
        space: 1,
      ),
    );
  }
}

