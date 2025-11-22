/// School entity (Domain layer - pure business logic)
class School {
  final String id;
  final String name;
  final String? city;
  final String? country;
  final double? latitude;
  final double? longitude;
  final double? averageRating;
  final int reviewsCount;
  final String? imageUrl;
  final String? description;
  final String? website;
  final String? email;
  final String? phone;
  final List<String>? programs;
  final List<String>? facilities;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final double? distanceKm; // For nearby searches
  
  const School({
    required this.id,
    required this.name,
    this.city,
    this.country,
    this.latitude,
    this.longitude,
    this.averageRating,
    this.reviewsCount = 0,
    this.imageUrl,
    this.description,
    this.website,
    this.email,
    this.phone,
    this.programs,
    this.facilities,
    this.status = 'active',
    this.createdAt,
    this.updatedAt,
    this.distanceKm,
  });
  
  /// Check if school has location data
  bool get hasLocation => latitude != null && longitude != null;
  
  /// Get formatted location string
  String get locationString {
    if (city != null && country != null) {
      return '$city, $country';
    } else if (city != null) {
      return city!;
    } else if (country != null) {
      return country!;
    }
    return 'Location not specified';
  }
  
  /// Get formatted distance string
  String? get distanceFormatted {
    if (distanceKm == null) return null;
    if (distanceKm! < 1) {
      return '${(distanceKm! * 1000).toStringAsFixed(0)} m';
    }
    return '${distanceKm!.toStringAsFixed(1)} km';
  }
  
  School copyWith({
    String? id,
    String? name,
    String? city,
    String? country,
    double? latitude,
    double? longitude,
    double? averageRating,
    int? reviewsCount,
    String? imageUrl,
    String? description,
    String? website,
    String? email,
    String? phone,
    List<String>? programs,
    List<String>? facilities,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    double? distanceKm,
  }) {
    return School(
      id: id ?? this.id,
      name: name ?? this.name,
      city: city ?? this.city,
      country: country ?? this.country,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      averageRating: averageRating ?? this.averageRating,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      imageUrl: imageUrl ?? this.imageUrl,
      description: description ?? this.description,
      website: website ?? this.website,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      programs: programs ?? this.programs,
      facilities: facilities ?? this.facilities,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      distanceKm: distanceKm ?? this.distanceKm,
    );
  }
}

