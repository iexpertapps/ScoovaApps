import 'dart:io';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../repositories/school_repository.dart';

/// Use case: Upload school image
class UploadSchoolImageUseCase {
  final SchoolRepository repository;
  
  UploadSchoolImageUseCase(this.repository);
  
  Future<Result<String>> execute({
    required String schoolId,
    required File imageFile,
    String? caption,
    int? order,
  }) async {
    if (schoolId.trim().isEmpty) {
      return const FailureResult(
        ValidationFailure('School ID cannot be empty'),
      );
    }
    
    // Validate file exists
    if (!await imageFile.exists()) {
      return const FailureResult(
        ValidationFailure('Image file does not exist'),
      );
    }
    
    // Validate file size (max 10MB)
    final fileSize = await imageFile.length();
    const maxSize = 10 * 1024 * 1024; // 10MB
    if (fileSize > maxSize) {
      return const FailureResult(
        ValidationFailure('Image file size must be less than 10MB'),
      );
    }
    
    return await repository.uploadSchoolImage(
      schoolId: schoolId.trim(),
      imageFile: imageFile,
      caption: caption,
      order: order,
    );
  }
}

