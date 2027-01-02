import 'package:field_sync/features/observation_form/presentation/screens/observation_form_screen.dart';
import 'package:field_sync/shared/application/active_project_provider.dart';
import 'package:field_sync/shared/application/location_provider.dart';
import 'package:field_sync/shared/application/photo_providers.dart';
import 'package:field_sync/shared/data/services/photo_store.dart';
import 'package:field_sync/shared/domain/models/location_fix.dart';
import 'package:field_sync/shared/application/repository_providers.dart';
import 'package:field_sync/shared/data/local/app_database.dart';
import 'package:field_sync/shared/data/repositories/draft_repository.dart';
import 'package:field_sync/shared/data/repositories/observation_repository.dart';
import 'package:field_sync/shared/domain/models/observation.dart';
import 'package:field_sync/shared/domain/models/sync_item.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_location_service.dart';
import '../../support/fake_photo_store.dart';
import '../../support/test_database.dart';

class _RecordingRepository extends DriftObservationRepository {
  _RecordingRepository(super.database, {this.fails = false});

  final bool fails;
  int saves = 0;
  Observation? saved;

  @override
  Future<void> saveAndQueue(Observation observation, SyncItem item) async {
    saves++;
    saved = observation;
    // Slow enough for the saving state to be seen.
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (fails) throw Exception('disk full');
    await super.saveAndQueue(observation, item);
  }
}

