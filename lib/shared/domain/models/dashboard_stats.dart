import 'package:freezed_annotation/freezed_annotation.dart';

part 'dashboard_stats.freezed.dart';

@freezed
abstract class DashboardStats with _$DashboardStats {
  const factory DashboardStats({
    required int pendingUploads,
    required int syncedToday,
    required int totalObservations,
    required double syncHealthPercentage,
  }) = _DashboardStats;
}
