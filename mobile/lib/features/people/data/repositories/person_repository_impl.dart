import 'dart:io';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/person.dart';
import '../../domain/repositories/person_repository.dart';
import '../datasources/person_remote_datasource.dart';

/// Person repository implementation
class PersonRepositoryImpl implements PersonRepository {
  final PersonRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  PersonRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Result<Person>> getPersonById(String personId) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final dto = await remoteDataSource.getPersonById(personId);
          final person = dto.toEntity();
          return Success(person);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(
              ServerFailure('Failed to load person: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Result<List<Person>>> getPeople({
    int page = 1,
    int pageSize = 20,
    String? schoolId,
    String? searchQuery,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final dtos = await remoteDataSource.getPeople(
            page: page,
            pageSize: pageSize,
            schoolId: schoolId,
            searchQuery: searchQuery,
          );

          final people = dtos.map((dto) => dto.toEntity()).toList();
          return Success(people);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(
              ServerFailure('Failed to load people: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Result<List<Person>>> searchPeople(
    String query, {
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final dtos = await remoteDataSource.searchPeople(
            query,
            page: page,
            pageSize: pageSize,
          );

          final people = dtos.map((dto) => dto.toEntity()).toList();
          return Success(people);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(
              ServerFailure('Failed to search people: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Result<List<Person>>> getPeopleBySchool(
    String schoolId, {
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final dtos = await remoteDataSource.getPeopleBySchool(
            schoolId,
            page: page,
            pageSize: pageSize,
          );

          final people = dtos.map((dto) => dto.toEntity()).toList();
          return Success(people);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(
              ServerFailure('Failed to load people: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Result<Person>> createPerson({
    required String name,
    required String schoolId,
    String? title,
    String? bio,
    File? imageFile,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final dto = await remoteDataSource.createPerson(
            name: name,
            schoolId: schoolId,
            title: title,
            bio: bio,
            imageFile: imageFile,
          );
          final person = dto.toEntity();
          return Success(person);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(
              ServerFailure('Failed to create person: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Result<Person>> updatePerson({
    required String personId,
    String? name,
    String? title,
    String? bio,
    File? imageFile,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final dto = await remoteDataSource.updatePerson(
            personId: personId,
            name: name,
            title: title,
            bio: bio,
            imageFile: imageFile,
          );
          final person = dto.toEntity();
          return Success(person);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(
              ServerFailure('Failed to update person: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Result<void>> deletePerson(String personId) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          await remoteDataSource.deletePerson(personId);
          return const Success(null);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(
              ServerFailure('Failed to delete person: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Result<void>> followPerson(String personId) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          await remoteDataSource.followPerson(personId);
          return const Success(null);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(
              ServerFailure('Failed to follow person: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Result<void>> unfollowPerson(String followId) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          await remoteDataSource.unfollowPerson(followId);
          return const Success(null);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(
              ServerFailure('Failed to unfollow person: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Result<List<Person>>> getFollowedPeople({
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final dtos = await remoteDataSource.getFollowedPeople(
            page: page,
            pageSize: pageSize,
          );

          final people = dtos.map((dto) => dto.toEntity()).toList();
          return Success(people);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(
              ServerFailure('Failed to load followed people: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }
}
