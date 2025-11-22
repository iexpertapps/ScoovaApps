import '../../../../domain/models/school_model.dart';
export 'school.dart'; // Export School so it's available when importing extension
import 'school.dart';

/// Extension to convert School entity to SchoolModel for UI
extension SchoolToModelExtension on School {
  /// Convert School entity to SchoolModel for UI components
  SchoolModel toModel() {
    return SchoolModel(
      id: id,
      name: name,
      description: description,
      location: latitude != null && longitude != null
          ? LocationModel(
              latitude: latitude!,
              longitude: longitude!,
            )
          : null,
      country: country,
      city: city,
      address: null,
      website: website,
      email: email,
      phone: phone,
      programs: programs ?? [],
      facilities: facilities ?? [],
      imageUrls: imageUrl != null ? [imageUrl!] : null,
      followerCount: null,
      reviewCount: reviewsCount,
      averageRating: averageRating,
      isFollowing: null,
      isClaimed: null,
      distanceKm: distanceKm,
      distanceMiles: null,
    );
  }
}

