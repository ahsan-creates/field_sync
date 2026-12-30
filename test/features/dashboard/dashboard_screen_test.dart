import 'package:field_sync/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:field_sync/shared/application/repository_providers.dart';
import 'package:field_sync/shared/data/repositories/sync_repository.dart';
import 'package:field_sync/shared/widgets/indicators.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _FailingSyncRepository extends MockSyncRepository {
  @override
  Future<void> retryAll() async => throw Exception('offline');
}

void main() {
  Future<void> openDashboard(
    WidgetTester tester, {
    SyncRepository? syncRepository,
  }) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          if (syncRepository != null)
            syncRepositoryProvider.overrideWithValue(syncRepository),
        ],
        child: const MaterialApp(home: DashboardScreen()),
      ),
    );
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(seconds: 2));
    }
  }

  testWidgets('a failed Force Sync does not report success', (tester) async {
    await openDashboard(tester, syncRepository: _FailingSyncRepository());

    await tester.tap(find.text('Force Sync'));
    await tester.pump();

    expect(find.text('Sync failed. Try again.'), findsOneWidget);
    expect(find.text('Nothing left in the outbox.'), findsNothing);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('the project badge follows its observations', (tester) async {
    await openDashboard(tester);

    // The first mock project has one observation still pending.
    final badge = tester.widget<StatusBadge>(find.byType(StatusBadge));
    expect(badge.type, StatusType.pending);
  });
}
