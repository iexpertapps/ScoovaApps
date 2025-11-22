import 'dart:io';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/school.dart';
import '../../domain/entities/school_image.dart';
import '../../domain/repositories/school_repository.dart';
import '../datasources/school_remote_datasource.dart';
import '../datasources/school_local_datasource.dart';

/// School repository implementation (Data layer)
class SchoolRepositoryImpl implements SchoolRepository {
  final SchoolRemoteDataSource remoteDataSource;
  final SchoolLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  SchoolRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<Result<School>> getSchoolById(String id) async {
    try {
      // Check cache first
      final cached = await localDataSource.getSchoolById(id);
      if (cached != null) {
        return Success(cached);
      }

      // Check network
      if (await networkInfo.isConnected) {
        try {
          final dto = await remoteDataSource.getSchoolById(id);
          final school = dto.toEntity();

          // Cache the result
          await localDataSource.cacheSchool(school);

          return Success(school);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(
              ServerFailure('Failed to load school: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Result<List<School>>> getSchools({
    int page = 1,
    int pageSize = 20,
    String? country,
    String? city,
    String? searchQuery,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final dtos = await remoteDataSource.getSchools(
            page: page,
            pageSize: pageSize,
            country: country,
            city: city,
            searchQuery: searchQuery,
          );

          final schools = dtos.map((dto) => dto.toEntity()).toList();

          // Cache results
          await localDataSource.cacheSchools(schools);

          return Success(schools);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(
              ServerFailure('Failed to load schools: ${e.toString()}'));
        }
      } else {
        // Try to get from cache
        final cached = await localDataSource.getCachedSchools();
        if (cached.isNotEmpty) {
          return Success(cached);
        }
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Result<List<School>>> getNearbySchools({
    required double latitude,
    required double longitude,
    double radiusKm = 50,
    int limit = 20,
    String? country,
    String? city,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final dtos = await remoteDataSource.getNearbySchools(
            latitude: latitude,
            longitude: longitude,
            radiusKm: radiusKm,
            limit: limit,
            country: country,
            city: city,
          );

          final schools = dtos.map((dto) => dto.toEntity()).toList();

          return Success(schools);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(
              ServerFailure('Failed to load nearby schools: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Result<List<School>>> searchSchools(
    String query, {
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final dtos = await remoteDataSource.searchSchools(
            query,
            page: page,
            pageSize: pageSize,
          );

          final schools = dtos.map((dto) => dto.toEntity()).toList();

          return Success(schools);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(
              ServerFailure('Failed to search schools: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> claimSchool({
    required String schoolId,
    required String email,
    Map<String, dynamic>? additionalData,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final result = await remoteDataSource.claimSchool(
            schoolId: schoolId,
            email: email,
            additionalData: additionalData,
          );

          return Success(result);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(
              ServerFailure('Failed to claim school: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Result<void>> toggleFollowSchool(String schoolId, bool follow) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          if (follow) {
            await remoteDataSource.followSchool(schoolId);
          } else {
            await remoteDataSource.unfollowSchool(schoolId);
          }
          return const Success(null);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(ServerFailure(
              'Failed to ${follow ? 'follow' : 'unfollow'} school: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Result<bool>> isSchoolFollowed(String schoolId) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final isFollowed = await remoteDataSource.isSchoolFollowed(schoolId);
          return Success(isFollowed);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(
              ServerFailure('Failed to check follow status: ${e.toString()}'));
        }
      } else {
        // Return false if offline (can't check status)
        return const Success(false);
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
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
  }) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final dto = await remoteDataSource.updateSchoolProfile(
            schoolId: schoolId,
            name: name,
            description: description,
            city: city,
            country: country,
            website: website,
            email: email,
            phone: phone,
            programs: programs,
            facilities: facilities,
            latitude: latitude,
            longitude: longitude,
          );

          final school = dto.toEntity();
          return Success(school);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(
              ServerFailure('Failed to update school: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Result<String>> uploadSchoolImage({
    required String schoolId,
    required File imageFile,
    String? caption,
    int? order,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final imageUrl = await remoteDataSource.uploadSchoolImage(
            schoolId: schoolId,
            imageFile: imageFile,
            caption: caption,
            order: order,
          );
          return Success(imageUrl);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(
              ServerFailure('Failed to upload image: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Result<List<SchoolImage>>> getSchoolGallery(String schoolId) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final dtos = await remoteDataSource.getSchoolGallery(schoolId);
          final images = dtos.map((dto) => dto.toEntity()).toList();
          return Success(images);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(
              ServerFailure('Failed to get gallery: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Result<void>> removeSchoolImage({
    required String schoolId,
    required String imageId,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          await remoteDataSource.removeSchoolImage(
            schoolId: schoolId,
            imageId: imageId,
          );
          return const Success(null);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(
              ServerFailure('Failed to remove image: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Result<List<School>>> getFollowedSchools({
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final dtos = await remoteDataSource.getFollowedSchools(
            page: page,
            pageSize: pageSize,
          );
          final schools = dtos.map((dto) => dto.toEntity()).toList();
          return Success(schools);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(
              ServerFailure('Failed to get followed schools: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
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
  }) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final dto = await remoteDataSource.createSchool(
            name: name,
            description: description,
            shortDescription: shortDescription,
            city: city,
            country: country,
            state: state,
            address: address,
            postalCode: postalCode,
            latitude: latitude,
            longitude: longitude,
            curriculum: curriculum,
            schoolType: schoolType,
            totalStudents: totalStudents,
            ageRangeMin: ageRangeMin,
            ageRangeMax: ageRangeMax,
            foundedYear: foundedYear,
            website: website,
            phone: phone,
            email: email,
            languagesOffered: languagesOffered,
            facilities: facilities,
            isVerified: isVerified,
            status: status,
          );
          final school = dto.toEntity();
          return Success(school);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(
              ServerFailure('Failed to create school: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }
}
