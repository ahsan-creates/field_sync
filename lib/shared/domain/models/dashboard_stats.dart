import 'package:freezed_annotation/freezed_annotation.dart';

part 'dashboard_stats.freezed.dart';
part 'dashboard_stats.g.dart';

@freezed
abstract class DashboardStats with _$DashboardStats {
  const factory DashboardStats({
    required int pendingUploads,
    required int syncedToday,
    required int totalObservations,
    required double syncHealthPercentage,
  }) = _DashboardStats;

  factory DashboardStats.fromJson(Map<String, dynamic> json) =>
      _$DashboardStatsFromJson(json);

  factory DashboardStats.empty() => const DashboardStats(
    pendingUploads: 0,
    syncedToday: 0,
    totalObservations: 0,
    syncHealthPercentage: 1.0,
  );
}
