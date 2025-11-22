import 'package:flutter_test/flutter_test.dart';
import 'package:scoova_mobile/components/loaders/app_loader.dart';
import 'package:flutter/material.dart';

void main() {
  group('AppLoader', () {
    testWidgets('renders CircularProgressIndicator', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppLoader(),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('renders with custom size', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppLoader(size: 48.0),
          ),
        ),
      );

      final loader = tester.widget<SizedBox>(find.byType(SizedBox).first);
      expect(loader.width, equals(48.0));
      expect(loader.height, equals(48.0));
    });

    testWidgets('renders with custom color', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppLoader(color: Colors.red),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    // Add more tests for full screen loader, etc.
  });
}

