import 'package:flutter_test/flutter_test.dart';
import 'package:scoova_mobile/components/cards/people_card.dart';
import 'package:flutter/material.dart';

void main() {
  group('PeopleCard', () {
    testWidgets('renders person name', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PeopleCard(name: 'John Doe'),
          ),
        ),
      );

      expect(find.text('John Doe'), findsOneWidget);
    });

    testWidgets('renders role when provided', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PeopleCard(
              name: 'John Doe',
              role: 'Principal',
            ),
          ),
        ),
      );

      expect(find.text('Principal'), findsOneWidget);
    });
  });
}

