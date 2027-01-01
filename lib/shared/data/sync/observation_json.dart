import 'package:field_sync/shared/domain/models/observation.dart';

/// An observation as the server sends and takes it.
class RemoteObservation {
  const RemoteObservation(this.observation, this.uploadedPhotos);

  factory RemoteObservation.fromJson(Map<String, dynamic> json) {
    DateTime time(String key) => DateTime.parse(json[key] as String).toLocal();
    double? number(String key) => (json[key] as num?)?.toDouble();

    return RemoteObservation(
      Observation(
        id: json['id'] as String,
        projectId: json['projectId'] as String,
        title: json['title'] as String,
        summary: json['summary'] as String,
        timestamp: time('capturedAt'),
        editedAt: time('editedAt'),
        latitude: number('latitude'),
        longitude: number('longitude'),
        accuracy: number('accuracy'),
        weather: json['weather'] as String,
        notes: json['notes'] as String,
        specimenHealth: number('specimenHealth')!,
        photos: (json['photos'] as List<dynamic>).cast<String>(),
        status: ObservationStatus.synced,
      ),
      (json['uploadedPhotos'] as List<dynamic>).cast<String>().toSet(),
    );
  }

  final Observation observation;

  /// The photos whose files the server has.
  final Set<String> uploadedPhotos;
}

/// When [observation] was last changed.
DateTime editTime(Observation observation) =>
    observation.editedAt ?? observation.timestamp;

Map<String, Object?> observationToJson(Observation observation) {
  String time(DateTime value) => value.toUtc().toIso8601String();

  return {
    'projectId': observation.projectId,
    'title': observation.title,
    'summary': observation.summary,
    'capturedAt': time(observation.timestamp),
    'editedAt': time(editTime(observation)),
    'latitude': observation.latitude,
    'longitude': observation.longitude,
    'accuracy': observation.accuracy,
    'weather': observation.weather,
    'notes': observation.notes,
    'specimenHealth': observation.specimenHealth,
    'photos': observation.photos,
  };
}
