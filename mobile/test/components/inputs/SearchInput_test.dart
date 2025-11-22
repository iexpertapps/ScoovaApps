import 'package:flutter_test/flutter_test.dart';
import 'package:scoova_mobile/components/inputs/SearchInput.dart';
import 'package:flutter/material.dart';

void main() {
  group('SearchInput (AppSearchField)', () {
    testWidgets('renders search field', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppSearchField(),
          ),
        ),
      );

      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('shows clear button when text is entered', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppSearchField(),
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), 'test');
      await tester.pump();

      expect(find.byIcon(Icons.clear), findsOneWidget);
    });
  });
}

