// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_settings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AppSettings _$AppSettingsFromJson(Map<String, dynamic> json) => _AppSettings(
  isOfflineMode: json['isOfflineMode'] as bool? ?? false,
  syncOverWifiOnly: json['syncOverWifiOnly'] as bool? ?? true,
  themeMode:
      $enumDecodeNullable(_$ThemeModeEnumMap, json['themeMode']) ??
      ThemeMode.system,
  enableNotifications: json['enableNotifications'] as bool? ?? true,
  retentionDays: (json['retentionDays'] as num?)?.toInt() ?? 30,
);

Map<String, dynamic> _$AppSettingsToJson(_AppSettings instance) =>
    <String, dynamic>{
      'isOfflineMode': instance.isOfflineMode,
      'syncOverWifiOnly': instance.syncOverWifiOnly,
      'themeMode': _$ThemeModeEnumMap[instance.themeMode]!,
      'enableNotifications': instance.enableNotifications,
      'retentionDays': instance.retentionDays,
    };

const _$ThemeModeEnumMap = {
  ThemeMode.system: 'system',
  ThemeMode.light: 'light',
  ThemeMode.dark: 'dark',
};
