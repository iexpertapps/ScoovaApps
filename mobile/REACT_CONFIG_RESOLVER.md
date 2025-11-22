# ReAct Config Resolver Implementation

**Date:** 2025-01-XX  
**Status:** ✅ **COMPLETE**

## Overview

The ReAct (Reasoning and Action) Config Resolver implements a deterministic merging system that evaluates App Config API responses and falls back to `Scoova_Design_System_Flutter_v2_5.md` whenever API data is missing, incomplete, or delayed.

## Architecture

### Core Components

1. **ReActConfigResolver** (`lib/core/config/react_config_resolver.dart`)
   - Implements the ReAct pattern: Perception → Thought → Action
   - Merges API values with MD design system fallbacks
   - Always produces a fully resolved, stable config object

2. **ConfigService** (`lib/core/config/config_service.dart`)
   - Centralized access point for resolved configuration
   - Caches resolved config for performance
   - Never throws - always returns valid config

3. **DynamicTheme** (`lib/core/theme/dynamic_theme.dart`)
   - Updated to use ReAct resolver
   - Always produces valid themes even if API fails

4. **StripeService** (`lib/core/services/stripe_service.dart`)
   - Updated to use resolved config
   - Graceful degradation when config unavailable

## ReAct Pattern Implementation

### Perception Step (Observe)

The resolver extracts data from:
- **Primary Source**: App Config API response
- **Fallback Source**: Design System MD tokens (embedded in code)

```dart
// Extract API data
final apiColors = _extractApiColors(apiConfig);
final apiTypography = _extractApiTypography(apiConfig);
// ... etc
```

### Thought Step (Infer)

The resolver validates completeness:

```dart
// Ask internally: "Is API data present?" "Is this field complete and valid?"
final needsColorFallback = _needsColorFallback(apiColors);
final needsTypographyFallback = _needsTypographyFallback(apiTypography);
// ... etc
```

### Action Step (Apply)

The resolver merges API + MD:

```dart
// Merge: API overrides MD when present
final resolvedColors = _mergeColors(apiColors, needsColorFallback);
final resolvedTypography = _mergeTypography(apiTypography, needsTypographyFallback);
// ... etc
```

## Configuration Hierarchy

1. **API Values** (when available and valid)
2. **MD Design System** (fallback when API missing/incomplete)
3. **Never null** - always produces valid config

## Supported Configuration Fields

### ✅ Brand Colors
- Light and dark theme colors
- Primary, secondary, background, surface, text, success, error, warning
- **MD Fallback**: `AppColors` tokens from Design System v2.5

### ✅ Typography
- DisplayXL, TitleL, BodyM, Caption
- Font weights, sizes, line heights
- **MD Fallback**: `AppTypography` tokens from Design System v2.5

### ✅ Stripe Configuration
- Publishable key
- Price IDs (premium_monthly, premium_yearly, institution_monthly, institution_yearly)
- **Fallback**: Environment variables (no MD fallback - environment-dependent)

### ✅ Keys (Apple, Google, Firebase)
- OAuth client IDs
- Firebase configuration
- **Fallback**: Environment variables (no MD fallback - environment-dependent)

### ✅ Feature Flags
- Dynamic feature toggles
- **Fallback**: Default values (true/false based on feature)

### ✅ URLs
- Privacy policy, terms of service, help center
- **Fallback**: None (optional)

### ✅ App Versioning
- Current version, minimum supported version, force update flag
- **Fallback**: None (optional)

### ✅ Motion Tokens
- Default duration (250ms), default curve (easeOutCubic)
- Spring duration (400ms), spring curve (elasticOut)
- **MD Fallback**: Design System v2.5 motion tokens

### ✅ UI Tokens
- Spacing (spacing1-spacing12)
- Radius (small, medium, large, xlarge, full)
- Elevation (elevation1-elevation3)
- **MD Fallback**: `AppSpacing`, `AppRadius`, `AppElevation` tokens

## Usage

### In Theme Building

```dart
// DynamicTheme automatically uses ReAct resolver
final lightTheme = DynamicTheme.createLightTheme(appConfig);
final darkTheme = DynamicTheme.createDarkTheme(appConfig);
// Always returns valid theme, even if appConfig is null
```

### Accessing Resolved Config

