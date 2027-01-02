// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'observation.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Observation _$ObservationFromJson(Map<String, dynamic> json) => _Observation(
  id: json['id'] as String,
  projectId: json['projectId'] as String,
  title: json['title'] as String,
  summary: json['summary'] as String,
  timestamp: DateTime.parse(json['timestamp'] as String),
  editedAt: json['editedAt'] == null
      ? null
      : DateTime.parse(json['editedAt'] as String),
  latitude: (json['latitude'] as num?)?.toDouble(),
  longitude: (json['longitude'] as num?)?.toDouble(),
  accuracy: (json['accuracy'] as num?)?.toDouble(),
  status:
      $enumDecodeNullable(_$ObservationStatusEnumMap, json['status']) ??
      ObservationStatus.pending,
  weather: json['weather'] as String? ?? '',
  notes: json['notes'] as String? ?? '',
  photos:
      (json['photos'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  specimenHealth: (json['specimenHealth'] as num?)?.toDouble() ?? 0.5,
);

Map<String, dynamic> _$ObservationToJson(_Observation instance) =>
    <String, dynamic>{
      'id': instance.id,
      'projectId': instance.projectId,
      'title': instance.title,
      'summary': instance.summary,
      'timestamp': instance.timestamp.toIso8601String(),
      'editedAt': instance.editedAt?.toIso8601String(),
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'accuracy': instance.accuracy,
      'status': _$ObservationStatusEnumMap[instance.status]!,
      'weather': instance.weather,
      'notes': instance.notes,
      'photos': instance.photos,
      'specimenHealth': instance.specimenHealth,
    };

const _$ObservationStatusEnumMap = {
  ObservationStatus.synced: 'synced',
  ObservationStatus.pending: 'pending',
  ObservationStatus.failed: 'failed',
  ObservationStatus.notUploaded: 'notUploaded',
};
