import 'package:flutter_test/flutter_test.dart';
import 'package:scoova_mobile/components/navigation/app_bottom_nav.dart';
import 'package:flutter/material.dart';

void main() {
  group('AppBottomNav', () {
    testWidgets('renders with items', (WidgetTester tester) async {
      const items = [
        BottomNavItem(label: 'Home', icon: Icons.home),
        BottomNavItem(label: 'Search', icon: Icons.search),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: AppBottomNav(
              items: items,
              currentIndex: 0,
              onTap: (_) {},
            ),
          ),
        ),
      );

      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Search'), findsOneWidget);
    });

    testWidgets('calls onTap when item is tapped', (WidgetTester tester) async {
      int? tappedIndex;
      const items = [
        BottomNavItem(label: 'Home', icon: Icons.home),
        BottomNavItem(label: 'Search', icon: Icons.search),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: AppBottomNav(
              items: items,
              currentIndex: 0,
              onTap: (index) {
                tappedIndex = index;
              },
            ),
          ),
        ),
      );

      await tester.tap(find.text('Search'));
      await tester.pump();

      expect(tappedIndex, equals(1));
    });

    // Add more tests for badges, selected state, etc.
  });
}

