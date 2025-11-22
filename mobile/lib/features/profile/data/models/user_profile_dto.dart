import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/user_profile.dart';

part 'user_profile_dto.g.dart';

/// User profile DTO (Data Transfer Object)
@JsonSerializable()
class UserProfileDTO {
  final String id;
  @JsonKey(name: 'user')
  final String userId;
  final String? bio;
  final String? company;
  final String? profession;
  final String? phone;
  final String? website;
  final Map<String, dynamic>? preferences;
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;
  
  UserProfileDTO({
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
  
  factory UserProfileDTO.fromJson(Map<String, dynamic> json) => 
    _$UserProfileDTOFromJson(json);
  
  Map<String, dynamic> toJson() => _$UserProfileDTOToJson(this);
  
  /// Convert DTO to Domain Entity
  UserProfile toEntity() {
    return UserProfile(
      id: id,
      userId: userId,
      bio: bio,
      company: company,
      profession: profession,
      phone: phone,
      website: website,
      preferences: preferences,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
  
  /// Create DTO from Entity
  factory UserProfileDTO.fromEntity(UserProfile profile) {
    return UserProfileDTO(
      id: profile.id,
      userId: profile.userId,
      bio: profile.bio,
      company: profile.company,
      profession: profile.profession,
      phone: profile.phone,
      website: profile.website,
      preferences: profile.preferences,
      createdAt: profile.createdAt,
      updatedAt: profile.updatedAt,
    );
  }
}

