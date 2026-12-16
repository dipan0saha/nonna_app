import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:nonna_app/core/constants/onboarding_integration_keys.dart';

import 'helpers/onboarding_e2e_shared.dart';
import 'ops_supabase_test_support.dart';
import 'test_helper.dart';

/// Owner onboarding combinations on a real device/emulator (create baby + first moment).
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  const password = 'Password123!';

  Future<void> loginFreshOwner(WidgetTester tester, String email) async {
    await OpsSupabaseTestSupport.ensureConfirmedUser(
      email: email,
      password: password,
    );
    await startApp(tester);
    await e2eResetBetweenTests(tester);
    await e2eLoginFromCarousel(tester, email: email, password: password);
    await e2eCompleteOwnerProfile(tester, name: 'QA Combo Owner');
  }

  group('Owner onboarding combinations (device)', () {
    testWidgets(
      'expecting: names, back/forward drafts, girl toggle, three events',
      (tester) async {
        expect(OpsSupabaseTestSupport.isConfigured, isTrue);

        final email =
            'qa-combo-exp-${DateTime.now().millisecondsSinceEpoch}@nonna.qa';
        await loginFreshOwner(tester, email);

        expect(find.text("Create your baby's profile"), findsOneWidget);

        await tester.enterText(
          find.byKey(const Key('onboarding_create_baby_boy_name')),
          'Liam',
        );
        await tester.enterText(
          find.byKey(const Key('onboarding_create_baby_girl_name')),
          'Olivia',
        );
        await tester.pump(const Duration(milliseconds: 300));
        await tester.tap(find.text('Continue'));
        await e2eWaitForText(tester, 'Add your first moment');

        await tester.tap(find.text('Girl'));
        await tester.pump(const Duration(milliseconds: 300));
        await tester.enterText(
          find.byKey(OnboardingIntegrationKeys.firstMomentNameInput),
          'Maya',
        );
        await tester.tap(find.widgetWithText(ElevatedButton, '+'));
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.text('Maya · Girl'), findsOneWidget);

        await tester.ensureVisible(find.text('+ Gender Reveal'));
        await tester.tap(find.text('+ Gender Reveal'));
        await tester.tap(find.text('+ Baby Shower'));
        await tester.tap(find.text('+ Due Date'));
        await tester.pump(const Duration(milliseconds: 300));
        await tester.ensureVisible(find.text('+ Swaddles'));
        await tester.tap(find.text('+ Swaddles'));
        await tester.pump(const Duration(milliseconds: 300));

        await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
        await e2ePumpFor(tester, const Duration(seconds: 3));
        expect(find.text("Create your baby's profile"), findsOneWidget);

        final boyField = tester.widget<TextFormField>(
          find.byKey(const Key('onboarding_create_baby_boy_name')),
        );
        expect(boyField.controller?.text, 'Liam');

        await tester.tap(find.text('Continue'));
        await e2eWaitForText(tester, 'Add your first moment');
        expect(find.text('Maya · Girl'), findsOneWidget);

        await tester.tap(find.text('Continue'));
        await e2eWaitForText(tester, 'Invite family & friends');
      },
      timeout: const Timeout(Duration(minutes: 6)),
    );

    testWidgets(
      'already born: single name field and first-moment born layout',
      (tester) async {
        expect(OpsSupabaseTestSupport.isConfigured, isTrue);

        final email =
            'qa-combo-born-${DateTime.now().millisecondsSinceEpoch}@nonna.qa';
        await loginFreshOwner(tester, email);

        expect(find.text("Create your baby's profile"), findsOneWidget);
        await tester.tap(find.text('Already Born'));
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.text('Date of Birth'), findsOneWidget);
        expect(find.text("Girl's name (optional)"), findsNothing);

        await tester.enterText(
          find.byKey(const Key('onboarding_create_baby_born_name')),
          'Noah',
        );
        await tester.pump(const Duration(milliseconds: 300));
        await tester.tap(find.text('Continue'));
        await e2eWaitForText(tester, 'Add your first moment');

        expect(find.text('Upload your first photo'), findsOneWidget);
        expect(find.text('Suggest a name'), findsNothing);

        await tester.tap(find.text('Continue'));
        await e2eWaitForText(tester, 'Invite family & friends');
      },
      timeout: const Timeout(Duration(minutes: 6)),
    );
  });
}
