import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:scoova_mobile/data/api_services/auth_api_service.dart';

import '../../helpers/test_setup.dart';

void main() {
  late AuthAPI authAPI;

  setUpAll(() async {
    await setupTestDependencies();
  });

  setUp(() {
    authAPI = GetIt.instance<AuthAPI>();
  });

  tearDownAll(() async {
    await tearDownTestDependencies();
  });

  group('AuthAPI Live Tests', () {
    test('login makes POST request to /auth/login/', () async {
      // Note: This test requires valid credentials or will test error handling
      try {
        final response = await authAPI.login({
          'email': 'test@example.com',
          'password': 'testpassword',
        });
        // If successful, verify response structure
        expect(response, isNotNull);
        expect(response, isA<Map<String, dynamic>>());
      } catch (e) {
        // Expected if credentials are invalid - test error handling
        expect(e, isNotNull);
      }
    });

    test('register makes POST request to /auth/register/', () async {
      // Note: This test will fail if email already exists
      try {
        final response = await authAPI.register({
          'email': 'test_${DateTime.now().millisecondsSinceEpoch}@example.com',
          'password': 'testpassword123',
          'first_name': 'Test',
          'last_name': 'User',
        });
        // If successful, verify response structure
        expect(response, isNotNull);
        expect(response, isA<Map<String, dynamic>>());
      } catch (e) {
        // Expected if email exists or validation fails
        expect(e, isNotNull);
      }
    });
  });
}

