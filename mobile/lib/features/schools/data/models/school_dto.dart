import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/school.dart';

part 'school_dto.g.dart';

/// School DTO (Data Transfer Object) for API responses
@JsonSerializable()
class SchoolDTO {
  final String id;
  final String name;
  final String? city;
  final String? country;
  final double? latitude;
  final double? longitude;
  @JsonKey(name: 'average_rating')
  final double? averageRating;
  @JsonKey(name: 'reviews_count')
  final int? reviewsCount;
  @JsonKey(name: 'image_url')
  final String? imageUrl;
  final String? description;
  final String? website;
  final String? email;
  final String? phone;
  final List<String>? programs;
  final List<String>? facilities;
  final String? status;
  @JsonKey(name: 'created_at')
  final String? createdAt;
  @JsonKey(name: 'updated_at')
  final String? updatedAt;
  @JsonKey(name: 'distance_km')
  final double? distanceKm;

  SchoolDTO({
    required this.id,
    required this.name,
    this.city,
    this.country,
    this.latitude,
    this.longitude,
    this.averageRating,
    this.reviewsCount,
    this.imageUrl,
    this.description,
    this.website,
    this.email,
    this.phone,
    this.programs,
    this.facilities,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.distanceKm,
  });

  factory SchoolDTO.fromJson(Map<String, dynamic> json) {
    // Handle String to num conversion for numeric fields
    // The API might return numbers as strings
    final latitude = _parseDouble(json['latitude']);
    final longitude = _parseDouble(json['longitude']);
    final averageRating = _parseDouble(json['average_rating']);
    final reviewsCount = _parseInt(json['reviews_count']);
    final distanceKm = _parseDouble(json['distance_km']);

    return SchoolDTO(
      id: json['id'] as String,
      name: json['name'] as String,
      city: json['city'] as String?,
      country: json['country'] as String?,
      latitude: latitude,
      longitude: longitude,
      averageRating: averageRating,
      reviewsCount: reviewsCount,
      imageUrl: json['image_url'] as String?,
      description: json['description'] as String?,
      website: json['website'] as String?,
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      programs: (json['programs'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList(),
      facilities: (json['facilities'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList(),
      status: json['status'] as String?,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
      distanceKm: distanceKm,
    );
  }

  /// Helper to parse double from String or num
  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    if (value is String) {
      try {
        return double.parse(value);
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  /// Helper to parse int from String or num
  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toInt();
    if (value is String) {
      try {
        return int.parse(value);
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  Map<String, dynamic> toJson() => _$SchoolDTOToJson(this);

  /// Convert DTO to Domain Entity
  School toEntity() {
    return School(
      id: id,
      name: name,
      city: city,
      country: country,
      latitude: latitude,
      longitude: longitude,
      averageRating: averageRating,
      reviewsCount: reviewsCount ?? 0,
      imageUrl: imageUrl,
      description: description,
      website: website,
      email: email,
      phone: phone,
      programs: programs,
      facilities: facilities,
      status: status ?? 'active',
      createdAt: createdAt != null ? DateTime.parse(createdAt!) : null,
      updatedAt: updatedAt != null ? DateTime.parse(updatedAt!) : null,
      distanceKm: distanceKm,
    );
  }

  /// Create DTO from Entity (for requests)
  factory SchoolDTO.fromEntity(School school) {
    return SchoolDTO(
      id: school.id,
      name: school.name,
      city: school.city,
      country: school.country,
      latitude: school.latitude,
      longitude: school.longitude,
      averageRating: school.averageRating,
      reviewsCount: school.reviewsCount,
      imageUrl: school.imageUrl,
      description: school.description,
      website: school.website,
      email: school.email,
      phone: school.phone,
      programs: school.programs,
      facilities: school.facilities,
      status: school.status,
      createdAt: school.createdAt?.toIso8601String(),
      updatedAt: school.updatedAt?.toIso8601String(),
      distanceKm: school.distanceKm,
    );
  }
}
