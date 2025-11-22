import 'package:flutter/material.dart';
import '../../features/app_config/domain/entities/app_config.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/radius.dart';

/// ReAct (Reasoning and Action) Config Resolver
/// 
/// Implements a reasoning-and-action loop to evaluate and apply App Config API
/// and fall back to Scoova_Design_System_Flutter_v2_5.md whenever API data is missing.
/// 
/// Reasoning Rules:
/// 1. Validate API success first
/// 2. If API returns null, missing fields, or incomplete tokens → fall back to MD file
/// 3. Whenever both sources provide the value → API overrides MD
/// 4. Never break UI if API data is delayed, empty, or partially filled
/// 5. Maintain consistency with Scoova's design language
class ReActConfigResolver {
  ReActConfigResolver._();

  /// Fully resolved configuration map
  /// Contains all tokens merged from API (primary) and Design System MD (fallback)
  static ResolvedConfig resolve(AppConfig? apiConfig) {
    // PERCEPTION STEP: Observe API response and identify missing fields
    final apiColors = _extractApiColors(apiConfig);
    final apiTypography = _extractApiTypography(apiConfig);
    final apiStripe = _extractApiStripe(apiConfig);
    final apiKeys = _extractApiKeys(apiConfig);
    final apiFeatureFlags = _extractApiFeatureFlags(apiConfig);
    final apiUrls = _extractApiUrls(apiConfig);
    final apiVersioning = _extractApiVersioning(apiConfig);
    final apiMotion = _extractApiMotion(apiConfig);
    final apiUITokens = _extractApiUITokens(apiConfig);

    // THOUGHT STEP: Infer which fields need fallback
    // Check: "Is API data present?" "Is this field complete and valid?"
    final needsColorFallback = _needsColorFallback(apiColors);
    final needsTypographyFallback = _needsTypographyFallback(apiTypography);
    final needsStripeFallback = _needsStripeFallback(apiStripe);
    final needsKeysFallback = _needsKeysFallback(apiKeys);
    final needsMotionFallback = _needsMotionFallback(apiMotion);
    final needsUITokensFallback = _needsUITokensFallback(apiUITokens);

    // ACTION STEP: Merge API values with MD design system fallbacks
    final resolvedColors = _mergeColors(apiColors, needsColorFallback);
    final resolvedTypography = _mergeTypography(apiTypography, needsTypographyFallback);
    final resolvedStripe = _mergeStripe(apiStripe, needsStripeFallback);
    final resolvedKeys = _mergeKeys(apiKeys, needsKeysFallback);
    final resolvedMotion = _mergeMotion(apiMotion, needsMotionFallback);
    final resolvedUITokens = _mergeUITokens(apiUITokens, needsUITokensFallback);

    return ResolvedConfig(
      colors: resolvedColors,
      typography: resolvedTypography,
      stripe: resolvedStripe,
      keys: resolvedKeys,
      featureFlags: apiFeatureFlags,
      urls: apiUrls,
      versioning: apiVersioning,
      motion: resolvedMotion,
      uiTokens: resolvedUITokens,
    );
  }

  // ============================================================================
  // PERCEPTION STEP: Extract API Data
  // ============================================================================

  static Map<String, dynamic> _extractApiColors(AppConfig? config) {
    if (config == null) return {};
    
    final light = config.lightColors;
    final dark = config.darkColors;
    
    return {
      'light': light ?? {},
      'dark': dark ?? {},
    };
  }

  static Map<String, dynamic> _extractApiTypography(AppConfig? config) {
    if (config == null) return {};
    return config.typography;
  }

  static Map<String, dynamic> _extractApiStripe(AppConfig? config) {
    if (config == null) return {};
    return config.stripe ?? {};
  }

  static Map<String, dynamic> _extractApiKeys(AppConfig? config) {
    if (config == null) return {};
    return {
      'stripe': config.stripe?['publishable_key'] as String?,
      'apple': config.apple,
      'google': config.google,
      'firebase': config.firebase,
    };
  }

  static Map<String, dynamic> _extractApiFeatureFlags(AppConfig? config) {
    if (config == null) return {};
    return config.featureFlags;
  }

