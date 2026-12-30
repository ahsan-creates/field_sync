// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'dashboard_stats.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DashboardStats {

 int get pendingUploads; int get syncedToday; int get totalObservations; double get syncHealthPercentage;
/// Create a copy of DashboardStats
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DashboardStatsCopyWith<DashboardStats> get copyWith => _$DashboardStatsCopyWithImpl<DashboardStats>(this as DashboardStats, _$identity);

  /// Serializes this DashboardStats to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DashboardStats;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DashboardStats&&(identical(other.pendingUploads, _this.pendingUploads) || other.pendingUploads == _this.pendingUploads)&&(identical(other.syncedToday, _this.syncedToday) || other.syncedToday == _this.syncedToday)&&(identical(other.totalObservations, _this.totalObservations) || other.totalObservations == _this.totalObservations)&&(identical(other.syncHealthPercentage, _this.syncHealthPercentage) || other.syncHealthPercentage == _this.syncHealthPercentage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DashboardStats;
  return Object.hash(runtimeType,_this.pendingUploads,_this.syncedToday,_this.totalObservations,_this.syncHealthPercentage);
}

@override
String toString() {
  final _this = this as DashboardStats;
  return 'DashboardStats(pendingUploads: ${_this.pendingUploads}, syncedToday: ${_this.syncedToday}, totalObservations: ${_this.totalObservations}, syncHealthPercentage: ${_this.syncHealthPercentage})';
}


}

/// @nodoc
abstract mixin class $DashboardStatsCopyWith<$Res>  {
  factory $DashboardStatsCopyWith(DashboardStats value, $Res Function(DashboardStats) _then) = _$DashboardStatsCopyWithImpl;
@useResult
$Res call({
 int pendingUploads, int syncedToday, int totalObservations, double syncHealthPercentage
});




}
/// @nodoc
class _$DashboardStatsCopyWithImpl<$Res>
    implements $DashboardStatsCopyWith<$Res> {
  _$DashboardStatsCopyWithImpl(this._self, this._then);

  final DashboardStats _self;
  final $Res Function(DashboardStats) _then;

/// Create a copy of DashboardStats
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? pendingUploads = null,Object? syncedToday = null,Object? totalObservations = null,Object? syncHealthPercentage = null,}) {
  return _then(DashboardStats(
pendingUploads: null == pendingUploads ? _self.pendingUploads : pendingUploads // ignore: cast_nullable_to_non_nullable
as int,syncedToday: null == syncedToday ? _self.syncedToday : syncedToday // ignore: cast_nullable_to_non_nullable
as int,totalObservations: null == totalObservations ? _self.totalObservations : totalObservations // ignore: cast_nullable_to_non_nullable
as int,syncHealthPercentage: null == syncHealthPercentage ? _self.syncHealthPercentage : syncHealthPercentage // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [DashboardStats].
extension DashboardStatsPatterns on DashboardStats {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DashboardStats value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DashboardStats() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DashboardStats value)  $default,){
final _that = this;
switch (_that) {
case _DashboardStats():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DashboardStats value)?  $default,){
final _that = this;
switch (_that) {
case _DashboardStats() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int pendingUploads,  int syncedToday,  int totalObservations,  double syncHealthPercentage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DashboardStats() when $default != null:
return $default(_that.pendingUploads,_that.syncedToday,_that.totalObservations,_that.syncHealthPercentage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int pendingUploads,  int syncedToday,  int totalObservations,  double syncHealthPercentage)  $default,) {final _that = this;
switch (_that) {
case _DashboardStats():
return $default(_that.pendingUploads,_that.syncedToday,_that.totalObservations,_that.syncHealthPercentage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int pendingUploads,  int syncedToday,  int totalObservations,  double syncHealthPercentage)?  $default,) {final _that = this;
switch (_that) {
case _DashboardStats() when $default != null:
return $default(_that.pendingUploads,_that.syncedToday,_that.totalObservations,_that.syncHealthPercentage);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DashboardStats implements DashboardStats {
  const _DashboardStats({required this.pendingUploads, required this.syncedToday, required this.totalObservations, required this.syncHealthPercentage});
  factory _DashboardStats.fromJson(Map<String, dynamic> json) => _$DashboardStatsFromJson(json);

@override final  int pendingUploads;
@override final  int syncedToday;
@override final  int totalObservations;
@override final  double syncHealthPercentage;

/// Create a copy of DashboardStats
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DashboardStatsCopyWith<_DashboardStats> get copyWith => __$DashboardStatsCopyWithImpl<_DashboardStats>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DashboardStatsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DashboardStats&&(identical(other.pendingUploads, pendingUploads) || other.pendingUploads == pendingUploads)&&(identical(other.syncedToday, syncedToday) || other.syncedToday == syncedToday)&&(identical(other.totalObservations, totalObservations) || other.totalObservations == totalObservations)&&(identical(other.syncHealthPercentage, syncHealthPercentage) || other.syncHealthPercentage == syncHealthPercentage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,pendingUploads,syncedToday,totalObservations,syncHealthPercentage);
}

@override
String toString() {
    return 'DashboardStats(pendingUploads: $pendingUploads, syncedToday: $syncedToday, totalObservations: $totalObservations, syncHealthPercentage: $syncHealthPercentage)';
}


}

/// @nodoc
abstract mixin class _$DashboardStatsCopyWith<$Res> implements $DashboardStatsCopyWith<$Res> {
  factory _$DashboardStatsCopyWith(_DashboardStats value, $Res Function(_DashboardStats) _then) = __$DashboardStatsCopyWithImpl;
@override @useResult
$Res call({
 int pendingUploads, int syncedToday, int totalObservations, double syncHealthPercentage
});




}
/// @nodoc
class __$DashboardStatsCopyWithImpl<$Res>
    implements _$DashboardStatsCopyWith<$Res> {
  __$DashboardStatsCopyWithImpl(this._self, this._then);

  final _DashboardStats _self;
  final $Res Function(_DashboardStats) _then;

/// Create a copy of DashboardStats
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? pendingUploads = null,Object? syncedToday = null,Object? totalObservations = null,Object? syncHealthPercentage = null,}) {
  return _then(_DashboardStats(
pendingUploads: null == pendingUploads ? _self.pendingUploads : pendingUploads // ignore: cast_nullable_to_non_nullable
as int,syncedToday: null == syncedToday ? _self.syncedToday : syncedToday // ignore: cast_nullable_to_non_nullable
as int,totalObservations: null == totalObservations ? _self.totalObservations : totalObservations // ignore: cast_nullable_to_non_nullable
as int,syncHealthPercentage: null == syncHealthPercentage ? _self.syncHealthPercentage : syncHealthPercentage // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
