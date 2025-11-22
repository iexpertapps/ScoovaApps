#!/usr/bin/env dart
/// Design System v2.5 Validation Script
/// Validates Flutter app against Scoova Design System rules
/// 
/// Usage: dart scripts/validate_design_system.dart

import 'dart:io';
import 'dart:convert';
import 'package:path/path.dart' as path;

/// Validation report structure
class ValidationReport {
  final String timestamp;
  final List<Violation> violations;
  final Map<String, dynamic> summary;
  final List<String> screens;
  final List<String> components;

  ValidationReport({
    required this.timestamp,
    required this.violations,
    required this.summary,
    required this.screens,
    required this.components,
  });

  Map<String, dynamic> toJson() {
    return {
      'timestamp': timestamp,
      'summary': summary,
      'screens': screens,
      'components': components,
      'violations': violations.map((v) => v.toJson()).toList(),
    };
  }
}

class Violation {
  final String screen;
  final String component;
  final String rule;
  final String severity; // 'error' or 'warning'
  final String message;
  final String file;
  final int line;
  final String? recommendedFix;

  Violation({
    required this.screen,
    required this.component,
    required this.rule,
    required this.severity,
    required this.message,
    required this.file,
    required this.line,
    this.recommendedFix,
  });

  Map<String, dynamic> toJson() {
    return {
      'screen': screen,
      'component': component,
      'rule': rule,
      'severity': severity,
      'message': message,
      'file': file,
      'line': line,
      if (recommendedFix != null) 'recommendedFix': recommendedFix,
    };
  }
}

/// Design System Validator
class DesignSystemValidator {
  final String projectRoot;
  final List<Violation> violations = [];
  final Set<String> screens = {};
  final Set<String> components = {};
  
  // Token patterns
  final RegExp hexColorPattern = RegExp(r'Color\(0x[A-Fa-f0-9]{8}\)|Color\(0xFF[A-Fa-f0-9]{6}\)|#[A-Fa-f0-9]{6}');
  final RegExp hardcodedSpacingPattern = RegExp(r'EdgeInsets\.(all|symmetric|only)\([0-9.]+\)');
  final RegExp hardcodedRadiusPattern = RegExp(r'BorderRadius\.(circular|only)\([0-9.]+\)');
  final RegExp hardcodedDurationPattern = RegExp(r'Duration\(milliseconds:\s*[0-9]+\)');
  final RegExp inlineTextStylePattern = RegExp(r'TextStyle\([^)]*fontSize:\s*[0-9.]+');
  final RegExp inlineBoxDecorationPattern = RegExp(r'BoxDecoration\([^)]*color:\s*Color\(');
  
  // Token references (allowed)
  final RegExp tokenColorPattern = RegExp(r'AppColors\.|Theme\.of\(context\)\.colorScheme\.|ConfigService\.getColors\(\)');
  final RegExp tokenSpacingPattern = RegExp(r'AppSpacing\.|EdgeInsets\.(all|symmetric|only)\(AppSpacing\.');
  final RegExp tokenRadiusPattern = RegExp(r'AppRadius\.|BorderRadius\.(circular|all)\(AppRadius\.');
  final RegExp tokenTypographyPattern = RegExp(r'AppTypography\.|Theme\.of\(context\)\.textTheme\.');
  final RegExp tokenMotionPattern = RegExp(r'AppMotion\.|Curves\.');
  
  // Component hierarchy patterns
  final RegExp atomPattern = RegExp(r'class\s+(\w+)\s+extends\s+(StatelessWidget|StatefulWidget)', caseSensitive: false);
  final RegExp screenPattern = RegExp(r'class\s+(\w+Screen)\s+extends\s+(StatelessWidget|StatefulWidget)', caseSensitive: false);
  
  // Accessibility patterns
  final RegExp semanticsPattern = RegExp(r'Semantics\(');
  final RegExp interactiveWidgetPattern = RegExp(r'(GestureDetector|InkWell|TextButton|ElevatedButton|IconButton|FloatingActionButton)\(');
  final RegExp mediaQueryAnimationsPattern = RegExp(r'MediaQuery\.disableAnimations');
  final RegExp directionalPattern = RegExp(r'EdgeInsetsDirectional\.');
  
