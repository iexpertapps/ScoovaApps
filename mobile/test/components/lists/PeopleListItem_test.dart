import 'package:flutter_test/flutter_test.dart';
import 'package:scoova_mobile/components/lists/PeopleListItem.dart';
import 'package:flutter/material.dart';

void main() {
  group('PeopleListItem', () {
    testWidgets('renders person name', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PeopleListItem(name: 'John Doe'),
          ),
        ),
      );

      expect(find.text('John Doe'), findsOneWidget);
    });
  });
}

