import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:field_sync/shared/domain/models/project.dart';
import 'package:field_sync/shared/application/repository_providers.dart';

part 'active_project_provider.g.dart';

@riverpod
class ActiveProject extends _$ActiveProject {
  @override
  FutureOr<Project?> build() async {
    final repository = ref.watch(projectRepositoryProvider);
    final settings = ref.watch(settingsRepositoryProvider);
    final projects = await repository.getProjects();
    if (projects.isEmpty) return null;

    final selectedId = await settings.getSelectedProjectId();
    return projects.firstWhere(
      (project) => project.id == selectedId,
      orElse: () => projects.first,
    );
  }

  /// Shows [project] at once and remembers it. Throws if it cannot be saved.
  Future<void> selectProject(Project project) {
    state = AsyncValue.data(project);
    return ref
        .read(settingsRepositoryProvider)
        .saveSelectedProjectId(project.id);
  }
}
