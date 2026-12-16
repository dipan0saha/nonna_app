import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nonna_app/core/constants/onboarding_integration_keys.dart';
import 'package:nonna_app/core/di/providers.dart';
import 'package:nonna_app/core/navigation/navigation_service.dart';
import 'package:nonna_app/features/onboarding/presentation/providers/onboarding_coordinator_provider.dart';
import 'package:nonna_app/features/onboarding/presentation/providers/onboarding_routes.dart';
import 'package:nonna_app/features/onboarding/presentation/providers/onboarding_types.dart';

import '../ops_supabase_test_support.dart';

Future<void> e2ePumpFor(WidgetTester tester, Duration duration) async {
  final end = DateTime.now().add(duration);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 500));
  }
}

Future<void> e2eResetBetweenTests(WidgetTester tester) async {
  await OpsSupabaseTestSupport.signOut();
  try {
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    final storage = container.read(localStorageServiceProvider);
    if (storage.isInitialized) {
      await storage.setOnboardingCompleted(false);
      await storage.clearOnboardingCoordinatorState();
    }
  } catch (_) {}
}

Future<void> e2eLoginFromSignupScreen(
  WidgetTester tester, {
  required String email,
  required String password,
}) async {
  await tester.tap(find.byKey(const Key('onboarding_signup_login_link')));
  await e2ePumpFor(tester, const Duration(seconds: 2));
  await tester.enterText(
    find.byKey(OnboardingIntegrationKeys.loginEmail),
    email,
  );
  await tester.enterText(
    find.byKey(OnboardingIntegrationKeys.loginPassword),
    password,
  );
  await tester.tap(find.text('Sign In'));
  await e2ePumpFor(tester, const Duration(seconds: 6));
}

Future<void> e2eLoginFromCarousel(
  WidgetTester tester, {
  required String email,
  required String password,
}) async {
  if (find.text('Skip').evaluate().isEmpty) {
    NavigationService.goTo(OnboardingRoutes.ownerCarousel);
    await e2ePumpFor(tester, const Duration(seconds: 2));
  }
  await tester.tap(find.text('Skip'));
  await e2ePumpFor(tester, const Duration(seconds: 3));
  expect(find.text('Create Account'), findsOneWidget);
  await e2eLoginFromSignupScreen(tester, email: email, password: password);
  expect(find.text('Complete your profile'), findsOneWidget);
}

Future<void> e2eWaitForText(
  WidgetTester tester,
  String text, {
  Duration timeout = const Duration(seconds: 30),
}) async {
  final end = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 500));
    if (find.text(text).evaluate().isNotEmpty) return;
  }
  expect(find.text(text), findsOneWidget);
}

Future<String?> e2eWaitForAnyText(
  WidgetTester tester,
  List<String> options, {
  Duration timeout = const Duration(seconds: 20),
}) async {
  final end = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 500));
    for (final option in options) {
      if (find.textContaining(option).evaluate().isNotEmpty) return option;
    }
  }
  return null;
}

Future<void> e2eCompleteOwnerProfile(
  WidgetTester tester, {
  String name = 'QA Tester',
}) async {
  final container = ProviderScope.containerOf(
    tester.element(find.byType(MaterialApp)),
  );
  await container
      .read(onboardingCoordinatorProvider.notifier)
      .setPath(OnboardingPath.owner);

  await tester.enterText(
    find.byKey(OnboardingIntegrationKeys.completeProfileName),
    name,
  );
  await tester.tap(find.byKey(const Key('onboarding_complete_profile_terms')));
  await tester.pump(const Duration(milliseconds: 300));

  await tester.ensureVisible(find.text('Continue'));
  await tester.tap(find.text('Continue'));

  final advanced = await e2eWaitForAnyText(
    tester,
    [
      "Create your baby's profile",
      'Welcome to',
      "You're officially an Owner!",
    ],
  );

  if (advanced == "Create your baby's profile") return;

  await OpsSupabaseTestSupport.ensureUserProfile(name);
  await container
      .read(onboardingCoordinatorProvider.notifier)
      .advanceToRoute(OnboardingRoutes.ownerCreateBaby);
  NavigationService.goTo(OnboardingRoutes.ownerCreateBaby);
  await e2eWaitForText(tester, "Create your baby's profile");
}
