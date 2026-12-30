import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:field_sync/shared/domain/models/project.dart';
import 'package:field_sync/shared/application/repository_providers.dart';

part 'active_project_provider.g.dart';

/// The project the user picked, or null if they have not picked one.
// Kept apart from [ActiveProject] so that reloading projects cannot reset it.
@Riverpod(keepAlive: true)
class SelectedProjectId extends _$SelectedProjectId {
  @override
  String? build() => null;

  void select(String id) => state = id;
}

@riverpod
class ActiveProject extends _$ActiveProject {
  @override
  FutureOr<Project?> build() async {
    final repository = ref.watch(projectRepositoryProvider);
    final projects = await repository.getProjects();
    if (projects.isEmpty) return null;

    // Read, not watched: selecting must not reload the list. Reading after
    // the await also honours a choice made while loading.
    final selectedId = ref.read(selectedProjectIdProvider);
    return projects.firstWhere(
      (project) => project.id == selectedId,
      orElse: () => projects.first,
    );
  }

  void selectProject(Project project) {
    ref.read(selectedProjectIdProvider.notifier).select(project.id);
    state = AsyncValue.data(project);
  }
}
