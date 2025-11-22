import 'package:flutter_test/flutter_test.dart';
import 'package:scoova_mobile/components/navigation/TabsWidget.dart';
import 'package:flutter/material.dart';

void main() {
  group('TabsWidget', () {
    final tabs = ['All', 'Schools', 'Reviews'];

    testWidgets('renders tabs', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TabsWidget(
              tabs: tabs,
              selectedIndex: 0,
              onTabChanged: (_) {},
            ),
          ),
        ),
      );

      expect(find.text('All'), findsOneWidget);
      expect(find.text('Schools'), findsOneWidget);
      expect(find.text('Reviews'), findsOneWidget);
    });
  });
}

