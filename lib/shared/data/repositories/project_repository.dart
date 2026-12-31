import 'package:drift/drift.dart';
import 'package:field_sync/shared/data/local/app_database.dart';
import 'package:field_sync/shared/data/local/mappers.dart';
import 'package:field_sync/shared/domain/models/project.dart';

abstract class ProjectRepository {
  Future<List<Project>> getProjects();

  /// Stores the server's list in place of the old one.
  Future<void> replaceProjects(List<Project> projects);
}

class DriftProjectRepository implements ProjectRepository {
  DriftProjectRepository(this._database);

  final AppDatabase _database;

  @override
  Future<List<Project>> getProjects() async {
    final query = _database.select(_database.projects)
      ..orderBy([(project) => OrderingTerm.asc(project.name)]);
    return [for (final row in await query.get()) row.toModel()];
  }

  @override
  Future<void> replaceProjects(List<Project> projects) {
    return _database.transaction(() async {
      await _database.delete(_database.projects).go();
      await _database.batch(
        (batch) => batch.insertAll(_database.projects, [
          for (final project in projects) project.toRow(),
        ]),
      );
    });
  }
}
