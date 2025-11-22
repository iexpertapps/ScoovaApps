import 'dart:io';
import '../../../../core/utils/result.dart';
import '../entities/school.dart';
import '../entities/school_image.dart';

/// School repository interface (Domain layer)
/// Defines contract for data access - implementation in Data layer
abstract class SchoolRepository {
  /// Get school by ID
  Future<Result<School>> getSchoolById(String id);

  /// Get list of schools with pagination
  Future<Result<List<School>>> getSchools({
    int page = 1,
    int pageSize = 20,
    String? country,
    String? city,
    String? searchQuery,
  });

  /// Get nearby schools
  Future<Result<List<School>>> getNearbySchools({
    required double latitude,
    required double longitude,
    double radiusKm = 50,
    int limit = 20,
    String? country,
    String? city,
  });

  /// Search schools by name
  Future<Result<List<School>>> searchSchools(
    String query, {
    int page = 1,
    int pageSize = 20,
  });

  /// Claim school
  Future<Result<Map<String, dynamic>>> claimSchool({
    required String schoolId,
    required String email,
    Map<String, dynamic>? additionalData,
  });

  /// Follow/unfollow school
  Future<Result<void>> toggleFollowSchool(String schoolId, bool follow);

  /// Check if school is followed
  Future<Result<bool>> isSchoolFollowed(String schoolId);

  /// Update school profile
  Future<Result<School>> updateSchoolProfile({
    required String schoolId,
    String? name,
    String? description,
    String? city,
    String? country,
    String? website,
    String? email,
    String? phone,
    List<String>? programs,
    List<String>? facilities,
    double? latitude,
    double? longitude,
  });

  /// Upload school image
  Future<Result<String>> uploadSchoolImage({
    required String schoolId,
    required File imageFile,
    String? caption,
    int? order,
  });

  /// Get school gallery images
  Future<Result<List<SchoolImage>>> getSchoolGallery(String schoolId);

  /// Remove school image
  Future<Result<void>> removeSchoolImage({
    required String schoolId,
    required String imageId,
  });

  /// Get user's followed schools
  Future<Result<List<School>>> getFollowedSchools({
    int page = 1,
    int pageSize = 20,
  });

  /// Create school (Platform Admin)
  Future<Result<School>> createSchool({
    required String name,
    String? description,
    String? shortDescription,
    String? city,
    String? country,
    String? state,
    String? address,
    String? postalCode,
    double? latitude,
    double? longitude,
    String? curriculum,
    String? schoolType,
    int? totalStudents,
    int? ageRangeMin,
    int? ageRangeMax,
    int? foundedYear,
    String? website,
    String? phone,
    String? email,
    List<String>? languagesOffered,
    List<String>? facilities,
    bool? isVerified,
    String? status,
  });
}
