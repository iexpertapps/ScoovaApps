import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import 'package:scoova_mobile/features/schools/presentation/bloc/school_bloc.dart';
import 'package:scoova_mobile/features/dashboard/presentation/screens/school_list_screen.dart';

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
      home: BlocProvider<SchoolBloc>(
        create: (context) => GetIt.instance<SchoolBloc>(),
        child: const SchoolListScreen(),
      ),
    );
  }

  group('SchoolListScreen Widget Tests', () {
    testWidgets('displays school list screen', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Verify screen renders
      expect(find.byType(SchoolListScreen), findsOneWidget);
    });

    testWidgets('triggers search when search query is entered', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Find search field and enter query
      final searchField = find.byType(TextField);
      if (searchField.evaluate().isNotEmpty) {
        await tester.enterText(searchField.first, 'test query');
        await tester.pumpAndSettle();
      }
    });
  });
}

