import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'package:nonna_app/core/themes/nonna_theme_extension.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import 'package:nonna_app/core/constants/first_moment_presets.dart';
import 'package:nonna_app/core/themes/colors.dart';
import 'package:nonna_app/core/constants/supabase_tables.dart';
import 'package:nonna_app/core/di/providers.dart';
import 'package:nonna_app/core/enums/gender.dart';
import 'package:nonna_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:nonna_app/features/onboarding/presentation/providers/onboarding_coordinator_provider.dart';
import 'package:nonna_app/features/onboarding/presentation/providers/onboarding_first_moment_draft_provider.dart';
import 'package:nonna_app/features/onboarding/presentation/providers/onboarding_routes.dart';
import 'package:nonna_app/features/onboarding/presentation/providers/onboarding_types.dart';
import 'package:nonna_app/features/onboarding/presentation/utils/onboarding_first_moment_helpers.dart';
import 'package:nonna_app/features/onboarding/presentation/widgets/onboarding_buttons.dart';
import 'package:nonna_app/features/onboarding/presentation/widgets/onboarding_carousel.dart';
import 'package:nonna_app/features/onboarding/presentation/widgets/onboarding_fields.dart';
import 'package:nonna_app/features/onboarding/presentation/widgets/onboarding_scaffold.dart';

/// First Moment step — expecting vs born variants; all skippable.
class OnboardingFirstMomentScreen extends ConsumerStatefulWidget {
  const OnboardingFirstMomentScreen({super.key});

  @override
  ConsumerState<OnboardingFirstMomentScreen> createState() =>
      _OnboardingFirstMomentScreenState();
}