  // AppConfig patterns
  final RegExp appConfigPattern = RegExp(r'AppConfig|ConfigService|DynamicTheme|ReActConfigResolver');
  
  // Chart patterns (fl_chart)
  final RegExp flChartPattern = RegExp(r'(LineChart|BarChart|PieChart|ScatterChart)\(');
  final RegExp chartColorPattern = RegExp(r'color:\s*Color\(');
  final RegExp chartRadiusPattern = RegExp(r'borderRadius:\s*BorderRadius\.circular\([0-9.]+\)');
  
  // Component library patterns
  final RegExp componentButtonPattern = RegExp(r'(AppButton|PrimaryButton|SecondaryButton|AppIconButton)\(');
  final RegExp componentCardPattern = RegExp(r'(AppCard|SchoolCard|ReviewCard|PeopleCard)\(');
  final RegExp componentInputPattern = RegExp(r'(AppTextField|AppSearchField)\(');
  final RegExp componentBadgePattern = RegExp(r'(AppBadge|AppChip)\(');
  
  // Navigation patterns
  final RegExp navigationPattern = RegExp(r'(go_router|Navigator\.|MaterialPageRoute)');
  final RegExp bottomNavPattern = RegExp(r'AppBottomNav\(');
  
  // Modal/Sheet patterns
  final RegExp modalPattern = RegExp(r'(showDialog|showModalBottomSheet|AppModal)\(');
  
  // Motion patterns
  final RegExp animationPattern = RegExp(r'(AnimationController|Tween|AnimatedBuilder|AnimatedContainer)\(');
  final RegExp transitionPattern = RegExp(r'(PageRouteBuilder|FadeTransition|SlideTransition)\(');
  
  DesignSystemValidator(this.projectRoot);

  /// Main validation entry point
  Future<ValidationReport> validate() async {
    print('🔍 Starting Design System v2.5 Validation...\n');
    
    final libDir = Directory(path.join(projectRoot, 'lib'));
    if (!await libDir.exists()) {
      throw Exception('lib directory not found');
    }

    await _scanDirectory(libDir);
    
    // Validate AppConfig integration
    await _validateAppConfig();
    
    // Generate summary
    final summary = _generateSummary();
    
    return ValidationReport(
      timestamp: DateTime.now().toIso8601String(),
      violations: violations,
      summary: summary,
      screens: screens.toList()..sort(),
      components: components.toList()..sort(),
    );
  }

  /// Recursively scan directory for Dart files
  Future<void> _scanDirectory(Directory dir) async {
    await for (final entity in dir.list(recursive: true)) {
      if (entity is File && entity.path.endsWith('.dart')) {
        // Skip generated files
        if (entity.path.contains('.g.dart') || 
            entity.path.contains('.freezed.dart') ||
            entity.path.contains('generated')) {
          continue;
        }
        
        await _validateFile(entity);
      }
    }
  }

  /// Validate a single Dart file
  Future<void> _validateFile(File file) async {
    final content = await file.readAsString();
    final lines = content.split('\n');
    final relativePath = path.relative(file.path, from: projectRoot);
    
    // Detect screen
    final screenMatch = screenPattern.firstMatch(content);
    final screenName = screenMatch?.group(1) ?? 'Unknown';
    if (screenMatch != null && screenName != 'Unknown') {
      screens.add(screenName);
    }
    
    // Detect component
    final componentMatch = atomPattern.firstMatch(content);
    final componentName = componentMatch?.group(1) ?? 'Unknown';
    if (componentMatch != null && screenMatch == null && componentName != 'Unknown') {
      components.add(componentName);
    }
    
    // Validate each line
    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];
      final lineNumber = i + 1;
      
      // Skip comments
      if (line.trim().startsWith('//') || line.trim().startsWith('/*')) {
        continue;
      }
      
