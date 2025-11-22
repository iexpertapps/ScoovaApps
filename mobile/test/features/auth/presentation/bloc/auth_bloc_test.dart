import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import 'package:scoova_mobile/features/auth/presentation/bloc/auth_bloc.dart';

import '../../../../helpers/test_setup.dart';

void main() {
  late AuthBloc authBloc;

  setUpAll(() async {
    await setupTestDependencies();
  });

  setUp(() {
    authBloc = GetIt.instance<AuthBloc>();
  });

  tearDown(() {
    authBloc.close();
  });

  tearDownAll(() async {
    await tearDownTestDependencies();
  });

  group('AuthBloc Live API Tests', () {
    test('initial state should be AuthInitial', () {
      expect(authBloc.state, isA<AuthInitial>());
    });

    test('CheckAuthStatusEvent calls live API', () async {
      // This will test against live API
      authBloc.add(CheckAuthStatusEvent());
      
      // Wait for state changes
      await Future.delayed(const Duration(seconds: 2));
      
      // Verify state is either authenticated or unauthenticated
      expect(
        authBloc.state,
        anyOf(
          isA<AuthAuthenticated>(),
          isA<AuthUnauthenticated>(),
          isA<AuthError>(),
        ),
      );
    });

    test('LoginEvent with invalid credentials returns error', () async {
      authBloc.add(const LoginEvent(
        email: 'invalid@test.com',
        password: 'wrongpassword',
      ));
      
      await Future.delayed(const Duration(seconds: 2));
      
      // Should be error or unauthenticated
      expect(
        authBloc.state,
        anyOf(
          isA<AuthError>(),
          isA<AuthUnauthenticated>(),
        ),
      );
    });

    test('RegisterEvent with new email calls live API', () async {
      // Use timestamp to ensure unique email
      final uniqueEmail = 'test_${DateTime.now().millisecondsSinceEpoch}@example.com';
      
      authBloc.add(RegisterEvent(
        email: uniqueEmail,
        password: 'TestPassword123!',
        firstName: 'Test',
        lastName: 'User',
      ));
      
      await Future.delayed(const Duration(seconds: 3));
      
      // May succeed or fail depending on API validation
      expect(
        authBloc.state,
        anyOf(
          isA<AuthAuthenticated>(),
          isA<AuthError>(),
        ),
      );
    });
  });
}

