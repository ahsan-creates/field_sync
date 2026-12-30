import 'package:material_ui/material_ui.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_settings.freezed.dart';
part 'app_settings.g.dart';

@freezed
abstract class AppSettings with _$AppSettings {
  const factory AppSettings({
    @Default(false) bool isOfflineMode,
    @Default(true) bool syncOverWifiOnly,
    @Default(ThemeMode.light) ThemeMode themeMode,
    @Default(true) bool enableNotifications,
    @Default(30) int retentionDays,
    @Default(false) bool biometricLock,
  }) = _AppSettings;

  factory AppSettings.fromJson(Map<String, dynamic> json) =>
      _$AppSettingsFromJson(json);
}
