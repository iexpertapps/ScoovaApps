import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../../../schools/domain/entities/school.dart';
import '../../../schools/domain/repositories/school_repository.dart';

/// Use case: Create school (Platform Admin)
class CreateSchoolUseCase {
  final SchoolRepository repository;
  
  CreateSchoolUseCase(this.repository);
  
  Future<Result<School>> execute({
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
    if (name.trim().isEmpty) {
      return const FailureResult(
        ValidationFailure('School name cannot be empty'),
      );
    }
    
    return await repository.createSchool(
      name: name.trim(),
      description: description?.trim(),
      shortDescription: shortDescription?.trim(),
      city: city?.trim(),
      country: country?.trim(),
      state: state?.trim(),
      address: address?.trim(),
      postalCode: postalCode?.trim(),
      latitude: latitude,
      longitude: longitude,
      curriculum: curriculum?.trim(),
      schoolType: schoolType?.trim(),
      totalStudents: totalStudents,
      ageRangeMin: ageRangeMin,
      ageRangeMax: ageRangeMax,
      foundedYear: foundedYear,
      website: website?.trim(),
      phone: phone?.trim(),
      email: email?.trim(),
      languagesOffered: languagesOffered,
      facilities: facilities,
      isVerified: isVerified,
      status: status?.trim(),
    );
  }
}

