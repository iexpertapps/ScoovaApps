import 'package:flutter_test/flutter_test.dart';
import 'package:scoova_mobile/components/cards/app_card.dart';
import 'package:flutter/material.dart';

void main() {
  group('AppCard', () {
    testWidgets('renders with child', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppCard(
              child: Text('Card Content'),
            ),
          ),
        ),
      );

      expect(find.text('Card Content'), findsOneWidget);
    });

    testWidgets('calls onTap when tapped', (WidgetTester tester) async {
      bool wasTapped = false;
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppCard(
              child: const Text('Card Content'),
              onTap: () {
                wasTapped = true;
              },
            ),
          ),
        ),
      );

      await tester.tap(find.text('Card Content'));
      await tester.pump();

      expect(wasTapped, isTrue);
    });

    testWidgets('renders with different variants', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                AppCard(
                  variant: CardVariant.elevated,
                  child: Text('Elevated'),
                ),
                AppCard(
                  variant: CardVariant.outlined,
                  child: Text('Outlined'),
                ),
                AppCard(
                  variant: CardVariant.flat,
                  child: Text('Flat'),
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Elevated'), findsOneWidget);
      expect(find.text('Outlined'), findsOneWidget);
      expect(find.text('Flat'), findsOneWidget);
    });

    // Add more tests for padding, background color, etc.
  });
}