      // Skip token definition files - they are allowed to define tokens
      final isTokenDefinitionFile = relativePath.contains('theme/colors.dart') ||
          relativePath.contains('theme/spacing.dart') ||
          relativePath.contains('theme/typography.dart') ||
          relativePath.contains('theme/radius.dart') ||
          relativePath.contains('theme/motion.dart') ||
          relativePath.contains('theme/elevation.dart');
      
      // 1. Check for hardcoded hex colors (skip in token definition files)
      if (!isTokenDefinitionFile && hexColorPattern.hasMatch(line) && !tokenColorPattern.hasMatch(line)) {
        violations.add(Violation(
          screen: screenName,
          component: componentName,
          rule: 'Token Usage - Colors',
          severity: 'error',
          message: 'Hardcoded hex color detected. Must use ColorScheme or ThemeExtension tokens.',
          file: relativePath,
          line: lineNumber,
          recommendedFix: 'Use AppColors.* or Theme.of(context).colorScheme.* instead',
        ));
      }
      
      // 2. Check for hardcoded spacing
      if (hardcodedSpacingPattern.hasMatch(line) && !tokenSpacingPattern.hasMatch(line)) {
        violations.add(Violation(
          screen: screenName,
          component: componentName,
          rule: 'Token Usage - Spacing',
          severity: 'error',
          message: 'Hardcoded EdgeInsets spacing detected. Must use spacing tokens.',
          file: relativePath,
          line: lineNumber,
          recommendedFix: 'Use AppSpacing.* values instead',
        ));
      }
      
      // 3. Check for hardcoded radius
      if (hardcodedRadiusPattern.hasMatch(line) && !tokenRadiusPattern.hasMatch(line)) {
        violations.add(Violation(
          screen: screenName,
          component: componentName,
          rule: 'Token Usage - Radius',
          severity: 'error',
          message: 'Hardcoded border radius detected. Must use radius tokens.',
          file: relativePath,
          line: lineNumber,
          recommendedFix: 'Use AppRadius.* values instead',
        ));
      }
      
      // 4. Check for hardcoded typography
      if (inlineTextStylePattern.hasMatch(line) && !tokenTypographyPattern.hasMatch(line)) {
        violations.add(Violation(
          screen: screenName,
          component: componentName,
          rule: 'Token Usage - Typography',
          severity: 'error',
          message: 'Inline TextStyle with hardcoded fontSize detected. Must use typography tokens.',
          file: relativePath,
          line: lineNumber,
          recommendedFix: 'Use AppTypography.* methods instead',
        ));
      }
      
      // 5. Check for hardcoded duration (only for UI animations, exclude API timeouts, cache TTLs)
      // Skip if it's in constants, API clients, or data sources (non-UI code)
      final isNonUICode = relativePath.contains('constants') ||
          relativePath.contains('api_client') ||
          relativePath.contains('datasource') ||
          relativePath.contains('database') ||
          relativePath.contains('storage') ||
          relativePath.contains('_service') ||
          relativePath.contains('_bloc.dart') ||
          line.contains('timeout') ||
          line.contains('TTL') ||
          line.contains('cache') ||
          line.contains('Duration(seconds:');
      
      if (!isNonUICode && hardcodedDurationPattern.hasMatch(line) && !tokenMotionPattern.hasMatch(line)) {
        violations.add(Violation(
          screen: screenName,
          component: componentName,
          rule: 'Token Usage - Motion',
          severity: 'warning',
          message: 'Hardcoded Duration detected. Should use motion tokens.',
          file: relativePath,
          line: lineNumber,
          recommendedFix: 'Use AppMotion.getDuration() instead',
        ));
      }
      
      // 6. Check for inline BoxDecoration
      if (inlineBoxDecorationPattern.hasMatch(line) && !tokenColorPattern.hasMatch(line)) {
        violations.add(Violation(
          screen: screenName,
          component: componentName,
          rule: 'Inline Styling',
          severity: 'error',
          message: 'Inline BoxDecoration with hardcoded color detected.',
          file: relativePath,
          line: lineNumber,
          recommendedFix: 'Extract to token-based helper or use theme colors',
        ));
      }
      
