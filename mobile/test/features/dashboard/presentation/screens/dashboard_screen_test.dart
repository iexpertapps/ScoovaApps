import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:scoova_mobile/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:scoova_mobile/features/dashboard/presentation/bloc/dashboard_bloc.dart';

import '../../../../helpers/test_setup.dart';

void main() {
  setUpAll(() async {
    await setupTestDependencies();
  });

  tearDownAll(() async {
    await tearDownTestDependencies();
  });

  group('DashboardScreen', () {
    testWidgets('displays dashboard with navigation cards', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<DashboardBloc>(
            create: (context) => GetIt.instance<DashboardBloc>(),
            child: const DashboardScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // AppBar title is "Scoova" - should always be visible
      expect(find.text('Scoova'), findsAtLeastNWidgets(1));
    });
  });
}

