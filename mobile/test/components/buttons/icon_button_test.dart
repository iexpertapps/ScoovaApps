import 'package:flutter_test/flutter_test.dart';
import 'package:scoova_mobile/components/buttons/icon_button.dart';
import 'package:flutter/material.dart';

void main() {
  group('AppIconButton', () {
    testWidgets('renders with icon', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppIconButton(icon: Icons.favorite),
          ),
        ),
      );

      expect(find.byIcon(Icons.favorite), findsOneWidget);
    });

    testWidgets('calls onPressed when tapped', (WidgetTester tester) async {
      bool wasPressed = false;
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppIconButton(
              icon: Icons.favorite,
              onPressed: () {
                wasPressed = true;
              },
            ),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.favorite));
      await tester.pump();

      expect(wasPressed, isTrue);
    });

    testWidgets('shows disabled state when onPressed is null', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppIconButton(
              icon: Icons.favorite,
              onPressed: null,
            ),
          ),
        ),
      );

      expect(find.byType(Opacity), findsOneWidget);
    });

    // Add more tests for tooltip, custom colors, etc.
  });
}