  static Map<String, dynamic> _extractApiUrls(AppConfig? config) {
    if (config == null) return {};
    return config.urls;
  }

  static Map<String, dynamic> _extractApiVersioning(AppConfig? config) {
    if (config == null) return {};
    return config.appVersioning;
  }

  static Map<String, dynamic> _extractApiMotion(AppConfig? config) {
    if (config == null) return {};
    // Motion tokens might be in config.motion or config['motion']
    return config.config['motion'] as Map<String, dynamic>? ?? {};
  }

  static Map<String, dynamic> _extractApiUITokens(AppConfig? config) {
    if (config == null) return {};
    // UI tokens might be in config.ui_tokens or config['ui_tokens']
    return config.config['ui_tokens'] as Map<String, dynamic>? ?? {};
  }

  // ============================================================================
  // THOUGHT STEP: Validate Completeness
  // ============================================================================

  static bool _needsColorFallback(Map<String, dynamic> apiColors) {
    final light = apiColors['light'] as Map<String, dynamic>?;
    final dark = apiColors['dark'] as Map<String, dynamic>?;
    
    // Need fallback if missing primary colors or if either theme is empty
    if (light == null || light.isEmpty || dark == null || dark.isEmpty) {
      return true;
    }
    
    // Check for essential color tokens
    final requiredKeys = ['primary', 'secondary', 'background', 'surface', 'text_primary'];
    final hasAllLight = requiredKeys.every((key) => light.containsKey(key) && light[key] != null);
    final hasAllDark = requiredKeys.every((key) => dark.containsKey(key) && dark[key] != null);
    
    return !hasAllLight || !hasAllDark;
  }

  static bool _needsTypographyFallback(Map<String, dynamic> apiTypography) {
    if (apiTypography.isEmpty) return true;
    
    // Check for essential typography tokens
    final requiredKeys = ['display', 'title', 'body', 'caption'];
    return !requiredKeys.any((key) => apiTypography.containsKey(key));
  }

  static bool _needsStripeFallback(Map<String, dynamic> apiStripe) {
    if (apiStripe.isEmpty) return true;
    
    // Check for publishable key and at least one price ID
    final hasKey = apiStripe['publishable_key'] != null && 
                   (apiStripe['publishable_key'] as String).isNotEmpty;
    final priceIds = apiStripe['price_ids'] as Map<String, dynamic>?;
    final hasPriceIds = priceIds != null && priceIds.isNotEmpty;
    
    return !hasKey || !hasPriceIds;
  }

  static bool _needsKeysFallback(Map<String, dynamic> apiKeys) {
    // Keys are optional, but if provided they should be valid
    // We don't require fallback for keys since they're environment-dependent
    return false;
  }

  static bool _needsMotionFallback(Map<String, dynamic> apiMotion) {
    // Motion tokens from Design System v2.5 are always available as fallback
    return apiMotion.isEmpty;
  }

  static bool _needsUITokensFallback(Map<String, dynamic> apiUITokens) {
    // UI tokens from Design System v2.5 are always available as fallback
    return apiUITokens.isEmpty;
  }

  // ============================================================================
  // ACTION STEP: Merge API + MD Design System
  // ============================================================================

  static ResolvedColors _mergeColors(
    Map<String, dynamic> apiColors,
    bool needsFallback,
  ) {
    // Extract MD Design System v2.5 colors (from AppColors)
    final mdLightColors = _getMDLightColors();
    final mdDarkColors = _getMDDarkColors();

    final apiLight = apiColors['light'] as Map<String, dynamic>? ?? {};
    final apiDark = apiColors['dark'] as Map<String, dynamic>? ?? {};

    // Merge: API overrides MD when present
    final mergedLight = Map<String, Color>.from(mdLightColors);
    final mergedDark = Map<String, Color>.from(mdDarkColors);

    // Apply API light colors
    for (final entry in apiLight.entries) {
      final color = AppConfig.parseColor(entry.value as String?);
      if (color != null) {
        mergedLight[entry.key] = color;
      }
    }

    // Apply API dark colors
    for (final entry in apiDark.entries) {
      final color = AppConfig.parseColor(entry.value as String?);
      if (color != null) {
        mergedDark[entry.key] = color;
      }
    }

    return ResolvedColors(
      light: mergedLight,
      dark: mergedDark,
    );
  }

