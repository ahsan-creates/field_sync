import 'package:field_sync/features/project_history/presentation/screens/history_screen.dart';
import 'package:field_sync/shared/application/repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/test_database.dart';

void main() {
  testWidgets('the header leaves the title bar its full height', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(testDatabase())],
        child: const MaterialApp(home: HistoryScreen()),
      ),
    );
    await tester.pumpAndSettle(const Duration(seconds: 2));

    final appBar = tester.getRect(find.byType(AppBar));
    final search = tester.getRect(find.byType(SearchBar));
    // Title bar, then the 8px padding above the search field.
    expect(search.top, appBar.top + kToolbarHeight + 8);
    expect(tester.takeException(), isNull);
  });
}
