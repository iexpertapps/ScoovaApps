/// User entity (Domain layer)
class User {
  final String id;
  final String email;
  final String? firstName;
  final String? lastName;
  final String? fullName;
  final String role;
  final String subscriptionStatus;
  final bool isActive;
  final Map<String, dynamic>? subscription;
  
  const User({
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
  
  /// Check if user is admin
  bool get isAdmin => role == 'admin';
  
  /// Check if user is school admin
  bool get isSchoolAdmin => role == 'school_admin';
  
  /// Check if user has active subscription
  bool get hasActiveSubscription => subscriptionStatus == 'active';
  
  /// Get display name
  String get displayName {
    if (fullName != null && fullName!.isNotEmpty) {
      return fullName!;
    }
    if (firstName != null && lastName != null) {
      return '$firstName $lastName';
    }
    if (firstName != null) {
      return firstName!;
    }
    return email;
  }
}

