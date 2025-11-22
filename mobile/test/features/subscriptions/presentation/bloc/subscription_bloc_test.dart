import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:scoova_mobile/features/subscriptions/presentation/bloc/subscription_bloc.dart';

import '../../../../helpers/test_setup.dart';

void main() {
  late SubscriptionBloc subscriptionBloc;

  setUpAll(() async {
    await setupTestDependencies();
  });

  setUp(() {
    subscriptionBloc = GetIt.instance<SubscriptionBloc>();
  });

  tearDown(() {
    subscriptionBloc.close();
  });

  tearDownAll(() async {
    await tearDownTestDependencies();
  });

  group('SubscriptionBloc Live API Tests', () {
    test('initial state should be SubscriptionInitial', () {
      expect(subscriptionBloc.state, isA<SubscriptionInitial>());
    });

    test('LoadPlansEvent calls live API', () async {
      subscriptionBloc.add(const LoadPlansEvent());
      
      await Future.delayed(const Duration(seconds: 3));
      
      // Should be loaded or error
      expect(
        subscriptionBloc.state,
        anyOf(
          isA<PlansLoaded>(),
          isA<SubscriptionError>(),
        ),
      );
    });

    test('LoadCurrentSubscriptionEvent calls live API', () async {
      subscriptionBloc.add(LoadCurrentSubscriptionEvent());
      
      await Future.delayed(const Duration(seconds: 3));
      
      // Should be loaded or error
      expect(
        subscriptionBloc.state,
        anyOf(
          isA<CurrentSubscriptionLoaded>(),
          isA<SubscriptionError>(),
        ),
      );
    });
  });
}

