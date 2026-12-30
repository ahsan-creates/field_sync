import 'package:field_sync/shared/application/active_project_provider.dart';
import 'package:field_sync/shared/application/repository_providers.dart';
import 'package:field_sync/shared/data/local/app_database.dart';
import 'package:field_sync/shared/data/repositories/project_repository.dart';
import 'package:field_sync/shared/domain/models/project.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/test_database.dart';

class _ShrinkingProjectRepository extends DriftProjectRepository {
  _ShrinkingProjectRepository(super.database);

  bool removeSecond = false;

  @override
  Future<List<Project>> getProjects() async {
    final projects = await super.getProjects();
    return [
      for (final project in projects)
        if (!removeSecond || project.id != 'p2') project,
    ];
  }
}

/// Long enough for the database to answer.
const _mockDelay = Duration(seconds: 2);

final _second = Project(
  id: 'p2',
  name: 'Second',
  location: 'Somewhere',
  lastSyncTime: DateTime(2026),
);

void main() {
  ProviderContainer createContainer({
    AppDatabase? database,
    ProjectRepository? repository,
  }) {
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(database ?? testDatabase()),
        if (repository != null)
          projectRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  String? activeId(ProviderContainer container) =>
      container.read(activeProjectProvider).value?.id;

  Future<void> reload(WidgetTester tester, ProviderContainer container) async {
    container.invalidate(activeProjectProvider);
    container.read(activeProjectProvider);
    await tester.pump(_mockDelay);
  }

  testWidgets('starts on the first project', (tester) async {
    final container = createContainer();
    container.listen(activeProjectProvider, (_, _) {});
    await tester.pump(_mockDelay);

    expect(activeId(container), 'p1');
  });

  testWidgets('a reload keeps the selected project', (tester) async {
    final container = createContainer();
    container.listen(activeProjectProvider, (_, _) {});
    await tester.pump(_mockDelay);
    container.read(activeProjectProvider.notifier).selectProject(_second);

    await reload(tester, container);

    expect(activeId(container), 'p2');
  });

  testWidgets('the selection outlives the provider', (tester) async {
    final container = createContainer();
    final first = container.listen(activeProjectProvider, (_, _) {});
    await tester.pump(_mockDelay);
    container.read(activeProjectProvider.notifier).selectProject(_second);
    first.close();
    await tester.pump(_mockDelay);

    container.listen(activeProjectProvider, (_, _) {});
    await tester.pump(_mockDelay);

    expect(activeId(container), 'p2');
  });

  testWidgets('falls back when the selected project is gone', (tester) async {
    final database = testDatabase();
    final repository = _ShrinkingProjectRepository(database);
    final container = createContainer(
      database: database,
      repository: repository,
    );
    container.listen(activeProjectProvider, (_, _) {});
    await tester.pump(_mockDelay);
    container.read(activeProjectProvider.notifier).selectProject(_second);

    repository.removeSecond = true;
    await reload(tester, container);

    expect(activeId(container), 'p1');
  });
}
