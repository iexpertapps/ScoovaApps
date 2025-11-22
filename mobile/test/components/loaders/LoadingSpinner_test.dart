import 'package:flutter_test/flutter_test.dart';
import 'package:scoova_mobile/components/loaders/LoadingSpinner.dart';
import 'package:flutter/material.dart';

void main() {
  group('LoadingSpinner (AppLoader)', () {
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
  });
}

