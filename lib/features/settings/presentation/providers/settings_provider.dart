import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:nonna_app/core/di/providers.dart';

/// Settings state
///
/// **Functional Requirements**: Section 3.6.4 - Additional Feature Screens
class SettingsState {
  final bool notificationsEnabled;
  final bool isSaving;
  final String? saveError;
  final bool saveSuccess;

  const SettingsState({
    this.notificationsEnabled = true,
    this.isSaving = false,
    this.saveError,
    this.saveSuccess = false,
  });

  SettingsState copyWith({
    bool? notificationsEnabled,
    bool? isSaving,
    String? saveError,
    bool? saveSuccess,
  }) {
    return SettingsState(
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      isSaving: isSaving ?? this.isSaving,
      saveError: saveError,
      saveSuccess: saveSuccess ?? this.saveSuccess,
    );
  }
}

/// Settings Notifier
class SettingsNotifier extends Notifier<SettingsState> {
  @override
  SettingsState build() {
    final storage = ref.watch(localStorageServiceProvider);
    return SettingsState(notificationsEnabled: storage.isNotificationsEnabled);
  }

  /// Toggle notifications
  void toggleNotifications({required bool enabled}) async {
    state = state.copyWith(notificationsEnabled: enabled, saveSuccess: false);
    await ref
        .read(localStorageServiceProvider)
        .setNotificationsEnabled(enabled);
    debugPrint('✅ Notifications toggled: $enabled');
  }

  /// Save settings
  Future<void> saveSettings() async {
    state = state.copyWith(saveSuccess: true);
  }
}

/// Settings provider
final settingsProvider = NotifierProvider<SettingsNotifier, SettingsState>(
  SettingsNotifier.new,
);
