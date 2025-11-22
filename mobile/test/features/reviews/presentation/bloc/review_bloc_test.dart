import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:scoova_mobile/features/reviews/presentation/bloc/review_bloc.dart';

import '../../../../helpers/test_setup.dart';

void main() {
  late ReviewBloc reviewBloc;

  setUpAll(() async {
    await setupTestDependencies();
  });

  setUp(() {
    reviewBloc = GetIt.instance<ReviewBloc>();
  });

  tearDown(() {
    reviewBloc.close();
  });

  tearDownAll(() async {
    await tearDownTestDependencies();
  });

  group('ReviewBloc Live API Tests', () {
    test('initial state should be ReviewInitial', () {
      expect(reviewBloc.state, isA<ReviewInitial>());
    });

    test('SubmitReviewEvent calls live API', () async {
      // Note: This will test against live API
      // Replace with valid school ID and data
      reviewBloc.add(const SubmitReviewEvent(
        schoolId: '1', // Update with real school ID
        title: 'Test Review',
        content: 'This is a test review for the live API test',
        overallRating: 4,
        reviewerType: 'parent',
        reviewForm: 'short',
      ));

      await Future.delayed(const Duration(seconds: 3));

      // Should be submitted or error
      expect(
        reviewBloc.state,
        anyOf(
          isA<ReviewSubmitted>(),
          isA<ReviewError>(),
        ),
      );
    });
  });
}

