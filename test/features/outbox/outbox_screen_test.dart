import 'package:field_sync/features/outbox/presentation/screens/outbox_screen.dart';
import 'package:field_sync/shared/application/repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/test_database.dart';

void main() {
  testWidgets('discarding an item updates the list without a spinner', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(testDatabase())],
        child: const MaterialApp(home: OutboxScreen()),
      ),
    );
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(find.text('Soil pH Measurement'), findsOneWidget);

    await tester.tap(find.text('Discard').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Discard').last);
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsNothing);

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Soil pH Measurement'), findsNothing);
    expect(find.text('Ice Core Breakdown'), findsOneWidget);
  });

  testWidgets('keeping an item leaves it in the list', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(testDatabase())],
        child: const MaterialApp(home: OutboxScreen()),
      ),
    );
    await tester.pumpAndSettle(const Duration(seconds: 1));

    await tester.tap(find.text('Discard').first);
    await tester.pumpAndSettle();
    expect(find.text('Discard upload?'), findsOneWidget);
    await tester.tap(find.text('Keep'));
    await tester.pumpAndSettle(const Duration(seconds: 1));

    expect(find.text('Soil pH Measurement'), findsOneWidget);
  });
}
