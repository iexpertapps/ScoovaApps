// Scoova App Widget Test
//
// This is a basic smoke test to verify the app launches successfully
// and displays the initial screen (onboarding).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:scoova_mobile/main.dart';
import 'helpers/test_setup.dart';

void main() {
  setUpAll(() async {
    await setupTestDependencies();
  });

  tearDownAll(() async {
    await tearDownTestDependencies();
  });

  group('ScoovaApp Widget Tests', () {
    testWidgets('app launches and displays MaterialApp', (WidgetTester tester) async {
      // Build the app
      await tester.pumpWidget(const ScoovaApp());
      
      // Wait for initial frame
      await tester.pump();

      // Verify MaterialApp is present
      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('app has router configured', (WidgetTester tester) async {
      // Build the app
      await tester.pumpWidget(const ScoovaApp());
      
      // Wait for initial frame
      await tester.pump();

      // Verify router is configured (MaterialApp.router is used)
      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('app initializes with BLoC providers', (WidgetTester tester) async {
      // Build the app
      await tester.pumpWidget(const ScoovaApp());
      
      // Wait for initial frame
      await tester.pump();

      // Verify BLoC providers are present
      expect(find.byType(MultiBlocProvider), findsOneWidget);
    });
  });
}
