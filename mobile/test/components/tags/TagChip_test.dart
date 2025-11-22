import 'package:flutter_test/flutter_test.dart';
import 'package:scoova_mobile/components/tags/TagChip.dart';
import 'package:flutter/material.dart';

void main() {
  group('TagChip (AppChip)', () {
    testWidgets('renders with label', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppChip(label: 'Filter'),
          ),
        ),
      );

      expect(find.text('Filter'), findsOneWidget);
    });
  });
}

