// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sync_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SyncItem {

 String get id; String get recordId; SyncItemType get type; SyncStatus get status; DateTime get createdAt; int get retryCount; String? get errorMessage;
/// Create a copy of SyncItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SyncItemCopyWith<SyncItem> get copyWith => _$SyncItemCopyWithImpl<SyncItem>(this as SyncItem, _$identity);

  /// Serializes this SyncItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SyncItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.recordId, _this.recordId) || other.recordId == _this.recordId)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.retryCount, _this.retryCount) || other.retryCount == _this.retryCount)&&(identical(other.errorMessage, _this.errorMessage) || other.errorMessage == _this.errorMessage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SyncItem;
  return Object.hash(runtimeType,_this.id,_this.recordId,_this.type,_this.status,_this.createdAt,_this.retryCount,_this.errorMessage);
}

@override
String toString() {
  final _this = this as SyncItem;
  return 'SyncItem(id: ${_this.id}, recordId: ${_this.recordId}, type: ${_this.type}, status: ${_this.status}, createdAt: ${_this.createdAt}, retryCount: ${_this.retryCount}, errorMessage: ${_this.errorMessage})';
}


}

/// @nodoc
abstract mixin class $SyncItemCopyWith<$Res>  {
  factory $SyncItemCopyWith(SyncItem value, $Res Function(SyncItem) _then) = _$SyncItemCopyWithImpl;
@useResult
$Res call({
 String id, String recordId, SyncItemType type, SyncStatus status, DateTime createdAt, int retryCount, String? errorMessage
});




}
/// @nodoc
class _$SyncItemCopyWithImpl<$Res>
    implements $SyncItemCopyWith<$Res> {
  _$SyncItemCopyWithImpl(this._self, this._then);

  final SyncItem _self;
  final $Res Function(SyncItem) _then;

/// Create a copy of SyncItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? recordId = null,Object? type = null,Object? status = null,Object? createdAt = null,Object? retryCount = null,Object? errorMessage = freezed,}) {
  return _then(SyncItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,recordId: null == recordId ? _self.recordId : recordId // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as SyncItemType,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SyncStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,retryCount: null == retryCount ? _self.retryCount : retryCount // ignore: cast_nullable_to_non_nullable
as int,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SyncItem].
extension SyncItemPatterns on SyncItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SyncItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SyncItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SyncItem value)  $default,){
final _that = this;
switch (_that) {
case _SyncItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SyncItem value)?  $default,){
final _that = this;
switch (_that) {
case _SyncItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String recordId,  SyncItemType type,  SyncStatus status,  DateTime createdAt,  int retryCount,  String? errorMessage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SyncItem() when $default != null:
return $default(_that.id,_that.recordId,_that.type,_that.status,_that.createdAt,_that.retryCount,_that.errorMessage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String recordId,  SyncItemType type,  SyncStatus status,  DateTime createdAt,  int retryCount,  String? errorMessage)  $default,) {final _that = this;
switch (_that) {
case _SyncItem():
return $default(_that.id,_that.recordId,_that.type,_that.status,_that.createdAt,_that.retryCount,_that.errorMessage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String recordId,  SyncItemType type,  SyncStatus status,  DateTime createdAt,  int retryCount,  String? errorMessage)?  $default,) {final _that = this;
switch (_that) {
case _SyncItem() when $default != null:
return $default(_that.id,_that.recordId,_that.type,_that.status,_that.createdAt,_that.retryCount,_that.errorMessage);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SyncItem implements SyncItem {
  const _SyncItem({required this.id, required this.recordId, required this.type, required this.status, required this.createdAt, this.retryCount = 0, this.errorMessage});
  factory _SyncItem.fromJson(Map<String, dynamic> json) => _$SyncItemFromJson(json);

@override final  String id;
@override final  String recordId;
@override final  SyncItemType type;
@override final  SyncStatus status;
@override final  DateTime createdAt;
@override@JsonKey() final  int retryCount;
@override final  String? errorMessage;

/// Create a copy of SyncItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SyncItemCopyWith<_SyncItem> get copyWith => __$SyncItemCopyWithImpl<_SyncItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SyncItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SyncItem&&(identical(other.id, id) || other.id == id)&&(identical(other.recordId, recordId) || other.recordId == recordId)&&(identical(other.type, type) || other.type == type)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.retryCount, retryCount) || other.retryCount == retryCount)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,recordId,type,status,createdAt,retryCount,errorMessage);
}

@override
String toString() {
    return 'SyncItem(id: $id, recordId: $recordId, type: $type, status: $status, createdAt: $createdAt, retryCount: $retryCount, errorMessage: $errorMessage)';
}


}

/// @nodoc
abstract mixin class _$SyncItemCopyWith<$Res> implements $SyncItemCopyWith<$Res> {
  factory _$SyncItemCopyWith(_SyncItem value, $Res Function(_SyncItem) _then) = __$SyncItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String recordId, SyncItemType type, SyncStatus status, DateTime createdAt, int retryCount, String? errorMessage
});




}
/// @nodoc
class __$SyncItemCopyWithImpl<$Res>
    implements _$SyncItemCopyWith<$Res> {
  __$SyncItemCopyWithImpl(this._self, this._then);

  final _SyncItem _self;
  final $Res Function(_SyncItem) _then;

/// Create a copy of SyncItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? recordId = null,Object? type = null,Object? status = null,Object? createdAt = null,Object? retryCount = null,Object? errorMessage = freezed,}) {
  return _then(_SyncItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,recordId: null == recordId ? _self.recordId : recordId // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as SyncItemType,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SyncStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,retryCount: null == retryCount ? _self.retryCount : retryCount // ignore: cast_nullable_to_non_nullable
as int,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
