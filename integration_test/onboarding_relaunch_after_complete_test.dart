import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:nonna_app/core/constants/onboarding_integration_keys.dart';

import 'helpers/onboarding_e2e_shared.dart';
import 'onboarding_owner_flow_test.dart';
import 'ops_supabase_test_support.dart';
import 'test_helper.dart';

/// Cold relaunch after owner onboarding should not flash the owner carousel (#382).
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  const password = 'Password123!';

  group('Owner onboarding relaunch (#382)', () {
    testWidgets(
      'after complete onboarding, relaunch lands on home without carousel',
      (tester) async {
        expect(OpsSupabaseTestSupport.isConfigured, isTrue);

        final email =
            'qa-relaunch-${DateTime.now().millisecondsSinceEpoch}@nonna.qa';
        await OpsSupabaseTestSupport.ensureConfirmedUser(
          email: email,
          password: password,
        );

        await startApp(tester);
        await e2eResetBetweenTests(tester);
        await e2eLoginFromCarousel(tester, email: email, password: password);
        await e2eCompleteOwnerProfile(tester, name: 'QA Relaunch Owner');

        expect(find.text("Create your baby's profile"), findsOneWidget);
        await tester.tap(find.text('Continue'));
        await e2eWaitForText(tester, 'Add your first moment');
        await tester.tap(find.text('Continue'));
        await e2eWaitForText(tester, 'Invite family & friends');
        await tester.tap(find.byKey(OnboardingIntegrationKeys.batchInvitePrimary));

        await e2eWaitForAnyText(
          tester,
          [
            'Waiting for',
            'Days to due date',
            'Due Date Countdown',
            'Every big moment starts somewhere',
            'Family Insight',
            'Gallery',
          ],
          timeout: const Duration(seconds: 45),
        );
        expect(find.byKey(const Key('app_bottom_nav_bar')), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(milliseconds: 100));

        await startApp(tester);

        final carouselHeadline =
            OnboardingIntegrationHelpers.ownerCarouselHeadline;
        final end = DateTime.now().add(const Duration(seconds: 20));
        while (DateTime.now().isBefore(end)) {
          await tester.pump(const Duration(milliseconds: 500));
          if (find.text(carouselHeadline).evaluate().isNotEmpty) {
            fail('Owner carousel flashed after onboarding complete');
          }
          if (find.byKey(const Key('app_bottom_nav_bar')).evaluate().isNotEmpty) {
            break;
          }
        }

        expect(find.byKey(const Key('app_bottom_nav_bar')), findsOneWidget);
        expect(find.text(carouselHeadline), findsNothing);
      },
      timeout: const Timeout(Duration(minutes: 8)),
    );
  });
}
