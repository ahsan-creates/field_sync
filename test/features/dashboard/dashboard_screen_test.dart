import 'package:field_sync/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:field_sync/shared/application/repository_providers.dart';
import 'package:field_sync/shared/data/repositories/sync_repository.dart';
import 'package:field_sync/shared/widgets/indicators.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/test_database.dart';

class _FailingSyncRepository extends DriftSyncRepository {
  _FailingSyncRepository(super.database);

  @override
  Future<void> retryAll() async => throw Exception('offline');
}

void main() {
  Future<void> openDashboard(
    WidgetTester tester, {
    bool failingSync = false,
  }) async {
    final database = testDatabase();
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          if (failingSync)
            syncRepositoryProvider.overrideWithValue(
              _FailingSyncRepository(database),
            ),
        ],
        child: const MaterialApp(home: DashboardScreen()),
      ),
    );
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(seconds: 2));
    }
  }

  testWidgets('a failed Force Sync does not report success', (tester) async {
    await openDashboard(tester, failingSync: true);

    await tester.tap(find.text('Force Sync'));
    await tester.pump();

    expect(find.text('Sync failed. Try again.'), findsOneWidget);
    expect(find.textContaining('Uploading is not built'), findsNothing);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('the project badge follows its observations', (tester) async {
    await openDashboard(tester);

    // The first mock project has one observation still pending.
    final badge = tester.widget<StatusBadge>(find.byType(StatusBadge));
    expect(badge.type, StatusType.pending);
  });
}
