import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:scoova_mobile/features/admin/presentation/screens/admin_dashboard_screen.dart';
import 'package:scoova_mobile/features/admin/presentation/bloc/admin_bloc.dart';

import '../../../../helpers/test_setup.dart';

void main() {
  setUpAll(() async {
    await setupTestDependencies();
  });

  tearDownAll(() async {
    await tearDownTestDependencies();
  });

  group('AdminDashboardScreen', () {
    testWidgets('displays admin dashboard', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider(
            create: (context) => GetIt.instance<AdminBloc>(),
            child: const AdminDashboardScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // "Admin Dashboard" appears in AppBar title and body text
      expect(find.text('Admin Dashboard'), findsWidgets);
    });
  });
}

