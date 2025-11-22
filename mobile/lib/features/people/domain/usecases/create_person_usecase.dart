import 'dart:io';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../entities/person.dart';
import '../repositories/person_repository.dart';

/// Use case: Create person (for school admin to add staff)
class CreatePersonUseCase {
  final PersonRepository repository;
  
  CreatePersonUseCase(this.repository);
  
  Future<Result<Person>> execute({
    required String name,
    required String schoolId,
    String? title,
    String? bio,
    File? imageFile,
  }) async {
    if (name.trim().isEmpty) {
      return const FailureResult(
        ValidationFailure('Name cannot be empty'),
      );
    }
    
    if (schoolId.trim().isEmpty) {
      return const FailureResult(
        ValidationFailure('School ID cannot be empty'),
      );
    }
    
    return await repository.createPerson(
      name: name.trim(),
      schoolId: schoolId.trim(),
      title: title?.trim(),
      bio: bio?.trim(),
      imageFile: imageFile,
    );
  }
}

