#!/usr/bin/env dart
// Environment Configuration Checker
// Run with: dart scripts/check_environment.dart

import 'dart:io';

void main() {
  print('🔍 Checking Environment Configuration...\n');

  final requiredVars = {
    'API_BASE_URL': 'API base URL for backend',
    'STRIPE_PUBLISHABLE_KEY': 'Stripe publishable key for payments',
    'GOOGLE_CLIENT_ID': 'Google OAuth client ID',
    'APPLE_CLIENT_ID': 'Apple OAuth client ID',
  };

  final optionalVars = {
    'FIREBASE_PROJECT_ID': 'Firebase project ID',
  };

  print('📋 Required Environment Variables:\n');
  var allRequiredPresent = true;

  for (var entry in requiredVars.entries) {
    final value = Platform.environment[entry.key];
    if (value != null && value.isNotEmpty && !value.contains('your-')) {
      print('  ✅ ${entry.key}: ${maskSensitive(entry.key, value)}');
    } else {
      print('  ❌ ${entry.key}: NOT SET - ${entry.value}');
      allRequiredPresent = false;
    }
  }

  print('\n📋 Optional Environment Variables:\n');

  for (var entry in optionalVars.entries) {
    final value = Platform.environment[entry.key];
    if (value != null && value.isNotEmpty && !value.contains('your-')) {
      print('  ✅ ${entry.key}: ${maskSensitive(entry.key, value)}');
    } else {
      print('  ⚠️  ${entry.key}: NOT SET - ${entry.value}');
    }
  }

  print('\n${'=' * 60}');

  if (allRequiredPresent) {
    print('✅ All required environment variables are set!');
    print('\n💡 To run the app with these variables, use:');
    print('   flutter run --dart-define=API_BASE_URL=...');
  } else {
    print('❌ Some required environment variables are missing!');
    print('\n💡 Set them using --dart-define flags when running:');
    print('   flutter run \\');
    print('     --dart-define=API_BASE_URL=your-url \\');
    print('     --dart-define=STRIPE_PUBLISHABLE_KEY=your-key \\');
    print('     --dart-define=GOOGLE_CLIENT_ID=your-id \\');
    print('     --dart-define=APPLE_CLIENT_ID=your-id');
  }

  print(
      '\n📝 See INTEGRATION_TESTING_GUIDE.md for detailed setup instructions.');
}

String maskSensitive(String key, String value) {
  if (key.contains('KEY') || key.contains('SECRET') || key.contains('TOKEN')) {
    if (value.length > 8) {
      return '${value.substring(0, 4)}...${value.substring(value.length - 4)}';
    }
    return '***';
  }
  return value;
}
