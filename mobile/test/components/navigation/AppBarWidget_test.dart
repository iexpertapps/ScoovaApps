import 'package:flutter_test/flutter_test.dart';
import 'package:scoova_mobile/components/navigation/AppBarWidget.dart';
import 'package:flutter/material.dart';

void main() {
  group('AppBarWidget (AppAppBar)', () {
    testWidgets('renders with title', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            appBar: AppAppBar(title: 'Test AppBar'),
            body: Center(child: Text('Body')),
          ),
        ),
      );

      expect(find.text('Test AppBar'), findsOneWidget);
    });
  });
}

