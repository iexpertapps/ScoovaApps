import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/user.dart';

part 'user_dto.g.dart';

/// User DTO (Data Transfer Object)
@JsonSerializable()
class UserDTO {
  final String id;
  final String email;
  @JsonKey(name: 'first_name')
  final String? firstName;
  @JsonKey(name: 'last_name')
  final String? lastName;
  @JsonKey(name: 'full_name')
  final String? fullName;
  @JsonKey(defaultValue: 'reviewer')
  final String role;
  @JsonKey(name: 'subscription_status', defaultValue: 'inactive')
  final String subscriptionStatus;
  @JsonKey(name: 'is_active', defaultValue: true)
  final bool isActive;
  final Map<String, dynamic>? subscription;

  UserDTO({
    required this.id,
    required this.email,
    this.firstName,
    this.lastName,
    this.fullName,
    required this.role,
    required this.subscriptionStatus,
    required this.isActive,
    this.subscription,
  });

  factory UserDTO.fromJson(Map<String, dynamic> json) {
    try {
      return _$UserDTOFromJson(json);
    } catch (e) {
      // Handle null values and type cast errors gracefully
      final id = json['id']?.toString();
      final email = json['email']?.toString();

      if (id == null || email == null) {
        throw FormatException(
            'User data missing required fields: id=$id, email=$email');
      }

      return UserDTO(
        id: id,
        email: email,
        firstName: json['first_name']?.toString(),
        lastName: json['last_name']?.toString(),
        fullName: json['full_name']?.toString(),
        role: json['role']?.toString() ?? 'reviewer',
        subscriptionStatus:
            json['subscription_status']?.toString() ?? 'inactive',
        isActive: json['is_active'] is bool
            ? json['is_active'] as bool
            : (json['is_active']?.toString().toLowerCase() == 'true' ||
                json['is_active'] == 1),
        subscription: json['subscription'] is Map
            ? json['subscription'] as Map<String, dynamic>?
            : null,
      );
    }
  }

  Map<String, dynamic> toJson() => _$UserDTOToJson(this);

  /// Convert DTO to Domain Entity
  User toEntity() {
    return User(
      id: id,
      email: email,
      firstName: firstName,
      lastName: lastName,
      fullName: fullName,
      role: role,
      subscriptionStatus: subscriptionStatus,
      isActive: isActive,
      subscription: subscription,
    );
  }

  /// Create DTO from Entity
  factory UserDTO.fromEntity(User user) {
    return UserDTO(
      id: user.id,
      email: user.email,
      firstName: user.firstName,
      lastName: user.lastName,
      fullName: user.fullName,
      role: user.role,
      subscriptionStatus: user.subscriptionStatus,
      isActive: user.isActive,
      subscription: user.subscription,
    );
  }
}