class _OnboardingFirstMomentScreenState
    extends ConsumerState<OnboardingFirstMomentScreen> {
  final _nameInputController = TextEditingController();
  final _picker = ImagePicker();

  var _syncedStep = false;
  var _draftListenersAttached = false;
  var _isSaving = false;
  String? _saveError;
  var _nameGender = Gender.male;
  final _nameDrafts = <FirstMomentNameDraft>[];
  final _selectedEvents = <String>{};
  final _selectedRegistry = <String>{};
  XFile? _photoFile;
  DateTime? _expectedBirthDate;
  DateTime? _actualBirthDate;
  String? _babyProfileId;
  Timer? _loadDatesTimer;

  void _syncDraft() {
    ref.read(onboardingFirstMomentDraftProvider.notifier).replace(
          OnboardingFirstMomentDraft(
            nameGender: _nameGender,
            nameInput: _nameInputController.text,
            nameDrafts: List<FirstMomentNameDraft>.from(_nameDrafts),
            selectedEvents: Set<String>.from(_selectedEvents),
            selectedRegistry: Set<String>.from(_selectedRegistry),
            photoPath: _photoFile?.path,
          ),
        );
  }

  void _attachDraftListeners() {
    if (_draftListenersAttached) return;
    _draftListenersAttached = true;
    _nameInputController.addListener(_syncDraft);
  }

  @override
  void dispose() {
    _loadDatesTimer?.cancel();
    _nameInputController.removeListener(_syncDraft);
    _nameInputController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_syncedStep) return;
    _syncedStep = true;

    final draft = ref.read(onboardingFirstMomentDraftProvider);
    _nameGender = draft.nameGender;
    _nameDrafts
      ..clear()
      ..addAll(draft.nameDrafts);
    _selectedEvents
      ..clear()
      ..addAll(draft.selectedEvents);
    _selectedRegistry
      ..clear()
      ..addAll(draft.selectedRegistry);
    _nameInputController.text = draft.nameInput;
    if (draft.photoPath != null) {
      _photoFile = XFile(draft.photoPath!);
    }
    _attachDraftListeners();

    _babyProfileId =
        ref.read(onboardingCoordinatorProvider).createdBabyProfileId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Defer I/O and coordinator persist so the first frames stay responsive.
      SchedulerBinding.instance.scheduleFrameCallback((_) {
        unawaited(
          ref
              .read(onboardingCoordinatorProvider.notifier)
              .syncStepForRoute(OnboardingRoutes.ownerFirstMoment),
        );
      });
      _loadDatesTimer?.cancel();
      _loadDatesTimer = Timer(const Duration(milliseconds: 500), () {
        if (!mounted) return;
        unawaited(_loadBabyDates());
      });
    });
  }

  Widget _repaintCard(Widget child) => RepaintBoundary(child: child);

  Future<void> _loadBabyDates() async {
    final babyId = _babyProfileId;
    if (babyId == null) return;
    try {
      final row = await ref
          .read(databaseServiceProvider)
          .select(SupabaseTables.babyProfiles)
          .eq('id', babyId)
          .maybeSingle();
      if (!mounted || row == null) return;
      setState(() {
        final expected = row['expected_birth_date'] as String?;
        final actual = row['actual_birth_date'] as String?;
        _expectedBirthDate = expected != null ? DateTime.parse(expected) : null;
        _actualBirthDate = actual != null ? DateTime.parse(actual) : null;
      });
    } catch (e) {
      debugPrint('⚠️ Could not load baby dates for First Moment: $e');
    }
  }

  BabyStatus get _babyStatus =>
      ref.read(onboardingCoordinatorProvider).babyStatus ??
      BabyStatus.expecting;

  Future<void> _handleBack() async {
    _syncDraft();
    final route =
        await ref.read(onboardingCoordinatorProvider.notifier).goBack();
    if (!mounted) return;
    if (route != null) context.go(route);
  }

  void _toggleEvent(String id) {
    setState(() {
      if (_selectedEvents.contains(id)) {
        _selectedEvents.remove(id);
      } else {
        _selectedEvents.add(id);
      }
      _syncDraft();
    });
  }

  void _toggleRegistry(String id) {
    setState(() {
      if (_selectedRegistry.contains(id)) {
        _selectedRegistry.remove(id);
      } else {
        _selectedRegistry.add(id);
      }
      _syncDraft();
    });
  }

  void _addNameSuggestion() {
    final value = _nameInputController.text.trim();
    if (value.isEmpty) return;
    setState(() {
      _nameDrafts.add(FirstMomentNameDraft(name: value, gender: _nameGender));
      _nameInputController.clear();
      _syncDraft();
    });
  }

  Future<void> _pickPhoto() async {
    try {
      final picked = await _picker.pickImage(source: ImageSource.gallery);
      if (picked != null && mounted) {
        setState(() {
          _photoFile = picked;
          _syncDraft();
        });
      }
    } catch (e) {
      debugPrint('Error picking photo: $e');
    }
  }

  Future<void> _handleContinue() async {
    if (_isSaving) return;
    final userId = ref.read(currentAuthUserProvider)?.id;
    final babyId = _babyProfileId;
    if (userId == null || babyId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Baby profile not found. Go back and try again.'),
        ),
      );
      return;
    }

    setState(() {
      _isSaving = true;
      _saveError = null;
    });

    final result = await persistFirstMomentContent(
      database: ref.read(databaseServiceProvider),
      storage: ref.read(storageServiceProvider),
      babyProfileId: babyId,
      userId: userId,
      babyStatus: _babyStatus,
      expectedBirthDate: _expectedBirthDate,
      actualBirthDate: _actualBirthDate,
      nameDrafts: _nameDrafts,
      selectedEventIds: _selectedEvents,
      selectedRegistryIds: _selectedRegistry,
      photoFile: _babyStatus == BabyStatus.born ? _photoFile : null,
    );

    if (!mounted) return;
    if (!result.success) {
      setState(() {
        _isSaving = false;
        _saveError = result.error;
      });
      return;
    }

    ref.read(onboardingFirstMomentDraftProvider.notifier).clear();

    final nextRoute = OnboardingRoutes.ownerInvite;
    await ref
        .read(onboardingCoordinatorProvider.notifier)
        .advanceToRoute(nextRoute);
    if (mounted) context.go(nextRoute);
  }

  Widget _buildNameCard() {
    return _repaintCard(
      OnboardingMomentCard(
        title: 'Suggest a name',
        children: [
          const OnboardingSupportText('Seeds the vote in Family Fun'),
          const SizedBox(height: 10),
          OnboardingSegmentedControl(
            leftLabel: 'Boy',
            rightLabel: 'Girl',
            isLeftSelected: _nameGender == Gender.male,
            rightSegmentKey: const Key('onboarding_first_moment_girl_segment'),
            rightSelectedBackgroundColor: AppColors.girlNameSegmentSelected,
            rightSelectedForegroundColor: context.nonnaTheme.peachDark,
            onLeftTap: () => setState(() {
              _nameGender = Gender.male;
              _syncDraft();
            }),
            onRightTap: () => setState(() {
              _nameGender = Gender.female;
              _syncDraft();
            }),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OnboardingTextField(
                  controller: _nameInputController,
                  hint: 'Add a name...',
                  textCapitalization: TextCapitalization.words,
                  fieldKey: const Key('onboarding_first_moment_name_input'),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 48,
                width: 48,
                child: ElevatedButton(
                  onPressed: _addNameSuggestion,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: context.nonnaTheme.primaryButtonForeground,
                    padding: EdgeInsets.zero,
                  ),
                  child: const Text('+', style: TextStyle(fontSize: 20)),
                ),
              ),
            ],
          ),
          if (_nameDrafts.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _nameDrafts.map((draft) {
                final genderLabel =
                    draft.gender == Gender.female ? 'Girl' : 'Boy';
                return Chip(
                  label: Text('${draft.name} · $genderLabel'),
                  backgroundColor: context.nonnaTheme.sageTint,
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPhotoCard() {
    return _repaintCard(
      OnboardingMomentCard(
        title: 'Upload your first photo',
        children: [
          const OnboardingSupportText('From your camera or library'),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: _isSaving ? null : _pickPhoto,
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  height: 120,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outline,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: _photoFile != null
                      ? Icon(
                          Icons.check_circle,
                          color: context.nonnaTheme.sageDark,
                        )
                      : Icon(
                          Icons.add_a_photo_outlined,
                          color: context.nonnaTheme.muted,
                        ),
                ),
                const SizedBox(height: 8),
                Text(
                  _photoFile != null ? 'Photo selected' : 'Add a photo',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: context.nonnaTheme.sageDark,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEventsCard(List<FirstMomentEventPreset> presets) {
    return _repaintCard(
      OnboardingMomentCard(
        title: 'Add a calendar event',
        children: [
          OnboardingSupportText(
            _babyStatus == BabyStatus.expecting
                ? 'AI-suggested for this stage'
                : 'AI-suggested for newborns',
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: presets
                .map(
                  (p) => OnboardingChip(
                    label: '+ ${p.label}',
                    selected: _selectedEvents.contains(p.id),
                    onTap: () => _toggleEvent(p.id),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildRegistryCard(List<FirstMomentRegistryPreset> presets) {
    return _repaintCard(
      OnboardingMomentCard(
        title: 'Add a registry item',
        children: [
          OnboardingSupportText(
            _babyStatus == BabyStatus.expecting
                ? 'AI-suggested for this stage'
                : 'AI-suggested for newborns',
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: presets
                .map(
                  (p) => OnboardingChip(
                    label: '+ ${p.label}',
                    selected: _selectedRegistry.contains(p.id),
                    onTap: () => _toggleRegistry(p.id),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isExpecting = _babyStatus == BabyStatus.expecting;
    final eventPresets = isExpecting
        ? FirstMomentPresets.expectingEvents
        : FirstMomentPresets.bornEvents;
    final registryPresets = isExpecting
        ? FirstMomentPresets.expectingRegistry
        : FirstMomentPresets.bornRegistry;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        await _handleBack();
      },
      child: OnboardingScaffold(
        showBack: true,
        onBack: _handleBack,
        bottom: OnboardingPrimaryButton(
          label: 'Continue',
          isLoading: _isSaving,
          onPressed: _handleContinue,
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 10),
            const OnboardingHeadline('Add your first moment'),
            const SizedBox(height: 8),
            const OnboardingSupportText(
              'Totally optional, but it helps family feel like there\'s already something here.',
            ),
            const SizedBox(height: 18),
            if (isExpecting) ...[
              _buildNameCard(),
              const SizedBox(height: 12),
              _buildEventsCard(eventPresets),
              const SizedBox(height: 12),
              _buildRegistryCard(registryPresets),
            ] else ...[
              _buildPhotoCard(),
              const SizedBox(height: 12),
              _buildRegistryCard(registryPresets),
              const SizedBox(height: 12),
              _buildEventsCard(eventPresets),
            ],
            if (_saveError != null) ...[
              Text(
                _saveError!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontSize: 13,
                ),
                textAlign: TextAlign.center,
              ),
              const OnboardingHelperText('Tap Continue to try again.'),
            ],
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