      // 7. Check for interactive widgets without Semantics
      if (interactiveWidgetPattern.hasMatch(line)) {
        // Check if Semantics is present in surrounding context (simplified check)
        final contextStart = (i - 10).clamp(0, lines.length);
        final contextEnd = (i + 10).clamp(0, lines.length);
        final context = lines.sublist(contextStart, contextEnd).join('\n');
        
        if (!semanticsPattern.hasMatch(context)) {
          violations.add(Violation(
            screen: screenName,
            component: componentName,
            rule: 'Accessibility - Semantics',
            severity: 'warning',
            message: 'Interactive widget may be missing Semantics label.',
            file: relativePath,
            line: lineNumber,
            recommendedFix: 'Wrap with Semantics(label: "...") for screen readers',
          ));
        }
      }
      
      // 8. Check for non-directional EdgeInsets
      if (line.contains('EdgeInsets.') && !line.contains('EdgeInsetsDirectional.') && 
          !line.contains('AppSpacing.')) {
        // Only flag if it's not using tokens
        if (hardcodedSpacingPattern.hasMatch(line)) {
          violations.add(Violation(
            screen: screenName,
            component: componentName,
            rule: 'Accessibility - RTL',
            severity: 'warning',
            message: 'Using EdgeInsets instead of EdgeInsetsDirectional may break RTL layout.',
            file: relativePath,
            line: lineNumber,
            recommendedFix: 'Use EdgeInsetsDirectional.* for RTL compatibility',
          ));
        }
      }
    }
    
    // 14. Check for chart token usage (file-level)
    if (flChartPattern.hasMatch(content)) {
      // Check if chart uses token colors
      if (chartColorPattern.hasMatch(content) && !tokenColorPattern.hasMatch(content)) {
        violations.add(Violation(
          screen: screenName,
          component: componentName,
          rule: 'Data Visualization - Colors',
          severity: 'error',
          message: 'Chart uses hardcoded colors. Must use token colors.',
          file: relativePath,
          line: 1,
          recommendedFix: 'Use AppColors.* tokens for chart colors',
        ));
      }
      
      if (chartRadiusPattern.hasMatch(content) && !tokenRadiusPattern.hasMatch(content)) {
        violations.add(Violation(
          screen: screenName,
          component: componentName,
          rule: 'Data Visualization - Radius',
          severity: 'error',
          message: 'Chart uses hardcoded border radius. Must use radius tokens.',
          file: relativePath,
          line: 1,
          recommendedFix: 'Use AppRadius.* tokens for chart radius',
        ));
      }
      
      // Check for empty state handling
      if (!content.contains('isEmpty') && !content.contains('empty') && 
          !content.contains('EmptyState')) {
        violations.add(Violation(
          screen: screenName,
          component: componentName,
          rule: 'Data Visualization - Empty State',
          severity: 'warning',
          message: 'Chart may be missing empty state handling.',
          file: relativePath,
          line: 1,
          recommendedFix: 'Add empty state handling for charts',
        ));
      }
    }
    
    // 15. Component hierarchy validation (file-level)
    await _validateComponentHierarchy(file, content, screenName, componentName);
    
    // 16. Check for AppConfig usage
    if (!appConfigPattern.hasMatch(content) && screenMatch != null) {
      violations.add(Violation(
        screen: screenName,
        component: componentName,
        rule: 'AppConfig Integration',
        severity: 'warning',
        message: 'Screen does not appear to use AppConfig for dynamic theming.',
        file: relativePath,
        line: 1,
        recommendedFix: 'Ensure theme uses DynamicTheme or ConfigService',
      ));
    }
    
    // 17. Check for navigation transitions
    if (navigationPattern.hasMatch(content) && !transitionPattern.hasMatch(content)) {
      violations.add(Violation(
        screen: screenName,
        component: componentName,
        rule: 'Navigation',
        severity: 'warning',
        message: 'Navigation transitions should be ≤350ms per design system.',
        file: relativePath,
        line: 1,
        recommendedFix: 'Use AppMotion tokens for navigation transitions',
      ));
    }
  }

  /// Validate component hierarchy
  Future<void> _validateComponentHierarchy(
    File file,
    String content,
    String screenName,
    String componentName,
  ) async {
    final relativePath = path.relative(file.path, from: projectRoot);
    
    // Check if component is in correct directory
    if (relativePath.contains('components/')) {
      // Components should be in components/ directory
      if (relativePath.contains('screens/') || relativePath.contains('features/')) {
        violations.add(Violation(
          screen: screenName,
          component: componentName,
          rule: 'Component Hierarchy',
          severity: 'warning',
          message: 'Component found in wrong directory structure.',
          file: relativePath,
          line: 1,
          recommendedFix: 'Move to appropriate components/ subdirectory',
        ));
      }
    }
    
    // Check for direct widget composition (simplified)
    // Screens should use components, not raw widgets
    if (screenName != 'Unknown' && !screenName.contains('Screen')) {
      // This is a simplified check - in reality, we'd need AST parsing
    }
  }

  /// Validate AppConfig integration
  Future<void> _validateAppConfig() async {
    final appConfigFile = File(path.join(projectRoot, 'lib/core/config/config_service.dart'));
    final reactResolverFile = File(path.join(projectRoot, 'lib/core/config/react_config_resolver.dart'));
    final dynamicThemeFile = File(path.join(projectRoot, 'lib/core/theme/dynamic_theme.dart'));
    
    if (!await appConfigFile.exists()) {
      violations.add(Violation(
        screen: 'AppConfig',
        component: 'ConfigService',
        rule: 'AppConfig Integration',
        severity: 'error',
        message: 'ConfigService not found. AppConfig integration required.',
        file: 'lib/core/config/config_service.dart',
        line: 1,
        recommendedFix: 'Implement ConfigService with AppConfig API integration',
      ));
    }
    
    if (!await reactResolverFile.exists()) {
      violations.add(Violation(
        screen: 'AppConfig',
        component: 'ReActConfigResolver',
        rule: 'AppConfig Integration',
        severity: 'error',
        message: 'ReActConfigResolver not found. Fallback mechanism required.',
        file: 'lib/core/config/react_config_resolver.dart',
        line: 1,
        recommendedFix: 'Implement ReActConfigResolver for API + MD fallback',
      ));
    }
    
    if (!await dynamicThemeFile.exists()) {
      violations.add(Violation(
        screen: 'AppConfig',
        component: 'DynamicTheme',
        rule: 'AppConfig Integration',
        severity: 'error',
        message: 'DynamicTheme not found. Dynamic theming required.',
        file: 'lib/core/theme/dynamic_theme.dart',
        line: 1,
        recommendedFix: 'Implement DynamicTheme for AppConfig-based theming',
      ));
    }
    
    // Check API endpoint
    final apiUrl = 'https://scoovapro-production.up.railway.app/api/v1/app-config/';
    try {
      final client = HttpClient();
      final request = await client.getUrl(Uri.parse(apiUrl));
      final response = await request.close();
      
      if (response.statusCode != 200) {
        violations.add(Violation(
          screen: 'AppConfig',
          component: 'API',
          rule: 'AppConfig Integration',
          severity: 'warning',
          message: 'AppConfig API returned status ${response.statusCode}. Fallback should be used.',
          file: 'API',
          line: 0,
          recommendedFix: 'Ensure fallback to Scoova_Design_System_Flutter_v2_5.md tokens',
        ));
      }
      client.close();
    } catch (e) {
      violations.add(Violation(
        screen: 'AppConfig',
        component: 'API',
        rule: 'AppConfig Integration',
        severity: 'warning',
        message: 'AppConfig API unavailable: $e. Fallback mechanism should activate.',
        file: 'API',
        line: 0,
        recommendedFix: 'Verify fallback to Scoova_Design_System_Flutter_v2_5.md tokens works correctly',
      ));
    }
  }

  /// Generate summary statistics
  Map<String, dynamic> _generateSummary() {
    final errors = violations.where((v) => v.severity == 'error').length;
    final warnings = violations.where((v) => v.severity == 'warning').length;
    
    final rules = <String, int>{};
    for (final violation in violations) {
      rules[violation.rule] = (rules[violation.rule] ?? 0) + 1;
    }
    
    return {
      'totalViolations': violations.length,
      'errors': errors,
      'warnings': warnings,
      'screensCount': screens.length,
      'componentsCount': components.length,
      'violationsByRule': rules,
    };
  }
}

