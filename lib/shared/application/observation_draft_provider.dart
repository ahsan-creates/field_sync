import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:field_sync/shared/domain/models/location_fix.dart';
import 'package:field_sync/shared/domain/models/observation.dart';
import 'package:field_sync/core/utils/app_utils.dart';

part 'observation_draft_provider.g.dart';

@riverpod
class ObservationDraft extends _$ObservationDraft {
  @override
  Observation? build() => null;

  void init(String projectId) {
    state = Observation(
      id: AppUtils.generateId(),
      projectId: projectId,
      title: '',
      summary: '',
      timestamp: DateTime.now(),
    );
  }

  /// Starts a draft from a saved observation, to edit it.
  void load(Observation observation) {
    state = observation;
  }

  void updatePosition(LocationFix? fix) {
    state = state?.copyWith(
      latitude: fix?.latitude,
      longitude: fix?.longitude,
      accuracy: fix?.accuracy,
    );
  }

  void updateTitle(String title) {
    state = state?.copyWith(title: title);
  }

  void updateSummary(String summary) {
    state = state?.copyWith(summary: summary);
  }

  void updateWeather(String weather) {
    state = state?.copyWith(weather: weather);
  }

  void updateNotes(String notes) {
    state = state?.copyWith(notes: notes);
  }

  void updateHealth(double health) {
    state = state?.copyWith(specimenHealth: health);
  }

  void addPhoto(String name) {
    state = state?.copyWith(photos: [...state!.photos, name]);
  }

  void removePhoto(String name) {
    state = state?.copyWith(
      photos: [
        for (final photo in state!.photos)
          if (photo != name) photo,
      ],
    );
  }
}
