import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:scoova_mobile/features/auth/presentation/screens/registration_screen.dart';
import 'package:scoova_mobile/features/auth/presentation/bloc/auth_bloc.dart';

import '../../../../helpers/test_setup.dart';

void main() {
  setUpAll(() async {
    await setupTestDependencies();
  });

  tearDownAll(() async {
    await tearDownTestDependencies();
  });

  group('RegistrationScreen', () {
    testWidgets('displays registration form', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider(
            create: (context) => GetIt.instance<AuthBloc>(),
            child: const RegistrationScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Create Account'), findsOneWidget);
      expect(find.text('First Name'), findsOneWidget);
      expect(find.text('Last Name'), findsOneWidget);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Register'), findsOneWidget);
    });

    testWidgets('validates required fields', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider(
            create: (context) => GetIt.instance<AuthBloc>(),
            child: const RegistrationScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Tap register button without filling fields
      final registerButton = find.text('Register');
      if (registerButton.evaluate().isNotEmpty) {
        await tester.tap(registerButton);
        await tester.pumpAndSettle();

        // Should show validation errors
        expect(find.text('Please enter your first name'), findsOneWidget);
      }
    });
  });
}

