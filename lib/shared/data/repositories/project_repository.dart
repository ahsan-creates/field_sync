import 'package:field_sync/shared/domain/models/project.dart';

abstract class ProjectRepository {
  Future<List<Project>> getProjects();
  Future<Project?> getProjectById(String id);
}

class MockProjectRepository implements ProjectRepository {
  @override
  Future<List<Project>> getProjects() async {
    // TODO: Replace with Amplify.DataStore.query(Project.classType)
    await Future.delayed(const Duration(milliseconds: 800));
    return [
      Project(
        id: 'p1',
        name: 'Amazon Rainforest Biodiversity',
        location: 'Manaus, Brazil',
        lastSyncTime: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      Project(
        id: 'p2',
        name: 'Arctic Ice Core Sampling',
        location: 'Svalbard, Norway',
        lastSyncTime: DateTime.now().subtract(const Duration(days: 1)),
      ),
      Project(
        id: 'p3',
        name: 'Great Barrier Reef Health',
        location: 'Queensland, Australia',
        lastSyncTime: DateTime.now().subtract(const Duration(minutes: 45)),
        status: ProjectStatus.completed,
      ),
    ];
  }

  @override
  Future<Project?> getProjectById(String id) async {
    final projects = await getProjects();
    return projects.firstWhere((p) => p.id == id, orElse: () => projects.first);
  }
}
