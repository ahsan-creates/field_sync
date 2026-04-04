import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:field_sync/shared/domain/models/project.dart';
import 'package:field_sync/shared/application/repository_providers.dart';

part 'active_project_provider.g.dart';

@riverpod
class ActiveProject extends _$ActiveProject {
  @override
  FutureOr<Project?> build() async {
    final repository = ref.watch(projectRepositoryProvider);
    final projects = await repository.getProjects();
    return projects.isNotEmpty ? projects.first : null;
  }

  void selectProject(Project project) {
    state = AsyncValue.data(project);
  }
}
