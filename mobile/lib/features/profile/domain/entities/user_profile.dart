/// User profile entity (Domain layer)
class UserProfile {
  final String id;
  final String userId;
  final String? bio;
  final String? company;
  final String? profession;
  final String? phone;
  final String? website;
  final Map<String, dynamic>? preferences;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  
  const UserProfile({
    required this.id,
    required this.userId,
    this.bio,
    this.company,
    this.profession,
    this.phone,
    this.website,
    this.preferences,
    this.createdAt,
    this.updatedAt,
  });
  
  /// Check if profile is complete
  bool get isComplete => bio != null && bio!.isNotEmpty;
  
  /// Get display name from company
  String? get displayCompany => company;
}

