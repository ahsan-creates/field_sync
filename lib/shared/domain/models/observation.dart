import 'package:freezed_annotation/freezed_annotation.dart';

part 'observation.freezed.dart';
part 'observation.g.dart';

enum ObservationStatus { synced, pending, failed }

@freezed
abstract class Observation with _$Observation {
  const factory Observation({
    required String id,
    required String projectId,
    required String title,
    required String summary,
    required DateTime timestamp,

    /// Null, as are [longitude] and [accuracy], when no position was recorded.
    double? latitude,
    double? longitude,
    double? accuracy,
    @Default(ObservationStatus.pending) ObservationStatus status,
    @Default('') String weather,
    @Default('') String notes,
    @Default([]) List<String> photos,
    @Default(0.5) double specimenHealth,
  }) = _Observation;

  factory Observation.fromJson(Map<String, dynamic> json) =>
      _$ObservationFromJson(json);
}
