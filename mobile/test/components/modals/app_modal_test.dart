import 'package:flutter_test/flutter_test.dart';
import 'package:scoova_mobile/components/modals/app_modal.dart';
import 'package:flutter/material.dart';

void main() {
  group('AppModal', () {
    testWidgets('renders with title and child', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppModal(
              title: 'Test Modal',
              child: Text('Modal Content'),
            ),
          ),
        ),
      );

      expect(find.text('Test Modal'), findsOneWidget);
      expect(find.text('Modal Content'), findsOneWidget);
    });

    testWidgets('renders without title', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppModal(
              child: Text('Modal Content'),
            ),
          ),
        ),
      );

      expect(find.text('Modal Content'), findsOneWidget);
    });

    // Note: Testing showBottomSheet and showDialog requires more complex setup
    // with MaterialApp context. These would be integration tests.

    // Add more tests for onDismiss, showHandle, etc.
  });

  group('AppConfirmDialog', () {
    testWidgets('renders with title and message', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppConfirmDialog(
              title: 'Confirm',
              message: 'Are you sure?',
            ),
          ),
        ),
      );

      // "Confirm" appears in title and button text
      expect(find.text('Confirm'), findsWidgets);
      expect(find.text('Are you sure?'), findsOneWidget);
    });

    testWidgets('renders with custom button text', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppConfirmDialog(
              title: 'Confirm',
              message: 'Are you sure?',
              confirmText: 'Yes',
              cancelText: 'No',
            ),
          ),
        ),
      );

      expect(find.text('Yes'), findsOneWidget);
      expect(find.text('No'), findsOneWidget);
    });

    // Add more tests for onConfirm, onCancel callbacks, etc.
  });
}

