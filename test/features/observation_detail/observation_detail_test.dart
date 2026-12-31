import 'package:field_sync/features/observation_detail/presentation/screens/observation_detail_screen.dart';
import 'package:field_sync/features/observation_form/presentation/screens/observation_form_screen.dart';
import 'package:field_sync/shared/application/location_provider.dart';
import 'package:field_sync/shared/application/photo_providers.dart';
import 'package:field_sync/shared/application/repository_providers.dart';
import 'package:field_sync/shared/domain/models/observation.dart';
import 'package:field_sync/shared/domain/models/sync_item.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_location_service.dart';
import '../../support/fake_photo_store.dart';
import '../../support/test_database.dart';

void main() {
  final saved = Observation(
    id: 'obs-1',
    projectId: 'p-1',
    title: 'Orchid',
    summary: 'On a fallen trunk',
    timestamp: DateTime(2026, 3, 1, 9, 30),
    latitude: -3.119,
    longitude: -60.0217,
    accuracy: 6.5,
    status: ObservationStatus.synced,
    photos: const ['old.jpg'],
  );

  late ProviderContainer container;
  late FakePhotoStore photos;
  late FakeLocationService location;

  /// Stores [saved], then opens its detail screen.
  Future<void> openDetail(WidgetTester tester, {String id = 'obs-1'}) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final database = testDatabase();
    photos = FakePhotoStore();
    location = FakeLocationService();
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        photoStoreProvider.overrideWithValue(photos),
        locationServiceProvider.overrideWithValue(location),
      ],
    );
    addTearDown(container.dispose);
    await container
        .read(observationRepositoryProvider)
        .saveAndQueue(
          saved,
          SyncItem(
            id: 'sync-1',
            recordId: saved.id,
            type: SyncItemType.observation,
            status: SyncStatus.failed,
            createdAt: saved.timestamp,
          ),
        );

    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Scaffold()),
        GoRoute(
          path: '/observations/:id',
          name: 'observation',
          builder: (_, state) => ObservationDetailScreen(
            observationId: state.pathParameters['id']!,
          ),
        ),
        GoRoute(
          path: '/observations/:id/edit',
          name: 'edit_observation',
          builder: (_, state) =>
              ObservationFormScreen(observationId: state.pathParameters['id']),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    router.push('/observations/$id');
    await tester.pumpAndSettle();
  }

  Future<void> openEdit(WidgetTester tester) async {
    await openDetail(tester);
    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();
  }

  Future<Observation> stored() async =>
      (await container.read(observationRepositoryProvider).getObservations())
          .singleWhere((o) => o.id == saved.id);

  testWidgets('shows what was recorded', (tester) async {
    await openDetail(tester);

    expect(find.text('Orchid'), findsOneWidget);
    expect(find.text('On a fallen trunk'), findsOneWidget);
    expect(find.text('-3.1190, -60.0217  ± 6.5m'), findsOneWidget);
  });

  testWidgets('says when the observation is gone', (tester) async {
    await openDetail(tester, id: 'missing');

    expect(find.text('Not found'), findsOneWidget);
    expect(find.byTooltip('Edit'), findsNothing);
  });

  testWidgets('saving an edit keeps time and place and queues it again', (
    tester,
  ) async {
    await openEdit(tester);
    await tester.enterText(find.byType(TextField).first, 'Bromeliad');
    await tester.tap(find.byTooltip('Remove photo'));
    await tester.pump();
    // Not until the change is saved.
    expect(photos.deleted, isEmpty);

    await tester.tap(find.text('SAVE CHANGES'));
    await tester.pumpAndSettle();

    final observation = await stored();
    expect(observation.title, 'Bromeliad');
    expect(observation.summary, saved.summary);
    expect(observation.timestamp, saved.timestamp);
    expect(observation.latitude, saved.latitude);
    expect(observation.status, ObservationStatus.pending);
    expect(observation.photos, isEmpty);
    expect(photos.deleted, ['old.jpg']);
    expect(location.reads, 0);
    final queue = await container.read(syncRepositoryProvider).getSyncQueue();
    expect(
      queue.where((i) => i.recordId == saved.id).single.status,
      SyncStatus.pending,
    );
    // Back on the detail screen, showing the change.
    expect(find.byType(ObservationFormScreen), findsNothing);
    expect(find.text('Bromeliad'), findsOneWidget);
  });

  testWidgets('discarding an edit keeps the saved photos', (tester) async {
    await openEdit(tester);
    await tester.tap(find.byTooltip('Remove photo'));
    await tester.pump();

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();

    expect(photos.deleted, isEmpty);
    expect((await stored()).photos, ['old.jpg']);
  });

  testWidgets('an unchanged edit closes without asking', (tester) async {
    await openEdit(tester);

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    expect(find.byType(ObservationFormScreen), findsNothing);
  });
}
