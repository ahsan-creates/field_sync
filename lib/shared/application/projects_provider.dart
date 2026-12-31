import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:field_sync/shared/application/active_project_provider.dart';
import 'package:field_sync/shared/application/repository_providers.dart';
import 'package:field_sync/shared/domain/models/project.dart';

part 'projects_provider.g.dart';

/// The researcher's projects, as stored on this device.
@Riverpod(keepAlive: true)
class Projects extends _$Projects {
  @override
  FutureOr<List<Project>> build() =>
      ref.watch(projectRepositoryProvider).getProjects();

  /// Fetches the list from the server. Throws if it cannot; the stored list
  /// stays usable.
  Future<void> refresh() async {
    // So that a first load still running cannot overwrite what is fetched.
    await future;
    final client = ref.read(apiClientProvider);
    final repository = ref.read(projectRepositoryProvider);
    final json = (await client.get('/projects'))! as List<dynamic>;
    final fetched = DateTime.now();
    await repository.replaceProjects([
      for (final item in json.cast<Map<String, dynamic>>())
        Project(
          id: item['id'] as String,
          name: item['name'] as String,
          location: item['location'] as String,
          status: ProjectStatus.values.byName(item['status'] as String),
          lastSyncTime: fetched,
        ),
    ]);
    state = AsyncData(await repository.getProjects());
    ref.invalidate(activeProjectProvider);
  }
}

/// A project's name, or its ID if it is no longer on the device.
@riverpod
String projectName(Ref ref, String id) {
  final projects = ref.watch(projectsProvider).value ?? const [];
  return projects.where((project) => project.id == id).firstOrNull?.name ?? id;
}
