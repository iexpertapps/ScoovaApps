import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../entities/school.dart';
import '../repositories/school_repository.dart';

/// Use case: Get nearby schools
class GetNearbySchoolsUseCase {
  final SchoolRepository repository;
  
  GetNearbySchoolsUseCase(this.repository);
  
  Future<Result<List<School>>> execute({
    required double latitude,
    required double longitude,
    double radiusKm = 50,
    int limit = 20,
    String? country,
    String? city,
  }) async {
    // Validate coordinates
    if (latitude < -90 || latitude > 90) {
      return const FailureResult(
        ValidationFailure('Latitude must be between -90 and 90'),
      );
    }
    
    if (longitude < -180 || longitude > 180) {
      return const FailureResult(
        ValidationFailure('Longitude must be between -180 and 180'),
      );
    }
    
    if (radiusKm <= 0 || radiusKm > 500) {
      return const FailureResult(
        ValidationFailure('Radius must be between 0 and 500 km'),
      );
    }
    
    if (limit <= 0 || limit > 100) {
      return const FailureResult(
        ValidationFailure('Limit must be between 1 and 100'),
      );
    }
    
    return await repository.getNearbySchools(
      latitude: latitude,
      longitude: longitude,
      radiusKm: radiusKm,
      limit: limit,
      country: country,
      city: city,
    );
  }
}

