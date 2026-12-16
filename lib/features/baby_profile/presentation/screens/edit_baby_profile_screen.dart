import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nonna_app/core/constants/spacing.dart';
import 'package:nonna_app/core/enums/gender.dart';
import 'package:nonna_app/features/baby_profile/presentation/providers/baby_profile_provider.dart';
import 'package:nonna_app/features/baby_profile/presentation/widgets/baby_profile_widgets.dart';
import 'package:nonna_app/features/home/presentation/providers/user_baby_profiles_provider.dart';

/// Screen for editing an existing baby profile.
///
/// **Functional Requirements**: Section 3.6.3 - Profile Management Screens
class EditBabyProfileScreen extends ConsumerStatefulWidget {
  const EditBabyProfileScreen({
    super.key,
    required this.babyProfileId,
    required this.currentUserId,
    this.onSaved,
    this.onDeleted,
    this.onCancelled,
  });

  final String babyProfileId;
  final String currentUserId;
  final VoidCallback? onSaved;
  final VoidCallback? onDeleted;
  final VoidCallback? onCancelled;

  @override
  ConsumerState<EditBabyProfileScreen> createState() =>
      _EditBabyProfileScreenState();
}

class _EditBabyProfileScreenState extends ConsumerState<EditBabyProfileScreen> {
  static const int _twoYearsInDays = 730;

  late final TextEditingController _nameController;
  late final TextEditingController _weightController;
  late final TextEditingController _heightController;
  Gender _selectedGender = Gender.unknown;
  DateTime? _expectedBirthDate;
  DateTime? _actualBirthDate;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _weightController = TextEditingController();
    _heightController = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(babyProfileProvider.notifier).loadProfile(
            babyProfileId: widget.babyProfileId,
            currentUserId: widget.currentUserId,
          );
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  void _prefillFromState(BabyProfileState state) {
    if (!_initialized && state.profile != null) {
      final p = state.profile!;
      _nameController.text = p.name;
      _selectedGender = p.gender;
      _expectedBirthDate = p.expectedBirthDate;
      _actualBirthDate = p.actualBirthDate;
      if (p.birthWeightKg != null) {
        _weightController.text = p.birthWeightKg!.toStringAsFixed(3);
      }
      if (p.birthHeightCm != null) {
        _heightController.text = p.birthHeightCm!.toStringAsFixed(1);
      }
      _initialized = true;
    }
  }

  Future<void> _pickDate({
    required DateTime? current,
    required DateTime firstDate,
    required DateTime lastDate,
    required ValueChanged<DateTime> onPicked,
  }) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? DateTime.now(),
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (picked != null) onPicked(picked);
  }

  Future<void> _save() async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Baby name is required')));
      return;
    }

    await ref.read(babyProfileProvider.notifier).updateProfile(
          babyProfileId: widget.babyProfileId,
          name: _nameController.text.trim(),
          gender: _selectedGender,
          expectedBirthDate: _expectedBirthDate,
          actualBirthDate: _actualBirthDate,
          birthWeightKg: double.tryParse(_weightController.text.trim()),
          birthHeightCm: double.tryParse(_heightController.text.trim()),
        );

    if (!mounted) return;
    final state = ref.read(babyProfileProvider);
    if (state.saveSuccess) {
      ref.invalidate(userBabyProfilesProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Baby profile updated successfully!'),
          duration: Duration(seconds: 2),
        ),
      );
      if (widget.onSaved != null) {
        widget.onSaved!();
      } else {
        context.pop();
      }
    }
  }

  Future<void> _confirmDelete() async {
    await DeleteProfileDialog.show(
      context,
      onConfirm: () async {
        final deleted = await ref
            .read(babyProfileProvider.notifier)
            .deleteProfile(babyProfileId: widget.babyProfileId);
        if (!mounted) return;
        if (deleted) {
          ref.invalidate(userBabyProfilesProvider);
          if (!mounted) return;
          if (widget.onDeleted != null) {
            widget.onDeleted!();
          } else {
            context.pop();
          }
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(babyProfileProvider);
    _prefillFromState(state);

    return Scaffold(
      key: const Key('edit_baby_profile_screen'),
      appBar: AppBar(title: const Text('Edit Baby Profile')),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: AppSpacing.screenPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Baby Name',
                      border: OutlineInputBorder(),
                    ),
                    textInputAction: TextInputAction.next,
                  ),
                  AppSpacing.verticalGapM,
                  Text('Gender', style: Theme.of(context).textTheme.labelLarge),
                  AppSpacing.verticalGapXS,
                  SegmentedButton<Gender>(
                    segments: Gender.values
                        .map(
                          (g) => ButtonSegment<Gender>(
                            value: g,
                            label: Text(g.displayName),
                            icon: Icon(g.icon),
                          ),
                        )
                        .toList(),
                    selected: {_selectedGender},
                    onSelectionChanged: (s) =>
                        setState(() => _selectedGender = s.first),
                  ),
                  AppSpacing.verticalGapM,
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Expected Birth Date'),
                    subtitle: Text(
                      _formatDate(_expectedBirthDate) ?? 'Not set',
                    ),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: () => _pickDate(
                      current: _expectedBirthDate,
                      firstDate: DateTime.now().subtract(
                        const Duration(days: 365),
                      ),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                      onPicked: (d) => setState(() => _expectedBirthDate = d),
                    ),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Actual Birth Date'),
                    subtitle: Text(
                      _formatDate(_actualBirthDate) ?? 'Not born yet',
                    ),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: () => _pickDate(
                      current: _actualBirthDate,
                      firstDate: DateTime.now().subtract(
                        const Duration(days: _twoYearsInDays),
                      ),
                      lastDate: DateTime.now(),
                      onPicked: (d) => setState(() => _actualBirthDate = d),
                    ),
                  ),
                  AppSpacing.verticalGapM,
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _weightController,
                          decoration: const InputDecoration(
                            labelText: 'Birth Weight (kg)',
                            hintText: 'e.g. 3.450',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          textInputAction: TextInputAction.next,
                        ),
                      ),
                      AppSpacing.horizontalGapS,
                      Expanded(
                        child: TextFormField(
                          controller: _heightController,
                          decoration: const InputDecoration(
                            labelText: 'Birth Height (cm)',
                            hintText: 'e.g. 51.0',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          textInputAction: TextInputAction.done,
                        ),
                      ),
                    ],
                  ),
                  if (state.saveError != null) ...[
                    AppSpacing.verticalGapS,
                    Text(
                      state.saveError!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  AppSpacing.verticalGapL,
                  ElevatedButton(
                    onPressed: state.isSaving ? null : _save,
                    child: state.isSaving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Save'),
                  ),
                  AppSpacing.verticalGapS,
                  OutlinedButton(
                    onPressed: widget.onCancelled ?? () => context.pop(),
                    child: const Text('Cancel'),
                  ),
                  AppSpacing.verticalGapS,
                  OutlinedButton(
                    onPressed: state.isSaving ? null : _confirmDelete,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.error,
                      side: BorderSide(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                    child: const Text('Delete Profile'),
                  ),
                ],
              ),
            ),
    );
  }

  String? _formatDate(DateTime? date) {
    if (date == null) return null;
    return '${date.year}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }
}
