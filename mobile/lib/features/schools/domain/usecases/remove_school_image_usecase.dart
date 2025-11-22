import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../repositories/school_repository.dart';

/// Use case: Remove school image
class RemoveSchoolImageUseCase {
  final SchoolRepository repository;

  RemoveSchoolImageUseCase(this.repository);

  Future<Result<void>> execute({
    required String schoolId,
    required String imageId,
  }) async {
    if (schoolId.trim().isEmpty) {
      return const FailureResult(
        ValidationFailure('School ID cannot be empty'),
      );
    }

    if (imageId.trim().isEmpty) {
      return const FailureResult(
        ValidationFailure('Image ID cannot be empty'),
      );
    }

    return await repository.removeSchoolImage(
      schoolId: schoolId.trim(),
      imageId: imageId.trim(),
    );
  }
}
