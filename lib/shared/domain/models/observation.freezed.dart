// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'observation.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Observation {

 String get id; String get projectId; String get title; String get summary; DateTime get timestamp;/// When it was last changed here or elsewhere; the newest change wins.
/// Null for entries saved before edits were recorded.
 DateTime? get editedAt;/// Null, as are [longitude] and [accuracy], when no position was recorded.
 double? get latitude; double? get longitude; double? get accuracy; ObservationStatus get status; String get weather; String get notes; List<String> get photos; double get specimenHealth;
/// Create a copy of Observation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ObservationCopyWith<Observation> get copyWith => _$ObservationCopyWithImpl<Observation>(this as Observation, _$identity);

  /// Serializes this Observation to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Observation;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Observation&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.projectId, _this.projectId) || other.projectId == _this.projectId)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.summary, _this.summary) || other.summary == _this.summary)&&(identical(other.timestamp, _this.timestamp) || other.timestamp == _this.timestamp)&&(identical(other.editedAt, _this.editedAt) || other.editedAt == _this.editedAt)&&(identical(other.latitude, _this.latitude) || other.latitude == _this.latitude)&&(identical(other.longitude, _this.longitude) || other.longitude == _this.longitude)&&(identical(other.accuracy, _this.accuracy) || other.accuracy == _this.accuracy)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.weather, _this.weather) || other.weather == _this.weather)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&const DeepCollectionEquality().equals(other.photos, _this.photos)&&(identical(other.specimenHealth, _this.specimenHealth) || other.specimenHealth == _this.specimenHealth));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Observation;
  return Object.hash(runtimeType,_this.id,_this.projectId,_this.title,_this.summary,_this.timestamp,_this.editedAt,_this.latitude,_this.longitude,_this.accuracy,_this.status,_this.weather,_this.notes,const DeepCollectionEquality().hash(_this.photos),_this.specimenHealth);
}

@override
String toString() {
  final _this = this as Observation;
  return 'Observation(id: ${_this.id}, projectId: ${_this.projectId}, title: ${_this.title}, summary: ${_this.summary}, timestamp: ${_this.timestamp}, editedAt: ${_this.editedAt}, latitude: ${_this.latitude}, longitude: ${_this.longitude}, accuracy: ${_this.accuracy}, status: ${_this.status}, weather: ${_this.weather}, notes: ${_this.notes}, photos: ${_this.photos}, specimenHealth: ${_this.specimenHealth})';
}


}

