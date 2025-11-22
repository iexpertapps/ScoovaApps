import 'package:flutter_test/flutter_test.dart';
import 'package:scoova_mobile/components/loaders/CardSkeleton.dart';
import 'package:flutter/material.dart';

void main() {
  group('CardSkeleton', () {
    testWidgets('renders skeleton card', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CardSkeleton(),
          ),
        ),
      );

      expect(find.byType(CardSkeleton), findsOneWidget);
    });
  });
}

