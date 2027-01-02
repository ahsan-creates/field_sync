import 'package:freezed_annotation/freezed_annotation.dart';

part 'observation.freezed.dart';
part 'observation.g.dart';

enum ObservationStatus {
  synced,
  pending,
  failed,

  /// Taken out of the outbox, so it is not sent unless asked for again.
  notUploaded,
}

@freezed
abstract class Observation with _$Observation {
  /// The server refuses anything longer.
  static const int maxTitleLength = 200;
  static const int maxTextLength = 10000;
  static const int maxWeatherLength = 200;

  const factory Observation({
    required String id,
    required String projectId,
    required String title,
    required String summary,
    required DateTime timestamp,

    /// When it was last changed here or elsewhere; the newest change wins.
    /// Null for entries saved before edits were recorded.
    DateTime? editedAt,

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
