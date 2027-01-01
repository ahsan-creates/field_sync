import 'package:field_sync/features/settings_auth/presentation/screens/settings_screen.dart';
import 'package:field_sync/shared/application/repository_providers.dart';
import 'package:field_sync/shared/data/repositories/settings_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../support/fake_server.dart';
import '../../support/server_overrides.dart';
import '../../support/test_database.dart';

void main() {
  testWidgets('shows the installed version', (tester) async {
    PackageInfo.setMockInitialValues(
      appName: 'FieldSync',
      packageName: 'com.ahsan.creates.fieldsync',
      version: '1.2.3',
      buildNumber: '4',
      buildSignature: '',
    );
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...serverOverrides(FakeServer(), signedInStore()),
          appDatabaseProvider.overrideWithValue(testDatabase()),
        ],
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('1.2.3 (4)'), findsOneWidget);
    expect(find.text('Jane Smith'), findsOneWidget);
  });

  testWidgets('a chosen theme is shown and saved', (tester) async {
    final database = testDatabase();
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...serverOverrides(FakeServer(), signedInStore()),
          appDatabaseProvider.overrideWithValue(database),
        ],
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Same as the phone'), findsOneWidget);

    await tester.tap(find.text('Theme'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    expect(find.text('Dark'), findsOneWidget);
    final saved = await DriftSettingsRepository(database).getSettings();
    expect(saved.themeMode, ThemeMode.dark);
  });
}
