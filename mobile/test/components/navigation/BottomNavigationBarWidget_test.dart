import 'package:flutter_test/flutter_test.dart';
import 'package:scoova_mobile/components/navigation/BottomNavigationBarWidget.dart';
import 'package:scoova_mobile/components/navigation/app_bottom_nav.dart';
import 'package:flutter/material.dart';

void main() {
  group('BottomNavigationBarWidget', () {
    const items = [
      BottomNavItem(label: 'Home', icon: Icons.home),
      BottomNavItem(label: 'Search', icon: Icons.search),
    ];

    testWidgets('renders with items', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: BottomNavigationBarWidget(
              items: items,
              currentIndex: 0,
              onTap: (_) {},
            ),
            body: const Center(child: Text('Body')),
          ),
        ),
      );

      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Search'), findsOneWidget);
    });
  });
}

