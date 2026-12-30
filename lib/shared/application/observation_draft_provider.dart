import 'package:riverpod_annotation/riverpod_annotation.dart';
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

  void updateTitle(String title) {
    state = state?.copyWith(title: title);
  }

  void updateSummary(String summary) {
    state = state?.copyWith(summary: summary);
  }

  void updateHealth(double health) {
    state = state?.copyWith(specimenHealth: health);
  }

  void addPhoto(String path) {
    final currentPhotos = List<String>.from(state?.photos ?? []);
    currentPhotos.add(path);
    state = state?.copyWith(photos: currentPhotos);
  }

  void removePhoto(int index) {
    final currentPhotos = List<String>.from(state?.photos ?? []);
    if (index >= 0 && index < currentPhotos.length) {
      currentPhotos.removeAt(index);
      state = state?.copyWith(photos: currentPhotos);
    }
  }
}
