import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nonna_app/core/themes/app_metrics.dart';
import 'package:nonna_app/core/themes/app_theme.dart';
import 'package:nonna_app/features/onboarding/presentation/widgets/onboarding_buttons.dart';

void main() {
  group('Onboarding buttons', () {
    Future<void> pumpButton(WidgetTester tester, Widget button) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Padding(padding: const EdgeInsets.all(16), child: button),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('primary button renders without layout overflow', (
      tester,
    ) async {
      await pumpButton(
        tester,
        OnboardingPrimaryButton(label: 'Create Account', onPressed: () {}),
      );

      expect(tester.takeException(), isNull);
      final size = tester.getSize(find.byType(ElevatedButton));
      expect(
        size.height,
        greaterThanOrEqualTo(AppMetrics.buttonMinTouchTarget),
      );
      expect(size.height, greaterThanOrEqualTo(50));
    });

    testWidgets('outline button with long label renders without overflow', (
      tester,
    ) async {
      await pumpButton(
        tester,
        OnboardingOutlineButton(
          label: 'Continue with Facebook',
          onPressed: () {},
        ),
      );

      expect(tester.takeException(), isNull);
      final size = tester.getSize(find.byType(OutlinedButton));
      expect(
        size.height,
        greaterThanOrEqualTo(AppMetrics.buttonMinTouchTarget),
      );
      expect(size.height, greaterThanOrEqualTo(50));
    });

    testWidgets('Google OAuth button renders without overflow', (tester) async {
      await pumpButton(tester, OnboardingGoogleButton(onPressed: () {}));

      expect(tester.takeException(), isNull);
      expect(find.text('Continue with Google'), findsOneWidget);
    });
  });
}
