import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:nonna_app/features/onboarding/presentation/providers/onboarding_types.dart';

/// In-memory draft for [OnboardingCreateBabyScreen] (survives route back/forward).
@immutable
class OnboardingCreateBabyDraft {
  const OnboardingCreateBabyDraft({
    this.babyStatus = BabyStatus.expecting,
    this.genderPill = 'Not sure yet',
    this.selectedDate,
    this.boyName = '',
    this.girlName = '',
    this.photoPath,
  });

  final BabyStatus babyStatus;
  final String genderPill;
  final DateTime? selectedDate;
  final String boyName;
  final String girlName;
  final String? photoPath;

  OnboardingCreateBabyDraft copyWith({
    BabyStatus? babyStatus,
    String? genderPill,
    DateTime? selectedDate,
    bool clearSelectedDate = false,
    String? boyName,
    String? girlName,
    String? photoPath,
    bool clearPhotoPath = false,
  }) {
    return OnboardingCreateBabyDraft(
      babyStatus: babyStatus ?? this.babyStatus,
      genderPill: genderPill ?? this.genderPill,
      selectedDate:
          clearSelectedDate ? null : (selectedDate ?? this.selectedDate),
      boyName: boyName ?? this.boyName,
      girlName: girlName ?? this.girlName,
      photoPath: clearPhotoPath ? null : (photoPath ?? this.photoPath),
    );
  }
}

class OnboardingCreateBabyDraftNotifier
    extends Notifier<OnboardingCreateBabyDraft> {
  @override
  OnboardingCreateBabyDraft build() => const OnboardingCreateBabyDraft();

  void replace(OnboardingCreateBabyDraft draft) {
    state = draft;
  }

  void patch({
    BabyStatus? babyStatus,
    String? genderPill,
    DateTime? selectedDate,
    bool clearSelectedDate = false,
    String? boyName,
    String? girlName,
    String? photoPath,
    bool clearPhotoPath = false,
  }) {
    state = state.copyWith(
      babyStatus: babyStatus,
      genderPill: genderPill,
      selectedDate: selectedDate,
      clearSelectedDate: clearSelectedDate,
      boyName: boyName,
      girlName: girlName,
      photoPath: photoPath,
      clearPhotoPath: clearPhotoPath,
    );
  }
}

final onboardingCreateBabyDraftProvider = NotifierProvider<
    OnboardingCreateBabyDraftNotifier,
    OnboardingCreateBabyDraft>(OnboardingCreateBabyDraftNotifier.new);
