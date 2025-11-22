import 'package:flutter_test/flutter_test.dart';
import 'package:scoova_mobile/components/cards/review_card.dart';
import 'package:scoova_mobile/domain/models/review_model.dart';
import 'package:flutter/material.dart';

void main() {
  group('ReviewCard', () {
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
            body: ReviewCard(review: exampleReview),
          ),
        ),
      );

      expect(find.text('SCHOOL'), findsOneWidget);
    });

    testWidgets('shows locked overlay when isLocked is true', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ReviewCard(
              review: exampleReview,
              isLocked: true,
            ),
          ),
        ),
      );

      expect(find.text('Subscribe to view full review'), findsOneWidget);
    });
  });
}

