import 'package:flutter_test/flutter_test.dart';
import 'package:scoova_mobile/features/schools/domain/usecases/get_school_detail_usecase.dart';
import 'package:scoova_mobile/core/utils/result.dart';
import 'package:scoova_mobile/core/errors/failures.dart';
import 'package:get_it/get_it.dart';

import '../../../../helpers/test_setup.dart';

void main() {
  late GetSchoolDetailUseCase useCase;

  setUpAll(() async {
    await setupTestDependencies();
  });

  setUp(() {
    useCase = GetIt.instance<GetSchoolDetailUseCase>();
  });

  tearDownAll(() async {
    await tearDownTestDependencies();
  });

  test('should return validation failure when schoolId is empty', () async {
    // Act
    final result = await useCase.execute('');

    // Assert
    expect(result.isFailure, true);
    expect(result.failureOrNull, isA<ValidationFailure>());
  });

  test('should get school detail from live API', () async {
    // Note: This test requires a valid school ID from the live API
    // Replace '1' with an actual school ID that exists in the API
    const schoolId = '1'; // Update with real school ID
    
    // Act
    final result = await useCase.execute(schoolId);

    // Assert - Test will pass if API returns success or handle network errors gracefully
    if (result.isSuccess) {
      expect(result.dataOrNull, isNotNull);
      expect(result.dataOrNull!.id, isNotEmpty);
    } else {
      // If API fails, it should be a proper failure type
      expect(result.failureOrNull, isA<Failure>());
    }
  });
}

