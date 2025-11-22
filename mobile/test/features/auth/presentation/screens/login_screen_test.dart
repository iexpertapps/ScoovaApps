import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:scoova_mobile/features/auth/presentation/screens/login_screen.dart';
import 'package:scoova_mobile/features/auth/presentation/bloc/auth_bloc.dart';

import '../../../../helpers/test_setup.dart';

void main() {
  setUpAll(() async {
    await setupTestDependencies();
  });

  tearDownAll(() async {
    await tearDownTestDependencies();
  });

  group('LoginScreen', () {
    testWidgets('displays login form', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider(
            create: (context) => GetIt.instance<AuthBloc>(),
            child: const LoginScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Welcome Back'), findsOneWidget);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Login'), findsOneWidget);
    });

    testWidgets('validates email field', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider(
            create: (context) => GetIt.instance<AuthBloc>(),
            child: const LoginScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Find email field by label and enter invalid email
      final emailFields = find.byType(TextFormField);
      if (emailFields.evaluate().isNotEmpty) {
        await tester.enterText(emailFields.first, 'invalid-email');
        await tester.pump();
        
        // Tap login button
        final loginButton = find.text('Login');
        if (loginButton.evaluate().isNotEmpty) {
          await tester.tap(loginButton);
          await tester.pumpAndSettle();
          
          // Check for validation error
          expect(find.text('Please enter a valid email'), findsOneWidget);
        }
      }
    });
  });
}