void main() {
  Future<_RecordingRepository> openForm(
    WidgetTester tester, {
    AppDatabase? existing,
    bool type = true,
    bool fails = false,
    FakeLocationService? location,
    FakePhotoStore? photos,
  }) async {
    final database = existing ?? testDatabase();
    final repository = _RecordingRepository(database, fails: fails);
    // Tall enough for the whole form, so Submit is on screen.
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        observationRepositoryProvider.overrideWithValue(repository),
        photoStoreProvider.overrideWithValue(photos ?? FakePhotoStore()),
        locationServiceProvider.overrideWithValue(
          location ?? FakeLocationService(),
        ),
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
    if (type) {
      await tester.enterText(find.byType(TextField).first, 'Orchid');
      await tester.pump();
    }
    return repository;
  }

  Future<void> finish(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(seconds: 5));
    }
    await tester.pumpAndSettle();
  }

  testWidgets('saves the weather and additional notes', (tester) async {
    final repository = await openForm(tester);
    await tester.enterText(
      find.widgetWithText(TextField, 'e.g. Light rain, 24 °C'),
      'Dry',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Anything else worth recording'),
      'Near the path',
    );
    await tester.pump();

    await tester.tap(find.byType(FilledButton));
    await finish(tester);

    expect(repository.saved?.weather, 'Dry');
    expect(repository.saved?.notes, 'Near the path');
  });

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

  testWidgets('saves the position the device reported', (tester) async {
    final repository = await openForm(tester);
    expect(find.text('-3.1190, -60.0217'), findsOneWidget);
    expect(find.text('± 6.5m'), findsOneWidget);

    await tester.tap(find.byType(FilledButton));
    await finish(tester);

    expect(repository.saved?.latitude, -3.119);
    expect(repository.saved?.longitude, -60.0217);
    expect(repository.saved?.accuracy, 6.5);
  });

  testWidgets('without a position, asks before submitting', (tester) async {
    final repository = await openForm(
      tester,
      location: FakeLocationService(
        failure: LocationFailureReason.permissionDenied,
      ),
    );
    expect(find.text('Location permission was not given.'), findsOneWidget);

    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Go back'));
    await tester.pumpAndSettle();
    expect(repository.saves, 0);

    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit anyway'));
    await finish(tester);

    expect(repository.saves, 1);
    expect(repository.saved?.latitude, isNull);
    expect(repository.saved?.accuracy, isNull);
  });

  testWidgets('a refused permission can be fixed and retried', (tester) async {
    final location = FakeLocationService(
      failure: LocationFailureReason.permissionDeniedForever,
    );
    await openForm(tester, location: location);
    // Failures must not be retried behind the user's back.
    await tester.pump(const Duration(seconds: 30));
    expect(location.reads, 1);

    await tester.tap(find.text('Open settings'));
    expect(location.opened, LocationFailureReason.permissionDeniedForever);

    location.failure = null;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('-3.1190, -60.0217'), findsOneWidget);
  });

  Future<void> addPhoto(WidgetTester tester, String choice) async {
    await tester.tap(find.byIcon(Icons.add_a_photo_outlined).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(choice));
    await tester.pumpAndSettle();
  }

  testWidgets('saves the photos that were kept', (tester) async {
    final photos = FakePhotoStore();
    final repository = await openForm(tester, photos: photos);

    await addPhoto(tester, 'Take photo');
    await addPhoto(tester, 'Choose from gallery');
    expect(photos.sources, [PhotoSource.camera, PhotoSource.gallery]);
    expect(find.text('2/6'), findsOneWidget);

    await tester.tap(find.byTooltip('Remove photo').first);
    await tester.pumpAndSettle();
    expect(photos.deleted, ['photo_1.jpg']);

    await tester.tap(find.byType(FilledButton));
    await finish(tester);

    expect(repository.saved?.photos, ['photo_2.jpg']);
    expect(photos.deleted, ['photo_1.jpg']);
  });

  testWidgets('discarding the form deletes its photos', (tester) async {
    final photos = FakePhotoStore();
    await openForm(tester, photos: photos);
    await addPhoto(tester, 'Take photo');

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();

    expect(photos.deleted, ['photo_1.jpg']);
  });

  testWidgets('says when the camera is refused', (tester) async {
    final photos = FakePhotoStore()..failure = PhotoFailureReason.cameraDenied;
    await openForm(tester, photos: photos);

    await addPhoto(tester, 'Take photo');

    expect(
      find.text('Camera access was not given. Allow it in system settings.'),
      findsOneWidget,
    );
    expect(find.text('0/6'), findsOneWidget);
    await finish(tester);
  });

  /// The app is closed with the form open, then the form is opened again.
  Future<_RecordingRepository> reopen(
    WidgetTester tester,
    AppDatabase database, {
    FakeLocationService? location,
    FakePhotoStore? photos,
  }) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    return openForm(
      tester,
      existing: database,
      type: false,
      location: location,
      photos: photos,
    );
  }

  testWidgets('input survives the app being closed', (tester) async {
    final database = testDatabase();
    final first = await openForm(tester, existing: database);
    await addPhoto(tester, 'Take photo');
    final started = (await DraftRepository(database).read())!;

    final elsewhere = FakeLocationService(
      failure: LocationFailureReason.permissionDenied,
    );
    final repository = await reopen(tester, database, location: elsewhere);

    expect(find.text('Orchid'), findsOneWidget);
    expect(find.text('1/6'), findsOneWidget);
    expect(
      find.textContaining('Restored your unsaved observation'),
      findsOneWidget,
    );
    // Where it was started, not where it was reopened.
    expect(find.textContaining('-3.1190, -60.0217'), findsOneWidget);
    expect(first.saves, 0);

    await tester.tap(find.byType(FilledButton));
    await finish(tester);

    expect(repository.saved?.id, started.id);
    expect(repository.saved?.timestamp, started.timestamp);
    expect(repository.saved?.latitude, -3.119);
    expect(repository.saved?.photos, ['photo_1.jpg']);
    expect(await DraftRepository(database).read(), isNull);
  });

  testWidgets('a discarded draft does not come back', (tester) async {
    final database = testDatabase();
    await openForm(tester, existing: database);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();

    expect(await DraftRepository(database).read(), isNull);
  });

  testWidgets('nothing is kept from an untouched form', (tester) async {
    final database = testDatabase();
    await openForm(tester, existing: database, type: false);

    expect(await DraftRepository(database).read(), isNull);
  });

  testWidgets('a photo taken while the app was closed is kept', (tester) async {
    final database = testDatabase();
    await openForm(tester, existing: database);

    await reopen(
      tester,
      database,
      photos: FakePhotoStore()..lost = ['lost.jpg'],
    );

    expect(find.text('1/6'), findsOneWidget);
    expect((await DraftRepository(database).read())?.photos, ['lost.jpg']);
  });

  testWidgets('an unreadable draft does not block a new one', (tester) async {
    final database = testDatabase();
    await database
        .into(database.preferences)
        .insert(
          PreferencesCompanion.insert(
            key: 'observation_draft',
            value: 'not json',
          ),
        );

    await openForm(tester, existing: database);

    expect(find.text('Orchid'), findsOneWidget);
    expect((await DraftRepository(database).read())?.title, 'Orchid');
  });
}
