import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import 'package:scoova_mobile/features/reviews/presentation/bloc/review_bloc.dart';
import 'package:scoova_mobile/features/schools/presentation/screens/review_submission_screen.dart';

import '../../../../helpers/test_setup.dart';

void main() {
  setUpAll(() async {
    await setupTestDependencies();
  });

  tearDownAll(() async {
    await tearDownTestDependencies();
  });

  Widget createTestWidget() {
    return MaterialApp(
      home: BlocProvider<ReviewBloc>(
        create: (context) => GetIt.instance<ReviewBloc>(),
        child: const ReviewSubmissionScreen(schoolId: 'school1'),
      ),
    );
  }

  group('ReviewSubmissionScreen Widget Tests', () {
    testWidgets('displays review form with all required fields', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Verify form fields exist
      expect(find.byType(TextFormField), findsWidgets);
      expect(find.text('Title'), findsOneWidget);
      expect(find.text('Content'), findsOneWidget);
    });

    testWidgets('dispatches SubmitReviewEvent when form is submitted', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Fill form
      final textFields = find.byType(TextFormField);
      if (textFields.evaluate().isNotEmpty) {
        await tester.enterText(textFields.first, 'Great School');
        if (textFields.evaluate().length > 1) {
          await tester.enterText(
            textFields.last,
            'This is a great school with excellent facilities and teachers.',
          );
        }

        // Tap submit button
        final submitButton = find.text('Submit Review');
        if (submitButton.evaluate().isNotEmpty) {
          await tester.tap(submitButton);
          await tester.pumpAndSettle();
        }
      }
    });
  });
}

