import 'package:field_sync/features/observation_form/presentation/screens/observation_form_screen.dart';
import 'package:field_sync/shared/application/active_project_provider.dart';
import 'package:field_sync/shared/application/repository_providers.dart';
import 'package:field_sync/shared/data/repositories/observation_repository.dart';
import 'package:field_sync/shared/domain/models/observation.dart';
import 'package:field_sync/shared/domain/models/sync_item.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/test_database.dart';

class _RecordingRepository extends DriftObservationRepository {
  _RecordingRepository(super.database, {this.fails = false});

  final bool fails;
  int saves = 0;

  @override
  Future<void> saveAndQueue(Observation observation, SyncItem item) async {
    saves++;
    // Slow enough for the saving state to be seen.
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (fails) throw Exception('disk full');
    await super.saveAndQueue(observation, item);
  }
}

void main() {
  Future<_RecordingRepository> openForm(
    WidgetTester tester, {
    bool fails = false,
  }) async {
    final database = testDatabase();
    final repository = _RecordingRepository(database, fails: fails);
    // Tall enough for the whole form, so Submit is on screen.
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        observationRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
    container.listen(activeProjectProvider, (_, _) {});
    await tester.pump(const Duration(seconds: 2));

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
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Orchid');
    await tester.pump();
    return repository;
  }

  Future<void> finish(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(seconds: 5));
    }
    await tester.pumpAndSettle();
  }

  testWidgets('saves once, then closes', (tester) async {
    final repository = await openForm(tester);

    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    await tester.tap(find.byType(FilledButton), warnIfMissed: false);
    expect(find.text('Observation queued for synchronization.'), findsNothing);
    await finish(tester);

    expect(repository.saves, 1);
    expect(find.byType(ObservationFormScreen), findsNothing);
  });

  testWidgets('stays open with the input when saving fails', (tester) async {
    await openForm(tester, fails: true);

    await tester.tap(find.byType(FilledButton));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(ObservationFormScreen), findsOneWidget);
    expect(find.text('Orchid'), findsOneWidget);
    expect(
      find.text('Could not submit the observation. Try again.'),
      findsOneWidget,
    );
    await finish(tester);
  });

  testWidgets('closing asks before discarding input', (tester) async {
    await openForm(tester);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.text('Discard observation?'), findsOneWidget);
    await tester.tap(find.text('Keep'));
    await tester.pumpAndSettle();
    expect(find.text('Orchid'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(find.byType(ObservationFormScreen), findsNothing);
  });

  testWidgets('system back asks too', (tester) async {
    await openForm(tester);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Discard observation?'), findsOneWidget);
    expect(find.byType(ObservationFormScreen), findsOneWidget);
  });

  testWidgets('an untouched form closes without asking', (tester) async {
    await openForm(tester);
    await tester.enterText(find.byType(TextField).first, '');
    await tester.pump();

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    expect(find.byType(ObservationFormScreen), findsNothing);
  });
}
