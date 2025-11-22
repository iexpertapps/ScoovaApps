import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../entities/school.dart';
import '../repositories/school_repository.dart';

/// Use case: Update school profile
class UpdateSchoolProfileUseCase {
  final SchoolRepository repository;
  
  UpdateSchoolProfileUseCase(this.repository);
  
  Future<Result<School>> execute({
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
    if (schoolId.trim().isEmpty) {
      return const FailureResult(
        ValidationFailure('School ID cannot be empty'),
      );
    }
    
    // Validate email if provided
    if (email != null && email.isNotEmpty) {
      final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
      if (!emailRegex.hasMatch(email)) {
        return const FailureResult(
          ValidationFailure('Invalid email format'),
        );
      }
    }
    
    // Validate website URL if provided
    if (website != null && website.isNotEmpty) {
      final urlRegex = RegExp(r'^https?://');
      if (!urlRegex.hasMatch(website)) {
        return const FailureResult(
          ValidationFailure('Website must start with http:// or https://'),
        );
      }
    }
    
    return await repository.updateSchoolProfile(
      schoolId: schoolId.trim(),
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
  }
}

