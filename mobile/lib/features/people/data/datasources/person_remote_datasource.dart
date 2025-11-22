import 'dart:io';
import '../../../../core/errors/failures.dart';
import '../../../../data/api_services/people_api_service.dart';
import '../../../../data/api_services/people_api_service_manual.dart';
import '../models/person_dto.dart';

/// Remote data source for people
abstract class PersonRemoteDataSource {
  Future<PersonDTO> getPersonById(String personId);
  Future<List<PersonDTO>> getPeople({
    int page = 1,
    int pageSize = 20,
    String? schoolId,
    String? searchQuery,
  });
  Future<List<PersonDTO>> searchPeople(
    String query, {
    int page = 1,
    int pageSize = 20,
  });
  Future<List<PersonDTO>> getPeopleBySchool(
    String schoolId, {
    int page = 1,
    int pageSize = 20,
  });
  Future<PersonDTO> createPerson({
    required String name,
    required String schoolId,
    String? title,
    String? bio,
    File? imageFile,
  });
  Future<PersonDTO> updatePerson({
    required String personId,
    String? name,
    String? title,
    String? bio,
    File? imageFile,
  });
  Future<void> deletePerson(String personId);
  Future<void> followPerson(String personId);
  Future<void> unfollowPerson(String followId);
  Future<List<PersonDTO>> getFollowedPeople({
    int page = 1,
    int pageSize = 20,
  });
}

class PersonRemoteDataSourceImpl implements PersonRemoteDataSource {
  final PeopleAPI api;
  final PeopleAPIManual apiManual;

  PersonRemoteDataSourceImpl(this.api, this.apiManual);

  @override
  Future<PersonDTO> getPersonById(String personId) async {
    try {
      final response = await api.detail(personId);
      return PersonDTO.fromJson(response);
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to load person: ${e.toString()}');
    }
  }

  @override
  Future<List<PersonDTO>> getPeople({
    int page = 1,
    int pageSize = 20,
    String? schoolId,
    String? searchQuery,
  }) async {
    try {
      final response = await api.list(
        page: page,
        pageSize: pageSize,
        schoolId: schoolId,
        search: searchQuery,
      );

      if (response['results'] != null) {
        final results = response['results'] as List;
        return results
            .map((json) => PersonDTO.fromJson(json as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to load people: ${e.toString()}');
    }
  }

  @override
  Future<List<PersonDTO>> searchPeople(
    String query, {
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final response = await api.search(
        query: query,
        page: page,
        pageSize: pageSize,
      );

      if (response['results'] != null) {
        final results = response['results'] as List;
        return results
            .map((json) => PersonDTO.fromJson(json as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to search people: ${e.toString()}');
    }
  }

  @override
  Future<List<PersonDTO>> getPeopleBySchool(
    String schoolId, {
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final response = await api.getBySchool(
        schoolId: schoolId,
        page: page,
        pageSize: pageSize,
      );

      if (response['results'] != null) {
        final results = response['results'] as List;
        return results
            .map((json) => PersonDTO.fromJson(json as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to load people by school: ${e.toString()}');
    }
  }

  @override
  Future<PersonDTO> createPerson({
    required String name,
    required String schoolId,
    String? title,
    String? bio,
    File? imageFile,
  }) async {
    try {
      final response = await apiManual.createPerson(
        name: name,
        schoolId: schoolId,
        title: title,
        bio: bio,
        imageFile: imageFile,
      );
      return PersonDTO.fromJson(response);
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to create person: ${e.toString()}');
    }
  }

  @override
  Future<PersonDTO> updatePerson({
    required String personId,
    String? name,
    String? title,
    String? bio,
    File? imageFile,
  }) async {
    try {
      // For now, use API update endpoint (without image)
      // Image updates would need manual multipart implementation
      final data = <String, dynamic>{};
      if (name != null) data['name'] = name;
      if (title != null) data['position'] = title;
      if (bio != null) data['bio'] = bio;

      final response = await api.update(personId, data);
      return PersonDTO.fromJson(response);
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to update person: ${e.toString()}');
    }
  }

  @override
  Future<void> deletePerson(String personId) async {
    try {
      await api.delete(personId);
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to delete person: ${e.toString()}');
    }
  }

  @override
  Future<void> followPerson(String personId) async {
    try {
      await api.followPerson({'person': personId});
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to follow person: ${e.toString()}');
    }
  }

  @override
  Future<void> unfollowPerson(String followId) async {
    try {
      await api.unfollowPerson(followId);
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to unfollow person: ${e.toString()}');
    }
  }

  @override
  Future<List<PersonDTO>> getFollowedPeople({
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final response = await api.getFollowedPeople(
        page: page,
        pageSize: pageSize,
      );

      if (response['results'] != null) {
        final results = response['results'] as List;
        return results
            .map((json) => PersonDTO.fromJson(json as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to load followed people: ${e.toString()}');
    }
  }
}
