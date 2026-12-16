import 'package:flutter_test/flutter_test.dart';

import 'package:nonna_app/core/enums/gender.dart';
import 'package:nonna_app/features/onboarding/presentation/providers/onboarding_types.dart';
import 'package:nonna_app/features/onboarding/presentation/utils/onboarding_baby_helpers.dart';

void main() {
  group('onboardingBabyNameFieldsMode', () {
    test('expecting shows both names when gender not sure (#384)', () {
      expect(
        onboardingBabyNameFieldsMode(
          status: BabyStatus.expecting,
          gender: Gender.unknown,
        ),
        OnboardingBabyNameFieldsMode.expectingBoth,
      );
    });

    test(
      'expecting shows single boy or girl field when gender chosen (#384)',
      () {
        expect(
          onboardingBabyNameFieldsMode(
            status: BabyStatus.expecting,
            gender: Gender.male,
          ),
          OnboardingBabyNameFieldsMode.bornSingleBoy,
        );
        expect(
          onboardingBabyNameFieldsMode(
            status: BabyStatus.expecting,
            gender: Gender.female,
          ),
          OnboardingBabyNameFieldsMode.bornSingleGirl,
        );
      },
    );

    test('born branch uses single field by gender (#47)', () {
      expect(
        onboardingBabyNameFieldsMode(
          status: BabyStatus.born,
          gender: Gender.female,
        ),
        OnboardingBabyNameFieldsMode.bornSingleGirl,
      );
      expect(
        onboardingBabyNameFieldsMode(
          status: BabyStatus.born,
          gender: Gender.male,
        ),
        OnboardingBabyNameFieldsMode.bornSingleBoy,
      );
    });
  });

  group('onboardingShowsUnsureGenderPill', () {
    test('hides unsure pill when already born', () {
      expect(onboardingShowsUnsureGenderPill(BabyStatus.born), isFalse);
      expect(onboardingShowsUnsureGenderPill(BabyStatus.expecting), isTrue);
    });
  });

  group('born birth date helpers (#383)', () {
    test('sanitize clears future dates', () {
      final future = DateTime.now().add(const Duration(days: 30));
      expect(onboardingSanitizeBornBirthDate(future), isNull);
    });

    test('sanitize keeps past dates', () {
      final past = DateTime.now().subtract(const Duration(days: 10));
      expect(onboardingSanitizeBornBirthDate(past), past);
    });

    test('born picker initial clamps future selection to today', () {
      final now = DateTime(2026, 3, 15, 14);
      final future = DateTime(2026, 6, 1);
      final initial = onboardingBornDatePickerInitial(future, now);
      expect(initial, DateTime(2026, 3, 15));
    });
  });

  group('resolveOnboardingBabyName', () {
    test('uses placeholder when no names entered', () {
      expect(
        resolveOnboardingBabyName(
          status: BabyStatus.expecting,
          gender: Gender.unknown,
        ),
        'Baby',
      );
    });

    test('prefers entered boy or girl names', () {
      expect(
        resolveOnboardingBabyName(
          status: BabyStatus.expecting,
          gender: Gender.unknown,
          boyName: 'Liam',
          girlName: 'Olivia',
        ),
        'Liam',
      );
    });

    test('born uses single gender field', () {
      expect(
        resolveOnboardingBabyName(
          status: BabyStatus.born,
          gender: Gender.female,
          girlName: 'Olivia',
        ),
        'Olivia',
      );
    });
  });
}
