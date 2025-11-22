import 'dart:io';
import '../../../../core/utils/result.dart';
import '../entities/person.dart';

/// Person repository interface (Domain layer)
abstract class PersonRepository {
  /// Get person by ID
  Future<Result<Person>> getPersonById(String personId);

  /// Get list of people with pagination
  Future<Result<List<Person>>> getPeople({
    int page = 1,
    int pageSize = 20,
    String? schoolId,
    String? searchQuery,
  });

  /// Search people by name
  Future<Result<List<Person>>> searchPeople(
    String query, {
    int page = 1,
    int pageSize = 20,
  });

  /// Get people by school
  Future<Result<List<Person>>> getPeopleBySchool(
    String schoolId, {
    int page = 1,
    int pageSize = 20,
  });

  /// Create person (for school admin to add staff)
  Future<Result<Person>> createPerson({
    required String name,
    required String schoolId,
    String? title,
    String? bio,
    File? imageFile,
  });

  /// Update person
  Future<Result<Person>> updatePerson({
    required String personId,
    String? name,
    String? title,
    String? bio,
    File? imageFile,
  });

  /// Delete person
  Future<Result<void>> deletePerson(String personId);

  /// Follow person
  Future<Result<void>> followPerson(String personId);

  /// Unfollow person
  Future<Result<void>> unfollowPerson(String followId);

  /// Get followed people
  Future<Result<List<Person>>> getFollowedPeople({
    int page = 1,
    int pageSize = 20,
  });
}
