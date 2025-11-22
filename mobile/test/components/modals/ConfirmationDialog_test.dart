import 'package:flutter_test/flutter_test.dart';
import 'package:scoova_mobile/components/modals/ConfirmationDialog.dart';
import 'package:flutter/material.dart';

void main() {
  group('ConfirmationDialog (AppConfirmDialog)', () {
    testWidgets('renders with title and message', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => AppConfirmDialog(
                title: 'Confirm',
                message: 'Are you sure?',
                onConfirm: () {},
                onCancel: () {},
              ),
            ),
          ),
        ),
      );

      // "Confirm" appears in title and button text
      expect(find.text('Confirm'), findsWidgets);
      expect(find.text('Are you sure?'), findsOneWidget);
    });
  });
}

