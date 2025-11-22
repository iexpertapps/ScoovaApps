import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:scoova_mobile/features/schools/presentation/screens/school_profile_screen.dart';
import 'package:scoova_mobile/features/schools/presentation/bloc/school_bloc.dart';

import '../../../../helpers/test_setup.dart';

void main() {
  setUpAll(() async {
    await setupTestDependencies();
  });

  tearDownAll(() async {
    await tearDownTestDependencies();
  });

  group('SchoolProfileScreen', () {
    testWidgets('displays school profile screen', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider(
            create: (context) => GetIt.instance<SchoolBloc>(),
            child: const SchoolProfileScreen(schoolId: '1'),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify AppBar title
      expect(find.text('School Profile'), findsOneWidget);
    });
  });
}

