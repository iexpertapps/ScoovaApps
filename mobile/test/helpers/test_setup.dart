import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:scoova_mobile/core/di/injection.dart';

/// Initialize GetIt with real dependencies for testing
/// This allows tests to use live APIs instead of mocks
Future<void> setupTestDependencies() async {
  // Initialize test binding for plugins
  TestWidgetsFlutterBinding.ensureInitialized();

  // Set mock initial values for SharedPreferences
  SharedPreferences.setMockInitialValues({});

  // Always reset GetIt instance before setting up dependencies
  // This ensures clean state between tests
  try {
    await GetIt.instance.reset();
  } catch (e) {
    // GetIt might not be initialized yet, which is fine
    // We'll initialize it with configureDependencies
  }

  // Now call the main configureDependencies to register all features
  // This will register SharedPreferences, FlutterSecureStorage, and all other dependencies
  await configureDependencies();
}

/// Clean up after tests
Future<void> tearDownTestDependencies() async {
  // Always reset GetIt to ensure clean state for next test
  try {
    await GetIt.instance.reset();
  } catch (e) {
    // Ignore errors if GetIt is already reset or not initialized
  }
}