  static ResolvedTypography _mergeTypography(
    Map<String, dynamic> apiTypography,
    bool needsFallback,
  ) {
    // Extract MD Design System v2.5 typography (from AppTypography)
    final mdTypography = _getMDTypography();

    // Merge: API overrides MD when present
    final merged = Map<String, dynamic>.from(mdTypography);
    
    // Apply API typography values
    for (final entry in apiTypography.entries) {
      merged[entry.key] = entry.value;
    }

    return ResolvedTypography(
      displayXL: merged['displayXL'] as Map<String, dynamic>? ?? mdTypography['displayXL']!,
      titleL: merged['titleL'] as Map<String, dynamic>? ?? mdTypography['titleL']!,
      bodyM: merged['bodyM'] as Map<String, dynamic>? ?? mdTypography['bodyM']!,
      caption: merged['caption'] as Map<String, dynamic>? ?? mdTypography['caption']!,
    );
  }

  static ResolvedStripe _mergeStripe(
    Map<String, dynamic> apiStripe,
    bool needsFallback,
  ) {
    // Stripe config from API (no MD fallback - environment-dependent)
    final publishableKey = apiStripe['publishable_key'] as String?;
    final priceIds = apiStripe['price_ids'] as Map<String, dynamic>? ?? {};

    return ResolvedStripe(
      publishableKey: publishableKey,
      priceIds: Map<String, String>.from(
        (priceIds as Map).map((key, value) => MapEntry(key.toString(), value.toString())),
      ),
    );
  }

  static ResolvedKeys _mergeKeys(
    Map<String, dynamic> apiKeys,
    bool needsFallback,
  ) {
    // Keys from API (no MD fallback - environment-dependent)
    return ResolvedKeys(
      stripe: apiKeys['stripe'] as String?,
      apple: apiKeys['apple'] as Map<String, dynamic>?,
      google: apiKeys['google'] as Map<String, dynamic>?,
      firebase: apiKeys['firebase'] as Map<String, dynamic>?,
    );
  }

  static ResolvedMotion _mergeMotion(
    Map<String, dynamic> apiMotion,
    bool needsFallback,
  ) {
    // Extract MD Design System v2.5 motion tokens
    final mdMotion = _getMDMotion();

    // Merge: API overrides MD when present
    final merged = Map<String, dynamic>.from(mdMotion);
    
    // Apply API motion values
    for (final entry in apiMotion.entries) {
      merged[entry.key] = entry.value;
    }

    return ResolvedMotion(
      defaultDuration: merged['defaultDuration'] as int? ?? mdMotion['defaultDuration']!,
      defaultCurve: merged['defaultCurve'] as String? ?? mdMotion['defaultCurve']!,
      springDuration: merged['springDuration'] as int? ?? mdMotion['springDuration']!,
      springCurve: merged['springCurve'] as String? ?? mdMotion['springCurve']!,
    );
  }

  static ResolvedUITokens _mergeUITokens(
    Map<String, dynamic> apiUITokens,
    bool needsFallback,
  ) {
    // Extract MD Design System v2.5 UI tokens
    final mdSpacing = _getMDSpacing();
    final mdRadius = _getMDRadius();
    final mdElevation = _getMDElevation();

    // Merge: API overrides MD when present
    final spacing = Map<String, double>.from(mdSpacing);
    final radius = Map<String, double>.from(mdRadius);
    final elevation = Map<String, dynamic>.from(mdElevation);

    // Apply API UI tokens if provided
    final apiSpacing = apiUITokens['spacing'] as Map<String, dynamic>?;
    if (apiSpacing != null) {
      for (final entry in apiSpacing.entries) {
        if (entry.value is num) {
          spacing[entry.key] = (entry.value as num).toDouble();
        }
      }
    }

    final apiRadius = apiUITokens['radius'] as Map<String, dynamic>?;
    if (apiRadius != null) {
      for (final entry in apiRadius.entries) {
        if (entry.value is num) {
          radius[entry.key] = (entry.value as num).toDouble();
        }
      }
    }

    return ResolvedUITokens(
      spacing: spacing,
      radius: radius,
      elevation: elevation,
    );
  }