/// Main entry point
Future<void> main(List<String> args) async {
  final scriptDir = path.dirname(Platform.script.toFilePath());
  final projectRoot = path.normalize(path.join(scriptDir, '..'));
  
  print('📱 Scoova Design System v2.5 Validator\n');
  print('Project root: $projectRoot\n');
  
  final validator = DesignSystemValidator(projectRoot);
  final report = await validator.validate();
  
  // Print summary
  print('\n📊 Validation Summary:');
  print('  Total Violations: ${report.summary['totalViolations']}');
  print('  Errors: ${report.summary['errors']}');
  print('  Warnings: ${report.summary['warnings']}');
  print('  Screens Found: ${report.screens.length}');
  print('  Components Found: ${report.components.length}');
  
  print('\n📋 Violations by Rule:');
  final rules = report.summary['violationsByRule'] as Map<String, dynamic>;
  rules.forEach((rule, count) {
    print('  $rule: $count');
  });
  
  // Save JSON report
  final reportFile = File(path.join(projectRoot, 'design_system_validation_report.json'));
  await reportFile.writeAsString(
    const JsonEncoder.withIndent('  ').convert(report.toJson()),
  );
  
  print('\n✅ Report saved to: ${reportFile.path}');
  
  // Generate markdown summary
  await _generateMarkdownSummary(report, projectRoot);
  
  // Exit with error code if there are errors
  if (report.summary['errors'] > 0) {
    exit(1);
  }
}

