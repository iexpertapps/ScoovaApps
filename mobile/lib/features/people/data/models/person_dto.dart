import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/person.dart';

part 'person_dto.g.dart';

/// Person DTO (Data Transfer Object)
@JsonSerializable()
class PersonDTO {
  final String id;
  final String name;
  final String? title;
  final String? bio;
  @JsonKey(name: 'image_url')
  final String? imageUrl;
  @JsonKey(name: 'school_id')
  final String? schoolId;
  @JsonKey(name: 'school_name')
  final String? schoolName;
  @JsonKey(name: 'average_rating')
  final double? averageRating;
  @JsonKey(name: 'reviews_count')
  final int? reviewsCount;
  final String? email;
  @JsonKey(name: 'linkedin_url')
  final String? linkedinUrl;
  @JsonKey(name: 'created_at')
  final String? createdAt;
  @JsonKey(name: 'updated_at')
  final String? updatedAt;
  
  PersonDTO({
    required this.id,
    required this.name,
    this.title,
    this.bio,
    this.imageUrl,
    this.schoolId,
    this.schoolName,
    this.averageRating,
    this.reviewsCount,
    this.email,
    this.linkedinUrl,
    this.createdAt,
    this.updatedAt,
  });
  
  factory PersonDTO.fromJson(Map<String, dynamic> json) => _$PersonDTOFromJson(json);
  Map<String, dynamic> toJson() => _$PersonDTOToJson(this);
  
  /// Convert DTO to Domain Entity
  Person toEntity() {
    return Person(
      id: id,
      name: name,
      title: title,
      bio: bio,
      imageUrl: imageUrl,
      schoolId: schoolId,
      schoolName: schoolName,
      averageRating: averageRating,
      reviewsCount: reviewsCount ?? 0,
      email: email,
      linkedinUrl: linkedinUrl,
      createdAt: createdAt != null ? DateTime.parse(createdAt!) : null,
      updatedAt: updatedAt != null ? DateTime.parse(updatedAt!) : null,
    );
  }
  
  /// Create DTO from Entity
  factory PersonDTO.fromEntity(Person person) {
    return PersonDTO(
      id: person.id,
      name: person.name,
      title: person.title,
      bio: person.bio,
      imageUrl: person.imageUrl,
      schoolId: person.schoolId,
      schoolName: person.schoolName,
      averageRating: person.averageRating,
      reviewsCount: person.reviewsCount,
      email: person.email,
      linkedinUrl: person.linkedinUrl,
      createdAt: person.createdAt?.toIso8601String(),
      updatedAt: person.updatedAt?.toIso8601String(),
    );
  }
}

