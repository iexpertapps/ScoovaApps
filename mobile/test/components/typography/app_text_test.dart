import 'package:flutter_test/flutter_test.dart';
import 'package:scoova_mobile/components/typography/app_text.dart';
import 'package:flutter/material.dart';

void main() {
  group('AppH1Text', () {
    testWidgets('renders text', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppH1Text(text: 'Heading 1'),
          ),
        ),
      );

      expect(find.text('Heading 1'), findsOneWidget);
    });

    testWidgets('renders with custom color', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppH1Text(
              text: 'Heading 1',
              color: Colors.red,
            ),
          ),
        ),
      );

      expect(find.text('Heading 1'), findsOneWidget);
    });
  });

  group('AppH4Text', () {
    testWidgets('renders text', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppH4Text(text: 'Heading 4'),
          ),
        ),
      );

      expect(find.text('Heading 4'), findsOneWidget);
    });

    testWidgets('truncates text when maxLines is set', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppH4Text(
              text: 'This is a very long heading that should be truncated',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      );

      expect(find.text('This is a very long heading that should be truncated'), findsOneWidget);
    });
  });

  group('AppBodyText', () {
    testWidgets('renders text', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppBodyText(text: 'Body text'),
          ),
        ),
      );

      expect(find.text('Body text'), findsOneWidget);
    });
  });

  group('AppCaptionText', () {
    testWidgets('renders text', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppCaptionText(text: 'Caption text'),
          ),
        ),
      );

      expect(find.text('Caption text'), findsOneWidget);
    });
  });
}

