import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:scoova_mobile/main.dart' as app;

/// Main integration test entry point
/// This file initializes the app for integration testing
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Scoova App Integration Tests', () {
    testWidgets('App launches successfully', (WidgetTester tester) async {
      // Start the app
      app.main();
      await tester.pumpAndSettle();

      // Verify app is running
      expect(find.byType(MaterialApp), findsOneWidget);
    });
  });
}

