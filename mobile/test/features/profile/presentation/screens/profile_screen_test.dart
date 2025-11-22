import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:scoova_mobile/features/profile/presentation/screens/profile_screen.dart';
import 'package:scoova_mobile/features/auth/presentation/bloc/auth_bloc.dart';

import '../../../../helpers/test_setup.dart';

void main() {
  setUpAll(() async {
    await setupTestDependencies();
  });

  tearDownAll(() async {
    await tearDownTestDependencies();
  });

  group('ProfileScreen', () {
    testWidgets('displays profile screen', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider(
            create: (context) => GetIt.instance<AuthBloc>(),
            child: const ProfileScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify AppBar title
      expect(find.text('Profile'), findsOneWidget);
    });
  });
}

