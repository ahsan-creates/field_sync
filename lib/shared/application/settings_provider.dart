import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:field_sync/shared/domain/models/app_settings.dart';

part 'settings_provider.g.dart';

@riverpod
class Settings extends _$Settings {
  @override
  AppSettings build() {
    // Initial mock state
    return const AppSettings();
  }

  void toggleOfflineMode(bool value) {
    state = state.copyWith(isOfflineMode: value);
  }

  void toggleWifiOnly(bool value) {
    state = state.copyWith(syncOverWifiOnly: value);
  }

  void setThemeMode(ThemeMode mode) {
    state = state.copyWith(themeMode: mode);
  }

  void toggleNotifications(bool value) {
    state = state.copyWith(enableNotifications: value);
  }

  void toggleBiometricLock(bool value) {
    state = state.copyWith(biometricLock: value);
  }

  void setRetentionDays(int value) {
    state = state.copyWith(retentionDays: value);
  }
}
