import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:nonna_app/core/enums/gender.dart';
import 'package:nonna_app/features/onboarding/presentation/utils/onboarding_first_moment_helpers.dart';

/// In-memory draft for [OnboardingFirstMomentScreen] (survives route back/forward).
@immutable
class OnboardingFirstMomentDraft {
  const OnboardingFirstMomentDraft({
    this.nameGender = Gender.male,
    this.nameInput = '',
    this.nameDrafts = const [],
    this.selectedEvents = const {},
    this.selectedRegistry = const {},
    this.photoPath,
  });

  final Gender nameGender;
  final String nameInput;
  final List<FirstMomentNameDraft> nameDrafts;
  final Set<String> selectedEvents;
  final Set<String> selectedRegistry;
  final String? photoPath;
}

class OnboardingFirstMomentDraftNotifier
    extends Notifier<OnboardingFirstMomentDraft> {
  @override
  OnboardingFirstMomentDraft build() => const OnboardingFirstMomentDraft();

  void replace(OnboardingFirstMomentDraft draft) {
    state = draft;
  }

  void clear() {
    state = const OnboardingFirstMomentDraft();
  }
}

final onboardingFirstMomentDraftProvider = NotifierProvider<
    OnboardingFirstMomentDraftNotifier,
    OnboardingFirstMomentDraft>(OnboardingFirstMomentDraftNotifier.new);
