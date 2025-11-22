import 'package:json_annotation/json_annotation.dart';

part 'school_model.g.dart';

@JsonSerializable()
class SchoolModel {
  final String id;
  final String name;
  final String? description;
  final LocationModel? location;
  final String? country;
  final String? city;
  final String? address;
  final String? website;
  final String? email;
  final String? phone;
  final List<String> programs;
  final List<String> facilities;
  final List<String>? imageUrls;
  final int? followerCount;
  final int? reviewCount;
  final double? averageRating;
  final bool? isFollowing;
  final bool? isClaimed;
  final double? distanceKm;
  final double? distanceMiles;
  
  SchoolModel({
    required this.id,
    required this.name,
    this.description,
    this.location,
    this.country,
    this.city,
    this.address,
    this.website,
    this.email,
    this.phone,
    required this.programs,
    required this.facilities,
    this.imageUrls,
    this.followerCount,
    this.reviewCount,
    this.averageRating,
    this.isFollowing,
    this.isClaimed,
    this.distanceKm,
    this.distanceMiles,
  });
  
  factory SchoolModel.fromJson(Map<String, dynamic> json) => _$SchoolModelFromJson(json);
  Map<String, dynamic> toJson() => _$SchoolModelToJson(this);
}

@JsonSerializable()
class LocationModel {
  final double latitude;
  final double longitude;
  
  LocationModel({
    required this.latitude,
    required this.longitude,
  });
  
  factory LocationModel.fromJson(Map<String, dynamic> json) => _$LocationModelFromJson(json);
  Map<String, dynamic> toJson() => _$LocationModelToJson(this);
}

