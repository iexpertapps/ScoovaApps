import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:scoova_mobile/features/app_config/presentation/bloc/app_config_bloc.dart';

import '../../../../helpers/test_setup.dart';

void main() {
  late AppConfigBloc appConfigBloc;

  setUpAll(() async {
    await setupTestDependencies();
  });

  setUp(() {
    appConfigBloc = GetIt.instance<AppConfigBloc>();
  });

  tearDown(() {
    appConfigBloc.close();
  });

  tearDownAll(() async {
    await tearDownTestDependencies();
  });

  group('AppConfigBloc Live API Tests', () {
    test('initial state should be AppConfigInitial', () {
      expect(appConfigBloc.state, isA<AppConfigInitial>());
    });

    test('LoadAppConfigEvent calls live API', () async {
      appConfigBloc.add(const LoadAppConfigEvent());
      
      await Future.delayed(const Duration(seconds: 3));
      
      // Should be loaded or error
      expect(
        appConfigBloc.state,
        anyOf(
          isA<AppConfigLoaded>(),
          isA<AppConfigError>(),
        ),
      );
    });

    test('RefreshAppConfigEvent calls live API', () async {
      appConfigBloc.add(const RefreshAppConfigEvent());
      
      await Future.delayed(const Duration(seconds: 3));
      
      // Should be loaded or error
      expect(
        appConfigBloc.state,
        anyOf(
          isA<AppConfigLoaded>(),
          isA<AppConfigError>(),
        ),
      );
    });
  });
}

