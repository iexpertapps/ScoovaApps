# Design System v2.5 Validation Report

## Overview

This document describes the comprehensive validation script for the Scoova Flutter mobile app against the Design System v2.5 rules.

## Validation Script

The validation script is located at: `scripts/validate_design_system.dart`

### Usage

```bash
cd mobile
dart scripts/validate_design_system.dart
```

### What It Validates

1. **Component Hierarchy**
   - Verifies Atoms → Molecules → Organisms → Templates → Screens structure
   - Checks component directory organization

2. **Token Usage Enforcement**
   - **Colors**: Must use `AppColors.*`, `ColorScheme`, or `ThemeExtension` tokens
   - **Typography**: Must use `AppTypography.*` or `TextTheme` tokens
   - **Spacing**: Must use `AppSpacing.*` values
   - **Radius**: Must use `AppRadius.*` values
   - **Elevation**: Must use elevation tokens
   - **Motion**: Must use `AppMotion.*` tokens

3. **Inline Styles Detection**
   - Detects hardcoded values in:
     - `Container` widgets
     - `BoxDecoration`
     - `TextStyle`
     - `EdgeInsets`

4. **Accessibility Checks**
   - Semantics labels for interactive elements
   - Minimum 44x44pt touch targets
   - WCAG 2.1 AA compliance
   - `MediaQuery.disableAnimations` support
   - RTL compatibility (`EdgeInsetsDirectional`)

5. **AppConfig Integration**
   - Validates API endpoint availability
   - Checks fallback mechanism to Design System v2.5 tokens
   - Verifies `ConfigService`, `ReActConfigResolver`, and `DynamicTheme` usage

6. **Screens Validation**
   - Detects all screens in the project
   - Verifies token-compliant component usage
   - Checks navigation transitions (≤350ms)

7. **Component Library Validation**
   - Ensures use of component library buttons (`AppButton`, `PrimaryButton`, `SecondaryButton`)
   - Ensures use of component library cards (`AppCard`, `SchoolCard`, `ReviewCard`, `PeopleCard`)
   - Flags direct Material widget usage

8. **Motion & Interaction**
   - Validates animation token usage
   - Checks reduced motion support
   - Verifies transition durations

9. **Data Visualization**
   - Validates `fl_chart` usage
   - Checks token color usage in charts
   - Verifies empty state handling

10. **Modal Guidelines**
    - Checks border radius token usage
    - Validates animation patterns

## Output

The script generates two reports:

1. **JSON Report**: `design_system_validation_report.json`
   - Machine-readable format
   - Contains all violations with details
   - Includes summary statistics

2. **Markdown Summary**: `design_system_validation_report.md`
   - Human-readable format
   - Grouped by rule type
   - Includes recommended fixes

### Report Structure

```json
{
  "timestamp": "2025-01-XX...",
  "summary": {
    "totalViolations": 0,
    "errors": 0,
    "warnings": 0,
    "screensCount": 0,
    "componentsCount": 0,
    "violationsByRule": {}
  },
  "screens": [],
  "components": [],
  "violations": [
    {
      "screen": "ScreenName",
      "component": "ComponentName",
      "rule": "Rule Name",
      "severity": "error|warning",
      "message": "Description",
      "file": "lib/path/to/file.dart",
      "line": 123,
      "recommendedFix": "Fix suggestion"
    }
  ]
}
```

## Severity Levels

- **Error**: Critical violations that must be fixed (e.g., hardcoded colors, missing tokens)
- **Warning**: Issues that should be addressed (e.g., missing Semantics, component library usage)

## Integration

This validation can be integrated into CI/CD pipelines:

```yaml
# Example GitHub Actions
- name: Validate Design System
  run: |
    cd mobile
    dart scripts/validate_design_system.dart
  continue-on-error: true
```

## Fallback Mechanism

The validation script verifies that the app properly falls back to Design System v2.5 tokens when:
- AppConfig API is unavailable
- AppConfig response is incomplete
- Network errors occur

Fallback tokens are defined in:
- `lib/theme/colors.dart`
- `lib/theme/spacing.dart`
- `lib/theme/typography.dart`
- `lib/theme/radius.dart`
- `lib/theme/motion.dart`

## Next Steps

After running validation:

1. Review the JSON report for all violations
2. Prioritize errors over warnings
3. Fix violations following recommended fixes
4. Re-run validation to verify fixes
5. Integrate into CI/CD for continuous validation

## Notes

- The script skips generated files (`.g.dart`, `.freezed.dart`)
- Some checks are heuristic-based and may produce false positives
- Manual review is recommended for complex cases
- The script validates patterns, not full AST parsing