  // ============================================================================
  // MD Design System v2.5 Token Extraction
  // ============================================================================

  static Map<String, Color> _getMDLightColors() {
    return {
      'primary': AppColors.primary500, // accentCoral500
      'secondary': AppColors.primary400, // accentCoral400
      'background': AppColors.surfacePrimary, // surfacePrimary
      'surface': AppColors.surfacePrimary, // surfacePrimary
      'text_primary': AppColors.textPrimary, // textPrimary
      'text_secondary': AppColors.neutral500,
      'success': AppColors.success500, // success
      'error': AppColors.error500,
      'warning': AppColors.warning500,
      'on_primary': AppColors.neutral0,
      'on_secondary': AppColors.neutral0,
      'on_error': AppColors.neutral0,
      'on_surface': AppColors.textPrimary,
    };
  }

  static Map<String, Color> _getMDDarkColors() {
    return {
      'primary': AppColors.primary500Dark, // accentCoral500 (dark)
      'secondary': AppColors.primary400Dark, // accentCoral400 (dark)
      'background': AppColors.surfacePrimaryDark, // surfacePrimary (dark)
      'surface': AppColors.surfacePrimaryDark, // surfacePrimary (dark)
      'text_primary': AppColors.textPrimaryDark, // textPrimary (dark)
      'text_secondary': AppColors.neutral500,
      'success': AppColors.success500Dark, // success (dark)
      'error': AppColors.error500,
      'warning': AppColors.warning500,
      'on_primary': AppColors.neutral0,
      'on_secondary': AppColors.neutral0,
      'on_error': AppColors.neutral0,
      'on_surface': AppColors.textPrimaryDark,
    };
  }

  static Map<String, dynamic> _getMDTypography() {
    // From Design System v2.5: DisplayXL, TitleL, BodyM, Caption
    return {
      'displayXL': {
        'weight': 700, // bold
        'size': 32.0, // 32-48 range, using 32 as base
        'lineHeight': 1.25,
      },
      'titleL': {
        'weight': 600, // semiBold
        'size': 22.0, // 22-28 range, using 22 as base
        'lineHeight': 1.4,
      },
      'bodyM': {
        'weight': 400, // regular
        'size': 14.0, // 14-16 range, using 14 as base
        'lineHeight': 1.5,
      },
      'caption': {
        'weight': 500, // medium
        'size': 12.0, // 12-13 range, using 12 as base
        'lineHeight': 1.33,
      },
    };
  }

  static Map<String, dynamic> _getMDMotion() {
    // From Design System v2.5: motionDefault (250ms, easeOutCubic), motionSpring (400ms, elasticOut)
    return {
      'defaultDuration': 250, // ms
      'defaultCurve': 'easeOutCubic',
      'springDuration': 400, // ms
      'springCurve': 'elasticOut',
    };
  }

  static Map<String, double> _getMDSpacing() {
    // From AppSpacing tokens
    return {
      'spacing1': AppSpacing.spacing1,
      'spacing2': AppSpacing.spacing2,
      'spacing3': AppSpacing.spacing3,
      'spacing4': AppSpacing.spacing4,
      'spacing5': AppSpacing.spacing5,
      'spacing6': AppSpacing.spacing6,
      'spacing8': AppSpacing.spacing8,
      'spacing10': AppSpacing.spacing10,
      'spacing12': AppSpacing.spacing12,
    };
  }

  static Map<String, double> _getMDRadius() {
    // From AppRadius tokens
    return {
      'small': AppRadius.small,
      'medium': AppRadius.medium,
      'large': AppRadius.large,
      'xlarge': AppRadius.xlarge,
      'full': AppRadius.full,
    };
  }

