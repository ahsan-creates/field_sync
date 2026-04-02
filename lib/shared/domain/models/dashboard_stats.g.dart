// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dashboard_stats.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DashboardStats _$DashboardStatsFromJson(Map<String, dynamic> json) =>
    _DashboardStats(
      pendingUploads: (json['pendingUploads'] as num).toInt(),
      syncedToday: (json['syncedToday'] as num).toInt(),
      totalObservations: (json['totalObservations'] as num).toInt(),
      syncHealthPercentage: (json['syncHealthPercentage'] as num).toDouble(),
    );

Map<String, dynamic> _$DashboardStatsToJson(_DashboardStats instance) =>
    <String, dynamic>{
      'pendingUploads': instance.pendingUploads,
      'syncedToday': instance.syncedToday,
      'totalObservations': instance.totalObservations,
      'syncHealthPercentage': instance.syncHealthPercentage,
    };
