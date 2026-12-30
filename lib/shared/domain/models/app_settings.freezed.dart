// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_settings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AppSettings {

 bool get isOfflineMode; bool get syncOverWifiOnly; ThemeMode get themeMode; bool get enableNotifications; int get retentionDays; bool get biometricLock;
/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppSettingsCopyWith<AppSettings> get copyWith => _$AppSettingsCopyWithImpl<AppSettings>(this as AppSettings, _$identity);

  /// Serializes this AppSettings to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AppSettings;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppSettings&&(identical(other.isOfflineMode, _this.isOfflineMode) || other.isOfflineMode == _this.isOfflineMode)&&(identical(other.syncOverWifiOnly, _this.syncOverWifiOnly) || other.syncOverWifiOnly == _this.syncOverWifiOnly)&&(identical(other.themeMode, _this.themeMode) || other.themeMode == _this.themeMode)&&(identical(other.enableNotifications, _this.enableNotifications) || other.enableNotifications == _this.enableNotifications)&&(identical(other.retentionDays, _this.retentionDays) || other.retentionDays == _this.retentionDays)&&(identical(other.biometricLock, _this.biometricLock) || other.biometricLock == _this.biometricLock));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AppSettings;
  return Object.hash(runtimeType,_this.isOfflineMode,_this.syncOverWifiOnly,_this.themeMode,_this.enableNotifications,_this.retentionDays,_this.biometricLock);
}

@override
String toString() {
  final _this = this as AppSettings;
  return 'AppSettings(isOfflineMode: ${_this.isOfflineMode}, syncOverWifiOnly: ${_this.syncOverWifiOnly}, themeMode: ${_this.themeMode}, enableNotifications: ${_this.enableNotifications}, retentionDays: ${_this.retentionDays}, biometricLock: ${_this.biometricLock})';
}


}

/// @nodoc
abstract mixin class $AppSettingsCopyWith<$Res>  {
  factory $AppSettingsCopyWith(AppSettings value, $Res Function(AppSettings) _then) = _$AppSettingsCopyWithImpl;
@useResult
$Res call({
 bool isOfflineMode, bool syncOverWifiOnly, ThemeMode themeMode, bool enableNotifications, int retentionDays, bool biometricLock
});




}
/// @nodoc
class _$AppSettingsCopyWithImpl<$Res>
    implements $AppSettingsCopyWith<$Res> {
  _$AppSettingsCopyWithImpl(this._self, this._then);

  final AppSettings _self;
  final $Res Function(AppSettings) _then;

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? isOfflineMode = null,Object? syncOverWifiOnly = null,Object? themeMode = null,Object? enableNotifications = null,Object? retentionDays = null,Object? biometricLock = null,}) {
  return _then(AppSettings(
isOfflineMode: null == isOfflineMode ? _self.isOfflineMode : isOfflineMode // ignore: cast_nullable_to_non_nullable
as bool,syncOverWifiOnly: null == syncOverWifiOnly ? _self.syncOverWifiOnly : syncOverWifiOnly // ignore: cast_nullable_to_non_nullable
as bool,themeMode: null == themeMode ? _self.themeMode : themeMode // ignore: cast_nullable_to_non_nullable
as ThemeMode,enableNotifications: null == enableNotifications ? _self.enableNotifications : enableNotifications // ignore: cast_nullable_to_non_nullable
as bool,retentionDays: null == retentionDays ? _self.retentionDays : retentionDays // ignore: cast_nullable_to_non_nullable
as int,biometricLock: null == biometricLock ? _self.biometricLock : biometricLock // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [AppSettings].
extension AppSettingsPatterns on AppSettings {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppSettings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppSettings value)  $default,){
final _that = this;
switch (_that) {
case _AppSettings():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppSettings value)?  $default,){
final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool isOfflineMode,  bool syncOverWifiOnly,  ThemeMode themeMode,  bool enableNotifications,  int retentionDays,  bool biometricLock)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that.isOfflineMode,_that.syncOverWifiOnly,_that.themeMode,_that.enableNotifications,_that.retentionDays,_that.biometricLock);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool isOfflineMode,  bool syncOverWifiOnly,  ThemeMode themeMode,  bool enableNotifications,  int retentionDays,  bool biometricLock)  $default,) {final _that = this;
switch (_that) {
case _AppSettings():
return $default(_that.isOfflineMode,_that.syncOverWifiOnly,_that.themeMode,_that.enableNotifications,_that.retentionDays,_that.biometricLock);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool isOfflineMode,  bool syncOverWifiOnly,  ThemeMode themeMode,  bool enableNotifications,  int retentionDays,  bool biometricLock)?  $default,) {final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that.isOfflineMode,_that.syncOverWifiOnly,_that.themeMode,_that.enableNotifications,_that.retentionDays,_that.biometricLock);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AppSettings implements AppSettings {
  const _AppSettings({this.isOfflineMode = false, this.syncOverWifiOnly = true, this.themeMode = ThemeMode.light, this.enableNotifications = true, this.retentionDays = 30, this.biometricLock = false});
  factory _AppSettings.fromJson(Map<String, dynamic> json) => _$AppSettingsFromJson(json);

@override@JsonKey() final  bool isOfflineMode;
@override@JsonKey() final  bool syncOverWifiOnly;
@override@JsonKey() final  ThemeMode themeMode;
@override@JsonKey() final  bool enableNotifications;
@override@JsonKey() final  int retentionDays;
@override@JsonKey() final  bool biometricLock;

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppSettingsCopyWith<_AppSettings> get copyWith => __$AppSettingsCopyWithImpl<_AppSettings>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AppSettingsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppSettings&&(identical(other.isOfflineMode, isOfflineMode) || other.isOfflineMode == isOfflineMode)&&(identical(other.syncOverWifiOnly, syncOverWifiOnly) || other.syncOverWifiOnly == syncOverWifiOnly)&&(identical(other.themeMode, themeMode) || other.themeMode == themeMode)&&(identical(other.enableNotifications, enableNotifications) || other.enableNotifications == enableNotifications)&&(identical(other.retentionDays, retentionDays) || other.retentionDays == retentionDays)&&(identical(other.biometricLock, biometricLock) || other.biometricLock == biometricLock));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,isOfflineMode,syncOverWifiOnly,themeMode,enableNotifications,retentionDays,biometricLock);
}

