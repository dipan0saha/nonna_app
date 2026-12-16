import 'package:nonna_app/core/enums/gender.dart';
import 'package:nonna_app/features/onboarding/presentation/providers/onboarding_types.dart';

/// Which name inputs to show on create-baby (prototype `renderNameFields`).
enum OnboardingBabyNameFieldsMode {
  expectingBoth,
  bornSingleBoy,
  bornSingleGirl,
}

OnboardingBabyNameFieldsMode onboardingBabyNameFieldsMode({
  required BabyStatus status,
  required Gender gender,
}) {
  if (status == BabyStatus.expecting && gender == Gender.unknown) {
    return OnboardingBabyNameFieldsMode.expectingBoth;
  }
  if (gender == Gender.female) {
    return OnboardingBabyNameFieldsMode.bornSingleGirl;
  }
  if (gender == Gender.male) {
    return OnboardingBabyNameFieldsMode.bornSingleBoy;
  }
  return OnboardingBabyNameFieldsMode.expectingBoth;
}

DateTime onboardingDateAtMidnight(DateTime date) =>
    DateTime(date.year, date.month, date.day);

/// True when [date] is after today (local calendar day).
bool onboardingBirthDateIsInFuture(DateTime date) {
  final today = onboardingDateAtMidnight(DateTime.now());
  return onboardingDateAtMidnight(date).isAfter(today);
}

/// Clears or keeps [date] when switching to already-born (#383).
DateTime? onboardingSanitizeBornBirthDate(DateTime? date) {
  if (date == null) return null;
  if (onboardingBirthDateIsInFuture(date)) return null;
  return date;
}

/// Picker initial date for already-born (never after today).
DateTime onboardingBornDatePickerInitial(DateTime? selected, DateTime now) {
  final today = onboardingDateAtMidnight(now);
  if (selected == null) return today;
  final picked = onboardingDateAtMidnight(selected);
  if (picked.isAfter(today)) return today;
  return selected;
}

bool onboardingShowsUnsureGenderPill(BabyStatus status) =>
    status == BabyStatus.expecting;

/// Resolves the primary `baby_profiles.name` from optional onboarding fields.
String resolveOnboardingBabyName({
  required BabyStatus status,
  required Gender gender,
  String? boyName,
  String? girlName,
  String? bornName,
}) {
  final boy = boyName?.trim() ?? '';
  final girl = girlName?.trim() ?? '';
  final single = bornName?.trim() ?? '';

  if (status == BabyStatus.born) {
    if (single.isNotEmpty) return single;
    if (gender == Gender.female && girl.isNotEmpty) return girl;
    if (boy.isNotEmpty) return boy;
    if (girl.isNotEmpty) return girl;
    return 'Baby';
  }

  if (boy.isNotEmpty && girl.isEmpty) return boy;
  if (girl.isNotEmpty && boy.isEmpty) return girl;
  if (boy.isNotEmpty) return boy;
  if (girl.isNotEmpty) return girl;
  return 'Baby';
}
