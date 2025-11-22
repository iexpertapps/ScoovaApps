import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../entities/school_image.dart';
import '../repositories/school_repository.dart';

/// Use case: Get school gallery images
class GetSchoolGalleryUseCase {
  final SchoolRepository repository;

  GetSchoolGalleryUseCase(this.repository);

  Future<Result<List<SchoolImage>>> execute(String schoolId) async {
    if (schoolId.trim().isEmpty) {
      return const FailureResult(
        ValidationFailure('School ID cannot be empty'),
      );
    }

    return await repository.getSchoolGallery(schoolId.trim());
  }
}
