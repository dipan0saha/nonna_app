import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import 'package:nonna_app/core/constants/supabase_tables.dart';
import 'package:nonna_app/core/di/providers.dart';
import 'package:nonna_app/features/onboarding/presentation/providers/onboarding_coordinator_provider.dart';
import 'package:nonna_app/features/onboarding/presentation/providers/onboarding_first_moment_draft_provider.dart';
import 'package:nonna_app/features/onboarding/presentation/providers/onboarding_types.dart';
import 'package:nonna_app/features/onboarding/presentation/screens/owner/onboarding_first_moment_screen.dart';
import 'package:nonna_app/core/themes/app_theme.dart';
import 'package:nonna_app/core/themes/colors.dart';

import '../../../helpers/fake_postgrest_builders.dart';
import '../../../helpers/mock_factory.dart';

class _FakeOnboardingCoordinator extends OnboardingCoordinatorNotifier {
  @override
  OnboardingCoordinatorState build() {
    return const OnboardingCoordinatorState(
      babyStatus: BabyStatus.expecting,
      createdBabyProfileId: 'baby-test-1',
    );
  }

  @override
  Future<void> syncStepForRoute(String location) async {}
}

void main() {
  late MockServiceContainer mocks;

  setUp(() {
    mocks = MockFactory.createServiceContainer();
    when(
      mocks.database.select(SupabaseTables.babyProfiles),
    ).thenAnswer((_) => FakePostgrestBuilder([]));
  });

  testWidgets('switches Boy/Girl before adding a name', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseServiceProvider.overrideWithValue(mocks.database),
          onboardingCoordinatorProvider.overrideWith(
            _FakeOnboardingCoordinator.new,
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const OnboardingFirstMomentScreen(),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('Girl'));
    await tester.pump();
    await tester.enterText(
      find.byKey(const Key('onboarding_first_moment_name_input')),
      'Ada',
    );
    await tester.tap(find.widgetWithText(ElevatedButton, '+'));
    await tester.pump();

    expect(find.text('Ada · Girl'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 600));
  });

  testWidgets('Girl segment uses apricot when selected (#380)', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseServiceProvider.overrideWithValue(mocks.database),
          onboardingCoordinatorProvider.overrideWith(
            _FakeOnboardingCoordinator.new,
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const OnboardingFirstMomentScreen(),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('Girl'));
    await tester.pump();

    final segment = tester.widget<AnimatedContainer>(
      find.descendant(
        of: find.byKey(const Key('onboarding_first_moment_girl_segment')),
        matching: find.byType(AnimatedContainer),
      ),
    );
    expect(
      (segment.decoration! as BoxDecoration).color,
      AppColors.girlNameSegmentSelected,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 600));
  });

  testWidgets('allows selecting more than two calendar events', (tester) async {
    final container = ProviderContainer(
      overrides: [
        databaseServiceProvider.overrideWithValue(mocks.database),
        onboardingCoordinatorProvider.overrideWith(
          _FakeOnboardingCoordinator.new,
        ),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const OnboardingFirstMomentScreen(),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('+ Gender Reveal'));
    await tester.tap(find.text('+ Baby Shower'));
    await tester.tap(find.text('+ Due Date'));
    await tester.pump();

    final draft = container.read(onboardingFirstMomentDraftProvider);
    expect(draft.selectedEvents.length, 3);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 600));
    container.dispose();
  });

  testWidgets('restores draft after screen is rebuilt', (tester) async {
    final container = ProviderContainer(
      overrides: [
        databaseServiceProvider.overrideWithValue(mocks.database),
        onboardingCoordinatorProvider.overrideWith(
          _FakeOnboardingCoordinator.new,
        ),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const OnboardingFirstMomentScreen(),
        ),
      ),
    );
    await tester.pump();

    await tester.ensureVisible(find.text('+ Swaddles'));
    await tester.tap(find.text('+ Swaddles'));
    await tester.pump();
    expect(
      container.read(onboardingFirstMomentDraftProvider).selectedRegistry,
      contains('swaddles'),
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const OnboardingFirstMomentScreen(),
        ),
      ),
    );
    await tester.pump();

    final draft = container.read(onboardingFirstMomentDraftProvider);
    expect(draft.selectedRegistry, contains('swaddles'));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 600));
    container.dispose();
  });
}
