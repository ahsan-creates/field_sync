// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SyncItem _$SyncItemFromJson(Map<String, dynamic> json) => _SyncItem(
  id: json['id'] as String,
  recordId: json['recordId'] as String,
  type: $enumDecode(_$SyncItemTypeEnumMap, json['type']),
  status: $enumDecode(_$SyncStatusEnumMap, json['status']),
  createdAt: DateTime.parse(json['createdAt'] as String),
  retryCount: (json['retryCount'] as num?)?.toInt() ?? 0,
  errorMessage: json['errorMessage'] as String?,
);

Map<String, dynamic> _$SyncItemToJson(_SyncItem instance) => <String, dynamic>{
  'id': instance.id,
  'recordId': instance.recordId,
  'type': _$SyncItemTypeEnumMap[instance.type]!,
  'status': _$SyncStatusEnumMap[instance.status]!,
  'createdAt': instance.createdAt.toIso8601String(),
  'retryCount': instance.retryCount,
  'errorMessage': instance.errorMessage,
};

const _$SyncItemTypeEnumMap = {
  SyncItemType.observation: 'observation',
  SyncItemType.photo: 'photo',
  SyncItemType.projectUpdate: 'projectUpdate',
};

const _$SyncStatusEnumMap = {
  SyncStatus.pending: 'pending',
  SyncStatus.syncing: 'syncing',
  SyncStatus.completed: 'completed',
  SyncStatus.synced: 'synced',
  SyncStatus.failed: 'failed',
};
