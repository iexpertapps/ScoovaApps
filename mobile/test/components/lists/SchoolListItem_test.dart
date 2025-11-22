import 'package:flutter_test/flutter_test.dart';
import 'package:scoova_mobile/components/lists/SchoolListItem.dart';
import 'package:scoova_mobile/domain/models/school_model.dart';
import 'package:flutter/material.dart';

void main() {
  group('SchoolListItem', () {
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
            body: SchoolListItem(school: exampleSchool),
          ),
        ),
      );

      expect(find.text('Test School'), findsOneWidget);
    });
  });
}

