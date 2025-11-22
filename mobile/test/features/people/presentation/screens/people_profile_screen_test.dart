import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:scoova_mobile/features/people/presentation/screens/people_profile_screen.dart';
import 'package:scoova_mobile/features/people/presentation/bloc/people_bloc.dart';

import '../../../../helpers/test_setup.dart';

void main() {
  setUpAll(() async {
    await setupTestDependencies();
  });

  tearDownAll(() async {
    await tearDownTestDependencies();
  });

  group('PeopleProfileScreen', () {
    testWidgets('displays people profile screen', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider(
            create: (context) => GetIt.instance<PeopleBloc>(),
            child: const PeopleProfileScreen(personId: '1'),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify AppBar title
      expect(find.text('Person Profile'), findsOneWidget);
    });
  });
}

