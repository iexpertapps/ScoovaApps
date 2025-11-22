import 'package:flutter_test/flutter_test.dart';
import 'package:scoova_mobile/components/cards/school_card.dart';
import 'package:scoova_mobile/domain/models/school_model.dart';
import 'package:flutter/material.dart';

void main() {
  group('SchoolCard', () {
    final exampleSchool = SchoolModel(
      id: '1',
      name: 'Test School',
      city: 'London',
      country: 'UK',
      programs: [],
      facilities: [],
    );

    testWidgets('renders school name', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SchoolCard(school: exampleSchool),
          ),
        ),
      );

      expect(find.text('Test School'), findsOneWidget);
    });

    testWidgets('calls onTap when tapped', (WidgetTester tester) async {
      bool wasTapped = false;
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SchoolCard(
              school: exampleSchool,
              onTap: () {
                wasTapped = true;
              },
            ),
          ),
        ),
      );

      await tester.tap(find.text('Test School'));
      await tester.pump();

      expect(wasTapped, isTrue);
    });
  });
}

