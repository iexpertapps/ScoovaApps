import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:scoova_mobile/features/subscriptions/presentation/screens/subscription_screen.dart';
import 'package:scoova_mobile/features/subscriptions/presentation/bloc/subscription_bloc.dart';

import '../../../../helpers/test_setup.dart';

void main() {
  setUpAll(() async {
    await setupTestDependencies();
  });

  tearDownAll(() async {
    await tearDownTestDependencies();
  });

  group('SubscriptionScreen', () {
    testWidgets('displays subscription screen with title',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider(
            create: (context) => GetIt.instance<SubscriptionBloc>(),
            child: const SubscriptionScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify AppBar title
      expect(find.text('Subscription'), findsOneWidget);
    });
  });
}