```dart
// Get resolved colors
final colors = ConfigService.getColors();
final primary = colors.getPrimary(isDark: false);

// Get resolved Stripe config
final stripe = ConfigService.getStripe();
final priceId = stripe.priceIds['premium_monthly'];

// Get resolved typography
final typography = ConfigService.getTypography();

// Get resolved UI tokens
final uiTokens = ConfigService.getUITokens();
final spacing = uiTokens.spacing['spacing4'];
```

### Updating Config

```dart
// Update ConfigService when AppConfig is loaded
ConfigService.updateConfig(appConfig);
// Resolved config is automatically cached
```

## Error Handling

### Guarantees

1. **Never breaks UI** - Always produces valid config
2. **Never throws** - All errors are caught and logged internally
3. **Deterministic merging** - Same inputs always produce same outputs
4. **No partial rendering** - Config is always complete

### Error Scenarios

| Scenario | Behavior |
|----------|----------|
| API fails to load | Uses MD design system fallback |
| API returns null | Uses MD design system fallback |
| API returns partial data | Merges API values with MD fallback |
| API returns invalid data | Uses MD design system fallback |
| MD tokens missing | Uses hardcoded defaults (never happens) |

## Integration Points

### main.dart

```dart
// Update ConfigService when AppConfig state changes
ConfigService.updateConfig(appConfig);

// DynamicTheme uses ReAct resolver internally
final lightTheme = DynamicTheme.createLightTheme(appConfig);
```

### StripeService

```dart
// Uses resolved config for price IDs
final priceId = StripeService.getPriceId(appConfig, 'premium', 'monthly');
// Falls back to resolved config if appConfig is null
```

## Design System v2.5 Tokens

The following tokens are extracted from `Scoova_Design_System_Flutter_v2_5.md`:

### Colors
- `accentCoral500` → `AppColors.primary500` (#FF385C light, #FF647A dark)
- `accentCoral400` → `AppColors.primary400` (#FF5A76 light, #FF7B8E dark)
- `surfacePrimary` → `AppColors.surfacePrimary` (#FFFFFF light, #111111 dark)
- `textPrimary` → `AppColors.textPrimary` (#111111 light, #FAFAFA dark)
- `success` → `AppColors.success500` (#00A884 light, #4ADEB8 dark)

### Typography
- `DisplayXL`: 700 weight, 32-48 size
- `TitleL`: 600 weight, 22-28 size
- `BodyM`: 400 weight, 14-16 size
- `Caption`: 500 weight, 12-13 size

### Motion
- `motionDefault`: 250ms, easeOutCubic
- `motionSpring`: 400ms, elasticOut

### UI Tokens
- Spacing: 4/8pt grid system (spacing1-spacing12)
- Radius: 4, 8, 12, 16, full
- Elevation: 1, 2, 3 (Material + iOS variants)

## Testing

The resolver can be tested with:

1. **Null API Config** - Should use MD fallback
2. **Partial API Config** - Should merge with MD fallback
3. **Complete API Config** - Should use API values
4. **Invalid API Config** - Should use MD fallback

## Performance

- **Caching**: Resolved config is cached in `ConfigService`
- **Lazy Resolution**: Config is resolved only when needed
- **No Network Calls**: MD fallback is embedded in code (no file reading)

## Future Enhancements

1. **Runtime MD File Reading**: Read MD file at runtime (optional)
2. **Config Validation**: Validate API response structure
3. **Config Diffing**: Detect changes and update only what's needed
4. **Analytics**: Track API vs MD fallback usage

## Files Modified

- ✅ `mobile/lib/core/config/react_config_resolver.dart` (NEW)
- ✅ `mobile/lib/core/config/config_service.dart` (NEW)
- ✅ `mobile/lib/core/theme/dynamic_theme.dart` (UPDATED)
- ✅ `mobile/lib/core/services/stripe_service.dart` (UPDATED)
- ✅ `mobile/lib/main.dart` (UPDATED)

## Conclusion

The ReAct Config Resolver ensures that the app always has a fully resolved, stable configuration sourced from:
1. **API values** (when available and valid)
2. **MD Design System** (fallback when API missing/incomplete)

This guarantees:
- ✅ No UI breaks
- ✅ Consistent theming
- ✅ Graceful degradation
- ✅ Deterministic behavior

