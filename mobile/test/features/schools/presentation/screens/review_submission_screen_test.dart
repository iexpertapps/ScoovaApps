import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:scoova_mobile/features/schools/presentation/screens/review_submission_screen.dart';
import 'package:scoova_mobile/features/schools/presentation/bloc/school_bloc.dart';

import '../../../../helpers/test_setup.dart';

void main() {
  setUpAll(() async {
    await setupTestDependencies();
  });

  tearDownAll(() async {
    await tearDownTestDependencies();
  });

  group('ReviewSubmissionScreen', () {
    testWidgets('displays review submission form', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider(
            create: (context) => GetIt.instance<SchoolBloc>(),
            child: const ReviewSubmissionScreen(schoolId: '1'),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify form is displayed
      expect(find.text('Submit Review'), findsOneWidget);
    });
  });
}