/// Generate markdown summary
Future<void> _generateMarkdownSummary(ValidationReport report, String projectRoot) async {
  final buffer = StringBuffer();
  
  buffer.writeln('# Design System v2.5 Validation Report');
  buffer.writeln();
  buffer.writeln('**Generated:** ${report.timestamp}');
  buffer.writeln();
  
  buffer.writeln('## Summary');
  buffer.writeln();
  buffer.writeln('- **Total Violations:** ${report.summary['totalViolations']}');
  buffer.writeln('- **Errors:** ${report.summary['errors']}');
  buffer.writeln('- **Warnings:** ${report.summary['warnings']}');
  buffer.writeln('- **Screens:** ${report.screens.length}');
  buffer.writeln('- **Components:** ${report.components.length}');
  buffer.writeln();
  
  buffer.writeln('## Violations by Rule');
  buffer.writeln();
  final rules = report.summary['violationsByRule'] as Map<String, dynamic>;
  rules.forEach((rule, count) {
    buffer.writeln('- **$rule:** $count');
  });
  buffer.writeln();
  
  // Group violations by rule
  final violationsByRule = <String, List<Violation>>{};
  for (final violation in report.violations) {
    violationsByRule.putIfAbsent(violation.rule, () => []).add(violation);
  }
  
  buffer.writeln('## Detailed Violations');
  buffer.writeln();
  
  for (final entry in violationsByRule.entries) {
    buffer.writeln('### ${entry.key}');
    buffer.writeln();
    
    for (final violation in entry.value) {
      buffer.writeln('#### ${violation.severity.toUpperCase()}: ${violation.component}');
      buffer.writeln();
      buffer.writeln('- **Screen:** ${violation.screen}');
      buffer.writeln('- **File:** `${violation.file}`');
      buffer.writeln('- **Line:** ${violation.line}');
      buffer.writeln('- **Message:** ${violation.message}');
      if (violation.recommendedFix != null) {
        buffer.writeln('- **Fix:** ${violation.recommendedFix}');
      }
      buffer.writeln();
    }
  }
  
  // Save markdown report
  final markdownFile = File(path.join(projectRoot, 'design_system_validation_report.md'));
  await markdownFile.writeAsString(buffer.toString());
  
  print('📄 Markdown summary saved to: ${markdownFile.path}');
}

