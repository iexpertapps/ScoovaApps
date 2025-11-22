import 'package:flutter_test/flutter_test.dart';
import 'package:scoova_mobile/components/inputs/PasswordInput.dart';
import 'package:flutter/material.dart';

void main() {
  group('PasswordInput', () {
    testWidgets('renders with label', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PasswordInput(label: 'Password'),
          ),
        ),
      );

      expect(find.text('Password'), findsOneWidget);
    });

    testWidgets('obscures text', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PasswordInput(label: 'Password'),
          ),
        ),
      );

      final textField = tester.widget<TextField>(find.byType(TextField));
      expect(textField.obscureText, isTrue);
    });
  });
}

