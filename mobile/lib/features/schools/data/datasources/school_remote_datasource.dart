import 'dart:io';
import '../../../../core/errors/failures.dart';
import '../../../../data/api_services/school_api_service.dart';
import '../../../../data/api_services/school_api_service_manual.dart';
import '../models/school_dto.dart';
import '../models/school_image_dto.dart';
import '../../../../domain/models/school_model.dart' show SchoolModel;

/// Remote data source for schools (API calls)
abstract class SchoolRemoteDataSource {
  Future<SchoolDTO> getSchoolById(String id);
  Future<List<SchoolDTO>> getSchools({
    int page = 1,
    int pageSize = 20,
    String? country,
    String? city,
    String? searchQuery,
  });
  Future<List<SchoolDTO>> getNearbySchools({
    required double latitude,
    required double longitude,
    double radiusKm = 50,
    int limit = 20,
    String? country,
    String? city,
  });
  Future<List<SchoolDTO>> searchSchools(
    String query, {
    int page = 1,
    int pageSize = 20,
  });
  Future<Map<String, dynamic>> claimSchool({
    required String schoolId,
    required String email,
    Map<String, dynamic>? additionalData,
  });
  Future<void> followSchool(String schoolId);
  Future<void> unfollowSchool(String schoolId);
  Future<bool> isSchoolFollowed(String schoolId);
  Future<String> uploadSchoolImage({
    required String schoolId,
    required File imageFile,
    String? caption,
    int? order,
  });
  Future<List<SchoolImageDTO>> getSchoolGallery(String schoolId);
  Future<void> removeSchoolImage({
    required String schoolId,
    required String imageId,
  });
  Future<SchoolDTO> createSchool({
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
    String? website,
    String? email,
    String? phone,
    String? curriculum,
    String? schoolType,
    int? totalStudents,
    List<String>? programs,
    List<String>? facilities,
    bool? isVerified,
    String? status,
    int? ageRangeMin,
    int? ageRangeMax,
    int? foundedYear,
    List<String>? languagesOffered,
  });
  Future<List<SchoolDTO>> getFollowedSchools({
    int page = 1,
    int pageSize = 20,
  });
  Future<SchoolDTO> updateSchoolProfile({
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
}

class SchoolRemoteDataSourceImpl implements SchoolRemoteDataSource {
  final SchoolAPI api;
  final SchoolAPIManual apiManual;

  SchoolRemoteDataSourceImpl(this.api, this.apiManual);

  @override
  Future<SchoolDTO> getSchoolById(String id) async {
    try {
      final schoolModel = await api.detail(id);
      // Convert SchoolModel to SchoolDTO
      return _modelToDto(schoolModel);
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to load school: ${e.toString()}');
    }
  }

  /// Convert SchoolModel to SchoolDTO
  SchoolDTO _modelToDto(SchoolModel model) {
    return SchoolDTO(
      id: model.id,
      name: model.name,
      city: model.city,
      country: model.country,
      latitude: model.location?.latitude,
      longitude: model.location?.longitude,
      averageRating: model.averageRating,
      reviewsCount: model.reviewCount ?? 0,
      imageUrl:
          model.imageUrls?.isNotEmpty == true ? model.imageUrls!.first : null,
      description: model.description,
      website: model.website,
      email: model.email,
      phone: model.phone,
      programs: model.programs,
      facilities: model.facilities,
      status: 'active',
      distanceKm: model.distanceKm,
    );
  }

  @override
  Future<List<SchoolDTO>> getSchools({
    int page = 1,
    int pageSize = 20,
    String? country,
    String? city,
    String? searchQuery,
    double? latitude,
    double? longitude,
    bool sortByDistance = false,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'page_size': pageSize,
        if (country != null) 'country': country,
        if (city != null) 'city': city,
        if (searchQuery != null) 'search': searchQuery,
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
        if (sortByDistance && latitude != null && longitude != null)
          'sort_by_distance': true,
      };

      final response = await api.list(queryParams);

      if (response['results'] != null) {
        final results = response['results'] as List;
        return results
            .map((json) => SchoolDTO.fromJson(json as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      throw ServerFailure('Failed to load schools: ${e.toString()}');
    }
  }

  @override
  Future<List<SchoolDTO>> getNearbySchools({
    required double latitude,
    required double longitude,
    double radiusKm = 50,
    int limit = 20,
    String? country,
    String? city,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'latitude': latitude,
        'longitude': longitude,
        'radius': radiusKm,
        'limit': limit,
        if (country != null) 'country': country,
        if (city != null) 'city': city,
      };

      final response = await api.nearby(queryParams);

      if (response['results'] != null) {
        final results = response['results'] as List;
        return results
            .map((json) => SchoolDTO.fromJson(json as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      throw ServerFailure('Failed to load nearby schools: ${e.toString()}');
    }
  }

  @override
  Future<List<SchoolDTO>> searchSchools(
    String query, {
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'search': query,
        'page': page,
        'page_size': pageSize,
      };

      final response = await api.list(queryParams);

      if (response['results'] != null) {
        final results = response['results'] as List;
        return results
            .map((json) => SchoolDTO.fromJson(json as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      throw ServerFailure('Failed to search schools: ${e.toString()}');
    }
  }

  @override
  Future<Map<String, dynamic>> claimSchool({
    required String schoolId,
    required String email,
    Map<String, dynamic>? additionalData,
  }) async {
    try {
      final body = <String, dynamic>{
        'email': email,
        if (additionalData != null) ...additionalData,
      };

      final response = await api.claim(schoolId, body);
      return response;
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to claim school: ${e.toString()}');
    }
  }

  @override
  Future<void> followSchool(String schoolId) async {
    try {
      await api.followSchool(schoolId);
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to follow school: ${e.toString()}');
    }
  }

  @override
  Future<void> unfollowSchool(String schoolId) async {
    try {
      await api.unfollowSchool(schoolId);
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to unfollow school: ${e.toString()}');
    }
  }

  @override
  Future<bool> isSchoolFollowed(String schoolId) async {
    try {
      final response = await api.checkFollowStatus(schoolId);
      // API should return a boolean or an object with a 'followed' field
      if (response['followed'] != null) {
        return response['followed'] as bool;
      }
      if (response['is_followed'] != null) {
        return response['is_followed'] as bool;
      }
      // If response has success field, assume it's followed
      return response['success'] == true;
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to check follow status: ${e.toString()}');
    }
  }

  @override
  Future<SchoolDTO> updateSchoolProfile({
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
      final body = <String, dynamic>{};
      if (name != null) body['name'] = name;
      if (description != null) body['description'] = description;
      if (city != null) body['city'] = city;
      if (country != null) body['country'] = country;
      if (website != null) body['website'] = website;
      if (email != null) body['email'] = email;
      if (phone != null) body['phone'] = phone;
      if (programs != null) body['programs'] = programs;
      if (facilities != null) body['facilities'] = facilities;
      if (latitude != null && longitude != null) {
        body['latitude'] = latitude;
        body['longitude'] = longitude;
      }

      final schoolModel = await api.update(schoolId, body);
      return _modelToDto(schoolModel);
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to update school: ${e.toString()}');
    }
  }

  @override
  Future<String> uploadSchoolImage({
    required String schoolId,
    required File imageFile,
    String? caption,
    int? order,
  }) async {
    try {
      final response = await apiManual.uploadImage(
        schoolId,
        imageFile,
        caption: caption,
        order: order,
      );

      // Extract image URL from response
      if (response['image'] != null) {
        return response['image'] as String;
      }
      if (response['url'] != null) {
        return response['url'] as String;
      }
      throw const ServerFailure('Failed to get image URL from response');
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to upload image: ${e.toString()}');
    }
  }

  @override
  Future<List<SchoolImageDTO>> getSchoolGallery(String schoolId) async {
    try {
      final response = await apiManual.getGallery(schoolId);

      if (response['images'] != null) {
        final images = response['images'] as List;
        return images
            .map(
                (json) => SchoolImageDTO.fromJson(json as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to get gallery: ${e.toString()}');
    }
  }

  @override
  Future<void> removeSchoolImage({
    required String schoolId,
    required String imageId,
  }) async {
    try {
      await apiManual.removeImage(schoolId, imageId);
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to remove image: ${e.toString()}');
    }
  }

  @override
  Future<List<SchoolDTO>> getFollowedSchools({
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final response = await api.getFollowedSchools(
        page: page,
        pageSize: pageSize,
      );

      if (response['results'] != null) {
        final results = response['results'] as List;
        return results.map((json) {
          // Handle nested school object in following response
          if (json['school'] != null) {
            return SchoolDTO.fromJson(json['school'] as Map<String, dynamic>);
          }
          return SchoolDTO.fromJson(json as Map<String, dynamic>);
        }).toList();
      }
      return [];
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to get followed schools: ${e.toString()}');
    }
  }

  @override
  Future<SchoolDTO> createSchool({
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
    List<String>? programs,
    bool? isVerified,
    String? status,
  }) async {
    try {
      final body = <String, dynamic>{
        'name': name,
        if (description != null) 'description': description,
        if (shortDescription != null) 'short_description': shortDescription,
        if (city != null) 'city': city,
        if (country != null) 'country': country,
        if (state != null) 'state': state,
        if (address != null) 'address': address,
        if (postalCode != null) 'postal_code': postalCode,
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
        if (curriculum != null) 'curriculum': curriculum,
        if (schoolType != null) 'school_type': schoolType,
        if (totalStudents != null) 'total_students': totalStudents,
        if (ageRangeMin != null) 'age_range_min': ageRangeMin,
        if (ageRangeMax != null) 'age_range_max': ageRangeMax,
        if (foundedYear != null) 'founded_year': foundedYear,
        if (website != null) 'website': website,
        if (phone != null) 'phone': phone,
        if (email != null) 'email': email,
        if (languagesOffered != null) 'languages_offered': languagesOffered,
        if (facilities != null) 'facilities': facilities,
        if (isVerified != null) 'is_verified': isVerified,
        if (status != null) 'status': status,
      };

      final schoolModel = await api.create(body);
      return _modelToDto(schoolModel);
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to create school: ${e.toString()}');
    }
  }
}
