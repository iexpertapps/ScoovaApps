import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart' hide Badge;
import 'package:scoova_mobile/components/tags/Badge.dart';

void main() {
  group('Badge', () {
    testWidgets('renders with label', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Badge(label: 'New'),
          ),
        ),
      );

      expect(find.text('New'), findsOneWidget);
    });
  });
}

