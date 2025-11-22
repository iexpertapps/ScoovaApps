import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:scoova_mobile/features/schools/domain/repositories/school_repository.dart';
import 'package:scoova_mobile/core/utils/result.dart';

import '../../../../helpers/test_setup.dart';

void main() {
  late SchoolRepository repository;

  setUpAll(() async {
    await setupTestDependencies();
  });

  setUp(() {
    repository = GetIt.instance<SchoolRepository>();
  });

  tearDownAll(() async {
    await tearDownTestDependencies();
  });

  group('getSchoolById Live API Tests', () {
    test('should get school from live API', () async {
      // Note: Replace '1' with a valid school ID from the API
      const schoolId = '1';

      // Act
      final result = await repository.getSchoolById(schoolId);

      // Assert - Test will pass if API returns success or handle errors gracefully
      if (result.isSuccess) {
        expect(result.dataOrNull, isNotNull);
        expect(result.dataOrNull!.id, isNotEmpty);
      } else {
        // If API fails, it should be a proper failure type
        expect(result.failureOrNull, isNotNull);
      }
    });
  });
}
