import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scoova_mobile/components/buttons/primary_button.dart';

void main() {
  testWidgets('PrimaryButton displays label correctly', (WidgetTester tester) async {
    // Arrange
    const label = 'Test Button';
    bool wasPressed = false;

    // Act
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PrimaryButton(
            label: label,
            onPressed: () {
              wasPressed = true;
            },
          ),
        ),
      ),
    );

    // Assert
    expect(find.text(label), findsOneWidget);
    expect(wasPressed, false);
  });

  testWidgets('PrimaryButton calls onPressed when tapped', (WidgetTester tester) async {
    // Arrange
    bool wasPressed = false;

    // Act
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PrimaryButton(
            label: 'Test',
            onPressed: () {
              wasPressed = true;
            },
          ),
        ),
      ),
    );

    await tester.tap(find.byType(PrimaryButton));
    await tester.pump();

    // Assert
    expect(wasPressed, true);
  });

  testWidgets('PrimaryButton is disabled when onPressed is null', (WidgetTester tester) async {
    // Act
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: PrimaryButton(
            label: 'Disabled',
            onPressed: null,
          ),
        ),
      ),
    );

    // Assert
    final button = tester.widget<PrimaryButton>(find.byType(PrimaryButton));
    expect(button.onPressed, isNull);
  });
}

