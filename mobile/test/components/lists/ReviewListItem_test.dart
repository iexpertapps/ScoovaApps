import 'package:flutter_test/flutter_test.dart';
import 'package:scoova_mobile/components/lists/ReviewListItem.dart';
import 'package:scoova_mobile/domain/models/review_model.dart';
import 'package:flutter/material.dart';

void main() {
  group('ReviewListItem', () {
    final exampleReview = ReviewModel(
      id: '1',
      schoolId: '1',
      userType: 'Student',
      reviewType: 'school',
      rating: 4,
      status: 'published',
      createdAt: DateTime.now(),
    );

    testWidgets('renders review type', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ReviewListItem(review: exampleReview),
          ),
        ),
      );

      expect(find.text('SCHOOL'), findsOneWidget);
    });
  });
}

