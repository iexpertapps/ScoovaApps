import 'package:flutter_test/flutter_test.dart';
import 'package:scoova_mobile/components/badges/app_badge.dart';
import 'package:flutter/material.dart';

void main() {
  group('AppBadge', () {
    testWidgets('renders with label', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppBadge(label: 'New'),
          ),
        ),
      );

      expect(find.text('New'), findsOneWidget);
    });

    testWidgets('renders with different variants', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                AppBadge(label: 'Primary', variant: BadgeVariant.primary),
                AppBadge(label: 'Success', variant: BadgeVariant.success),
                AppBadge(label: 'Error', variant: BadgeVariant.error),
                AppBadge(label: 'Warning', variant: BadgeVariant.warning),
                AppBadge(label: 'Neutral', variant: BadgeVariant.neutral),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Primary'), findsOneWidget);
      expect(find.text('Success'), findsOneWidget);
      expect(find.text('Error'), findsOneWidget);
      expect(find.text('Warning'), findsOneWidget);
      expect(find.text('Neutral'), findsOneWidget);
    });

    // Add more tests for styling, colors, etc.
  });
}

