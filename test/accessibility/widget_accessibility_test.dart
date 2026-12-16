import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nonna_app/core/themes/app_metrics.dart';
import 'package:nonna_app/core/themes/app_theme.dart';
import 'package:nonna_app/core/themes/colors.dart';
import 'package:nonna_app/core/utils/accessibility_helpers.dart';
import 'package:nonna_app/core/widgets/error_view.dart';

void main() {
  group('Widget Accessibility Tests', () {
    group('Button Accessibility', () {
      testWidgets('ElevatedButton has proper semantics', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: ElevatedButton(
                onPressed: () {},
                child: const Text('Submit'),
              ),
            ),
          ),
        );

        expect(find.text('Submit'), findsOneWidget);
        final semantics = tester.getSemantics(find.text('Submit'));
        expect(semantics.label, contains('Submit'));
      });

      testWidgets('ElevatedButton meets minimum touch target size', (
        tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: ElevatedButton(
                onPressed: () {},
                child: const Text('Tap me'),
              ),
            ),
          ),
        );

        final button = tester.getSize(find.byType(ElevatedButton));
        expect(
          button.height,
          greaterThanOrEqualTo(AppMetrics.buttonMinTouchTarget),
        );
      });
    });

    group('Error View Accessibility', () {
      testWidgets('ErrorView has semantic labels', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ErrorView(message: 'Connection failed', onRetry: () {}),
            ),
          ),
        );

        expect(find.text('Connection failed'), findsOneWidget);
        expect(find.text('Retry'), findsOneWidget);
      });

      testWidgets('ErrorView retry button is accessible', (tester) async {
        var retryTapped = false;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ErrorView(
                message: 'Error occurred',
                onRetry: () => retryTapped = true,
              ),
            ),
          ),
        );

        await tester.tap(find.text('Retry'));
        await tester.pumpAndSettle();
        expect(retryTapped, isTrue);
      });
    });

    group('Screen Reader Support', () {
      testWidgets('Buttons have clear labels via helper', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: AccessibilityHelpers.buttonSemantics(
                label: 'Submit form',
                child: ElevatedButton(
                  onPressed: () {},
                  child: const Text('Submit'),
                ),
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();
        final semantics = tester.getSemantics(find.text('Submit'));
        expect(semantics.label, 'Submit form');
      });

      testWidgets('Images have alt text', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: AccessibilityHelpers.imageSemantics(
                label: 'Profile picture of John',
                child: const Icon(Icons.person),
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();
        final semantics = tester.getSemantics(find.byType(Icon));
        expect(semantics.label, 'Profile picture of John');
      });
    });

    group('Touch Target Sizes', () {
      testWidgets('Icon buttons meet minimum size', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: IconButton(icon: const Icon(Icons.close), onPressed: () {}),
            ),
          ),
        );

        await tester.pumpAndSettle();
        final size = tester.getSize(find.byType(IconButton));
        expect(size.width, greaterThanOrEqualTo(44.0));
        expect(size.height, greaterThanOrEqualTo(44.0));
      });
    });
  });

  group('Theme accessibility tokens', () {
    test('primary body text color is defined for light theme', () {
      expect(AppTheme.lightTheme.textTheme.bodyLarge?.color, isNotNull);
      expect(AppColors.textPrimary, isNot(AppColors.white));
    });
  });
}
