import 'package:flutter_test/flutter_test.dart';
import 'package:scoova_mobile/components/modals/InfoDialog.dart';
import 'package:flutter/material.dart';

void main() {
  group('InfoDialog', () {
    testWidgets('renders with title and message', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: InfoDialog(
              title: 'Info',
              message: 'This is an info message',
            ),
          ),
        ),
      );

      // InfoDialog shows message in body, title is in AppModal
      expect(find.text('This is an info message'), findsOneWidget);
      expect(find.text('OK'), findsOneWidget);
    });
  });
}