@override
String toString() {
    return 'AppSettings(isOfflineMode: $isOfflineMode, syncOverWifiOnly: $syncOverWifiOnly, themeMode: $themeMode, enableNotifications: $enableNotifications, retentionDays: $retentionDays, biometricLock: $biometricLock)';
}


}

/// @nodoc
abstract mixin class _$AppSettingsCopyWith<$Res> implements $AppSettingsCopyWith<$Res> {
  factory _$AppSettingsCopyWith(_AppSettings value, $Res Function(_AppSettings) _then) = __$AppSettingsCopyWithImpl;
@override @useResult
$Res call({
 bool isOfflineMode, bool syncOverWifiOnly, ThemeMode themeMode, bool enableNotifications, int retentionDays, bool biometricLock
});




}
/// @nodoc
class __$AppSettingsCopyWithImpl<$Res>
    implements _$AppSettingsCopyWith<$Res> {
  __$AppSettingsCopyWithImpl(this._self, this._then);

  final _AppSettings _self;
  final $Res Function(_AppSettings) _then;

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? isOfflineMode = null,Object? syncOverWifiOnly = null,Object? themeMode = null,Object? enableNotifications = null,Object? retentionDays = null,Object? biometricLock = null,}) {
  return _then(_AppSettings(
isOfflineMode: null == isOfflineMode ? _self.isOfflineMode : isOfflineMode // ignore: cast_nullable_to_non_nullable
as bool,syncOverWifiOnly: null == syncOverWifiOnly ? _self.syncOverWifiOnly : syncOverWifiOnly // ignore: cast_nullable_to_non_nullable
as bool,themeMode: null == themeMode ? _self.themeMode : themeMode // ignore: cast_nullable_to_non_nullable
as ThemeMode,enableNotifications: null == enableNotifications ? _self.enableNotifications : enableNotifications // ignore: cast_nullable_to_non_nullable
as bool,retentionDays: null == retentionDays ? _self.retentionDays : retentionDays // ignore: cast_nullable_to_non_nullable
as int,biometricLock: null == biometricLock ? _self.biometricLock : biometricLock // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
