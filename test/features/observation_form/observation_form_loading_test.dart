import 'package:field_sync/features/observation_form/presentation/screens/observation_form_screen.dart';
import 'package:field_sync/shared/application/active_project_provider.dart';
import 'package:field_sync/shared/application/location_provider.dart';
import 'package:field_sync/shared/application/repository_providers.dart';
import 'package:field_sync/shared/data/local/app_database.dart';
import 'package:field_sync/shared/data/repositories/project_repository.dart';
import 'package:field_sync/shared/domain/models/project.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_location_service.dart';
import '../../support/test_database.dart';

class _SlowProjectRepository extends DriftProjectRepository {
  _SlowProjectRepository(super.database);

  @override
  Future<List<Project>> getProjects() async {
    await Future<void>.delayed(const Duration(seconds: 1));
    return super.getProjects();
  }
}

class _EmptyProjectRepository extends DriftProjectRepository {
  _EmptyProjectRepository(super.database);

  @override
  Future<List<Project>> getProjects() async => [];
}

class _FailingOnceProjectRepository extends DriftProjectRepository {
  _FailingOnceProjectRepository(super.database);

  bool _failed = false;

  @override
  Future<List<Project>> getProjects() {
    if (_failed) return super.getProjects();
    _failed = true;
    return Future.error(Exception('disk full'));
  }
}

/// Longer than the slow repository's delay.
const _mockDelay = Duration(seconds: 2);

void main() {
  /// Opens the form before any project has been loaded.
  Future<ProviderContainer> openForm(
    WidgetTester tester, {
    ProjectRepository Function(AppDatabase)? repository,
  }) async {
    final database = testDatabase();
    final container = ProviderContainer(
      // Automatic retries would hide the error state under test.
      retry: (_, _) => null,
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        locationServiceProvider.overrideWithValue(FakeLocationService()),
        projectRepositoryProvider.overrideWithValue(
          (repository ?? _SlowProjectRepository.new)(database),
        ),
      ],
    );
    addTearDown(container.dispose);
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Scaffold()),
        GoRoute(path: '/new', builder: (_, _) => const ObservationFormScreen()),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    router.push('/new');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    return container;
  }

  testWidgets('shows the form once the project arrives', (tester) async {
    await openForm(tester);
    expect(find.text('Loading your project...'), findsOneWidget);
    expect(find.byIcon(Icons.close), findsOneWidget);

    await tester.pump(_mockDelay);
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsWidgets);
  });

  testWidgets('can be closed while loading', (tester) async {
    await openForm(tester);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pump(_mockDelay);
    await tester.pumpAndSettle();

    expect(find.byType(ObservationFormScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a project change keeps what was typed', (tester) async {
    final container = await openForm(tester);
    await tester.pump(_mockDelay);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Orchid');

    container.invalidate(activeProjectProvider);
    await tester.pump();
    await tester.pump(_mockDelay);
    await tester.pumpAndSettle();

    expect(find.text('Orchid'), findsOneWidget);
  });

  testWidgets('says so when there is no project', (tester) async {
    await openForm(tester, repository: _EmptyProjectRepository.new);
    await tester.pumpAndSettle();

    expect(find.text('No project'), findsOneWidget);
  });

  testWidgets('offers a retry when projects fail to load', (tester) async {
    await openForm(tester, repository: _FailingOnceProjectRepository.new);
    await tester.pump();
    expect(find.text('Could not load your projects.'), findsOneWidget);

    await tester.tap(find.text('Try Again'));
    await tester.pump();
    await tester.pump(_mockDelay);
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsWidgets);
  });
}
