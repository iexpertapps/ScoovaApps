import 'package:flutter_test/flutter_test.dart';
import 'package:scoova_mobile/domain/models/user_model.dart';

void main() {
  group('UserModel', () {
    test('fromJson creates UserModel correctly', () {
      final json = {
        'id': '123',
        'email': 'test@example.com',
        'first_name': 'John',
        'last_name': 'Doe',
        'full_name': 'John Doe',
        'role': 'reviewer',
        'subscription_status': 'active',
        'is_active': true,
      };

      final user = UserModel.fromJson(json);

      expect(user.id, '123');
      expect(user.email, 'test@example.com');
      expect(user.firstName, 'John');
      expect(user.lastName, 'Doe');
      expect(user.role, 'reviewer');
      expect(user.subscriptionStatus, 'active');
      expect(user.isActive, true);
    });

    test('toJson converts UserModel correctly', () {
      final user = UserModel(
        id: '123',
        email: 'test@example.com',
        firstName: 'John',
        lastName: 'Doe',
        fullName: 'John Doe',
        role: 'reviewer',
        subscriptionStatus: 'active',
        isActive: true,
      );

      final json = user.toJson();

      expect(json['id'], '123');
      expect(json['email'], 'test@example.com');
    });
  });
}

