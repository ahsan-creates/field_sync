import 'package:drift/drift.dart';
import 'package:field_sync/shared/data/local/app_database.dart';
import 'package:field_sync/shared/data/local/mappers.dart';
import 'package:field_sync/shared/domain/models/project.dart';

abstract class ProjectRepository {
  Future<List<Project>> getProjects();
}

class DriftProjectRepository implements ProjectRepository {
  DriftProjectRepository(this._database);

  final AppDatabase _database;

  @override
  Future<List<Project>> getProjects() async {
    final query = _database.select(_database.projects)
      ..orderBy([(project) => OrderingTerm.asc(project.id)]);
    return [for (final row in await query.get()) row.toModel()];
  }
}
