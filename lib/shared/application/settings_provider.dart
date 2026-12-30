import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:field_sync/shared/domain/models/app_settings.dart';
import 'package:field_sync/shared/application/repository_providers.dart';

part 'settings_provider.g.dart';

// Kept alive so that a change can finish saving after leaving the screen.
@Riverpod(keepAlive: true)
class Settings extends _$Settings {
  @override
  FutureOr<AppSettings> build() =>
      ref.watch(settingsRepositoryProvider).getSettings();

  Future<void> toggleOfflineMode(bool value) =>
      _save((settings) => settings.copyWith(isOfflineMode: value));

  Future<void> toggleWifiOnly(bool value) =>
      _save((settings) => settings.copyWith(syncOverWifiOnly: value));

  Future<void> setThemeMode(ThemeMode mode) =>
      _save((settings) => settings.copyWith(themeMode: mode));

  Future<void> toggleNotifications(bool value) =>
      _save((settings) => settings.copyWith(enableNotifications: value));

  Future<void> toggleBiometricLock(bool value) =>
      _save((settings) => settings.copyWith(biometricLock: value));

  Future<void> setRetentionDays(int value) =>
      _save((settings) => settings.copyWith(retentionDays: value));

  Future<void> _save(AppSettings Function(AppSettings current) change) async {
    await future;
    final previous = state.requireValue;
    final next = change(previous);
    state = AsyncData(next);
    try {
      await ref.read(settingsRepositoryProvider).saveSettings(next);
    } on Exception {
      // The control flips back, so an unsaved choice never looks saved.
      state = AsyncData(previous);
    }
  }
}
