import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:scoova_mobile/features/surveys/presentation/screens/survey_management_screen.dart';
import 'package:scoova_mobile/features/surveys/presentation/bloc/survey_bloc.dart';

import '../../../../helpers/test_setup.dart';

void main() {
  setUpAll(() async {
    await setupTestDependencies();
  });

  tearDownAll(() async {
    await tearDownTestDependencies();
  });

  group('SurveyManagementScreen', () {
    testWidgets('displays survey management screen', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider(
            create: (context) => GetIt.instance<SurveyBloc>(),
            child: const SurveyManagementScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify screen content
      expect(find.text('Surveys'), findsOneWidget);
      expect(find.text('Survey Management'), findsOneWidget);
    });
  });
}