  static Map<String, dynamic> _getMDElevation() {
    // From AppElevation tokens
    return {
      'elevation1': {
        'material': 2.0,
        'ios': {
          'offset': {'x': 0, 'y': 1},
          'blur': 3,
          'opacity': 0.12,
        },
      },
      'elevation2': {
        'material': 4.0,
        'ios': {
          'offset': {'x': 0, 'y': 3},
          'blur': 6,
          'opacity': 0.16,
        },
      },
      'elevation3': {
        'material': 8.0,
        'ios': {
          'offset': {'x': 0, 'y': 10},
          'blur': 20,
          'opacity': 0.19,
        },
      },
    };
  }
}

// ============================================================================
// Resolved Configuration Models
// ============================================================================

/// Fully resolved configuration from API + MD merge
class ResolvedConfig {
  final ResolvedColors colors;
  final ResolvedTypography typography;
  final ResolvedStripe stripe;
  final ResolvedKeys keys;
  final Map<String, dynamic> featureFlags;
  final Map<String, dynamic> urls;
  final Map<String, dynamic> versioning;
  final ResolvedMotion motion;
  final ResolvedUITokens uiTokens;

  ResolvedConfig({
    required this.colors,
    required this.typography,
    required this.stripe,
    required this.keys,
    required this.featureFlags,
    required this.urls,
    required this.versioning,
    required this.motion,
    required this.uiTokens,
  });
}

class ResolvedColors {
  final Map<String, Color> light;
  final Map<String, Color> dark;

  ResolvedColors({
    required this.light,
    required this.dark,
  });

  Color getPrimary({bool isDark = false}) => 
    (isDark ? dark : light)['primary'] ?? AppColors.primary500;
  
  Color getSecondary({bool isDark = false}) => 
    (isDark ? dark : light)['secondary'] ?? AppColors.primary400;
  
  Color getBackground({bool isDark = false}) => 
    (isDark ? dark : light)['background'] ?? AppColors.surfacePrimary;
  
  Color getSurface({bool isDark = false}) => 
    (isDark ? dark : light)['surface'] ?? AppColors.surfacePrimary;
  
  Color getTextPrimary({bool isDark = false}) => 
    (isDark ? dark : light)['text_primary'] ?? AppColors.textPrimary;
  
  Color getTextSecondary({bool isDark = false}) => 
    (isDark ? dark : light)['text_secondary'] ?? AppColors.neutral500;
  
  Color getSuccess({bool isDark = false}) => 
    (isDark ? dark : light)['success'] ?? AppColors.success500;
  
  Color getError({bool isDark = false}) => 
    (isDark ? dark : light)['error'] ?? AppColors.error500;
  
  Color getWarning({bool isDark = false}) => 
    (isDark ? dark : light)['warning'] ?? AppColors.warning500;
}

class ResolvedTypography {
  final Map<String, dynamic> displayXL;
  final Map<String, dynamic> titleL;
  final Map<String, dynamic> bodyM;
  final Map<String, dynamic> caption;

  ResolvedTypography({
    required this.displayXL,
    required this.titleL,
    required this.bodyM,
    required this.caption,
  });
}

class ResolvedStripe {
  final String? publishableKey;
  final Map<String, String> priceIds;

  ResolvedStripe({
    this.publishableKey,
    required this.priceIds,
  });
}

class ResolvedKeys {
  final String? stripe;
  final Map<String, dynamic>? apple;
  final Map<String, dynamic>? google;
  final Map<String, dynamic>? firebase;

  ResolvedKeys({
    this.stripe,
    this.apple,
    this.google,
    this.firebase,
  });
}

class ResolvedMotion {
  final int defaultDuration;
  final String defaultCurve;
  final int springDuration;
  final String springCurve;

  ResolvedMotion({
    required this.defaultDuration,
    required this.defaultCurve,
    required this.springDuration,
    required this.springCurve,
  });
}

class ResolvedUITokens {
  final Map<String, double> spacing;
  final Map<String, double> radius;
  final Map<String, dynamic> elevation;

  ResolvedUITokens({
    required this.spacing,
    required this.radius,
    required this.elevation,
  });
}