/// @nodoc
abstract mixin class $ObservationCopyWith<$Res>  {
  factory $ObservationCopyWith(Observation value, $Res Function(Observation) _then) = _$ObservationCopyWithImpl;
@useResult
$Res call({
 String id, String projectId, String title, String summary, DateTime timestamp, DateTime? editedAt, double? latitude, double? longitude, double? accuracy, ObservationStatus status, String weather, String notes, List<String> photos, double specimenHealth
});




}
/// @nodoc
class _$ObservationCopyWithImpl<$Res>
    implements $ObservationCopyWith<$Res> {
  _$ObservationCopyWithImpl(this._self, this._then);

  final Observation _self;
  final $Res Function(Observation) _then;

/// Create a copy of Observation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? projectId = null,Object? title = null,Object? summary = null,Object? timestamp = null,Object? editedAt = freezed,Object? latitude = freezed,Object? longitude = freezed,Object? accuracy = freezed,Object? status = null,Object? weather = null,Object? notes = null,Object? photos = null,Object? specimenHealth = null,}) {
  return _then(Observation(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,projectId: null == projectId ? _self.projectId : projectId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String,timestamp: null == timestamp ? _self.timestamp : timestamp // ignore: cast_nullable_to_non_nullable
as DateTime,editedAt: freezed == editedAt ? _self.editedAt : editedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,accuracy: freezed == accuracy ? _self.accuracy : accuracy // ignore: cast_nullable_to_non_nullable
as double?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ObservationStatus,weather: null == weather ? _self.weather : weather // ignore: cast_nullable_to_non_nullable
as String,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,photos: null == photos ? _self.photos : photos // ignore: cast_nullable_to_non_nullable
as List<String>,specimenHealth: null == specimenHealth ? _self.specimenHealth : specimenHealth // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [Observation].
extension ObservationPatterns on Observation {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Observation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Observation() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Observation value)  $default,){
final _that = this;
switch (_that) {
case _Observation():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Observation value)?  $default,){
final _that = this;
switch (_that) {
case _Observation() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String projectId,  String title,  String summary,  DateTime timestamp,  DateTime? editedAt,  double? latitude,  double? longitude,  double? accuracy,  ObservationStatus status,  String weather,  String notes,  List<String> photos,  double specimenHealth)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Observation() when $default != null:
return $default(_that.id,_that.projectId,_that.title,_that.summary,_that.timestamp,_that.editedAt,_that.latitude,_that.longitude,_that.accuracy,_that.status,_that.weather,_that.notes,_that.photos,_that.specimenHealth);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String projectId,  String title,  String summary,  DateTime timestamp,  DateTime? editedAt,  double? latitude,  double? longitude,  double? accuracy,  ObservationStatus status,  String weather,  String notes,  List<String> photos,  double specimenHealth)  $default,) {final _that = this;
switch (_that) {
case _Observation():
return $default(_that.id,_that.projectId,_that.title,_that.summary,_that.timestamp,_that.editedAt,_that.latitude,_that.longitude,_that.accuracy,_that.status,_that.weather,_that.notes,_that.photos,_that.specimenHealth);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String projectId,  String title,  String summary,  DateTime timestamp,  DateTime? editedAt,  double? latitude,  double? longitude,  double? accuracy,  ObservationStatus status,  String weather,  String notes,  List<String> photos,  double specimenHealth)?  $default,) {final _that = this;
switch (_that) {
case _Observation() when $default != null:
return $default(_that.id,_that.projectId,_that.title,_that.summary,_that.timestamp,_that.editedAt,_that.latitude,_that.longitude,_that.accuracy,_that.status,_that.weather,_that.notes,_that.photos,_that.specimenHealth);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Observation implements Observation {
  const _Observation({required this.id, required this.projectId, required this.title, required this.summary, required this.timestamp, this.editedAt, this.latitude, this.longitude, this.accuracy, this.status = ObservationStatus.pending, this.weather = '', this.notes = '',  List<String> photos = const [], this.specimenHealth = 0.5}): _photos = photos;
  factory _Observation.fromJson(Map<String, dynamic> json) => _$ObservationFromJson(json);

@override final  String id;
@override final  String projectId;
@override final  String title;
@override final  String summary;
@override final  DateTime timestamp;
/// When it was last changed here or elsewhere; the newest change wins.
/// Null for entries saved before edits were recorded.
@override final  DateTime? editedAt;
/// Null, as are [longitude] and [accuracy], when no position was recorded.
@override final  double? latitude;
@override final  double? longitude;
@override final  double? accuracy;
@override@JsonKey() final  ObservationStatus status;
@override@JsonKey() final  String weather;
@override@JsonKey() final  String notes;
 final  List<String> _photos;
@override@JsonKey() List<String> get photos {
  if (_photos is EqualUnmodifiableListView) return _photos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_photos);
}

@override@JsonKey() final  double specimenHealth;

/// Create a copy of Observation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ObservationCopyWith<_Observation> get copyWith => __$ObservationCopyWithImpl<_Observation>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ObservationToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Observation&&(identical(other.id, id) || other.id == id)&&(identical(other.projectId, projectId) || other.projectId == projectId)&&(identical(other.title, title) || other.title == title)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.timestamp, timestamp) || other.timestamp == timestamp)&&(identical(other.editedAt, editedAt) || other.editedAt == editedAt)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.accuracy, accuracy) || other.accuracy == accuracy)&&(identical(other.status, status) || other.status == status)&&(identical(other.weather, weather) || other.weather == weather)&&(identical(other.notes, notes) || other.notes == notes)&&const DeepCollectionEquality().equals(other.photos, _photos)&&(identical(other.specimenHealth, specimenHealth) || other.specimenHealth == specimenHealth));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,projectId,title,summary,timestamp,editedAt,latitude,longitude,accuracy,status,weather,notes,const DeepCollectionEquality().hash(_photos),specimenHealth);
}

@override
String toString() {
    return 'Observation(id: $id, projectId: $projectId, title: $title, summary: $summary, timestamp: $timestamp, editedAt: $editedAt, latitude: $latitude, longitude: $longitude, accuracy: $accuracy, status: $status, weather: $weather, notes: $notes, photos: $photos, specimenHealth: $specimenHealth)';
}


}

/// @nodoc
abstract mixin class _$ObservationCopyWith<$Res> implements $ObservationCopyWith<$Res> {
  factory _$ObservationCopyWith(_Observation value, $Res Function(_Observation) _then) = __$ObservationCopyWithImpl;
@override @useResult
$Res call({
 String id, String projectId, String title, String summary, DateTime timestamp, DateTime? editedAt, double? latitude, double? longitude, double? accuracy, ObservationStatus status, String weather, String notes, List<String> photos, double specimenHealth
});




}
/// @nodoc
class __$ObservationCopyWithImpl<$Res>
    implements _$ObservationCopyWith<$Res> {
  __$ObservationCopyWithImpl(this._self, this._then);

  final _Observation _self;
  final $Res Function(_Observation) _then;

/// Create a copy of Observation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? projectId = null,Object? title = null,Object? summary = null,Object? timestamp = null,Object? editedAt = freezed,Object? latitude = freezed,Object? longitude = freezed,Object? accuracy = freezed,Object? status = null,Object? weather = null,Object? notes = null,Object? photos = null,Object? specimenHealth = null,}) {
  return _then(_Observation(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,projectId: null == projectId ? _self.projectId : projectId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String,timestamp: null == timestamp ? _self.timestamp : timestamp // ignore: cast_nullable_to_non_nullable
as DateTime,editedAt: freezed == editedAt ? _self.editedAt : editedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,accuracy: freezed == accuracy ? _self.accuracy : accuracy // ignore: cast_nullable_to_non_nullable
as double?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ObservationStatus,weather: null == weather ? _self.weather : weather // ignore: cast_nullable_to_non_nullable
as String,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,photos: null == photos ? _self._photos : photos // ignore: cast_nullable_to_non_nullable
as List<String>,specimenHealth: null == specimenHealth ? _self.specimenHealth : specimenHealth // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
