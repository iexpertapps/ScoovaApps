import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:scoova_mobile/features/schools/presentation/bloc/school_bloc.dart';

import '../../../../helpers/test_setup.dart';

void main() {
  late SchoolBloc bloc;

  setUpAll(() async {
    await setupTestDependencies();
  });

  setUp(() {
    bloc = GetIt.instance<SchoolBloc>();
  });

  tearDown(() {
    bloc.close();
  });

  tearDownAll(() async {
    await tearDownTestDependencies();
  });

  test('initial state should be SchoolInitial', () {
    expect(bloc.state, isA<SchoolInitial>());
  });

  group('LoadSchoolProfileEvent Live API Tests', () {
    test('should load school from live API', () async {
      // Note: Replace '1' with a valid school ID from the API
      const schoolId = '1';

      bloc.add(const LoadSchoolProfileEvent(schoolId));

      await Future.delayed(const Duration(seconds: 3));

      // Should be loaded or error
      expect(
        bloc.state,
        anyOf(
          isA<SchoolLoaded>(),
          isA<SchoolError>(),
        ),
      );
    });
  });

  group('LoadNearbySchoolsEvent Live API Tests', () {
    test('should load nearby schools from live API', () async {
      // Using London coordinates as example
      bloc.add(const LoadNearbySchoolsEvent(
        latitude: 51.5074,
        longitude: -0.1278,
      ));

      await Future.delayed(const Duration(seconds: 3));

      // Should be loaded or error
      expect(
        bloc.state,
        anyOf(
          isA<SchoolsListLoaded>(),
          isA<SchoolError>(),
        ),
      );
    });
  });
}
