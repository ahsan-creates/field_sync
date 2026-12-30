import 'package:field_sync/shared/application/repository_providers.dart';
import 'package:field_sync/shared/application/settings_provider.dart';
import 'package:field_sync/shared/data/repositories/settings_repository.dart';
import 'package:field_sync/shared/domain/models/app_settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/test_database.dart';

class _FailingSettingsRepository extends DriftSettingsRepository {
  _FailingSettingsRepository(super.database);

  @override
  Future<void> saveSettings(AppSettings settings) async =>
      throw Exception('disk full');
}

void main() {
  test('a change that cannot be saved is undone', () async {
    final database = testDatabase();
    final container = ProviderContainer(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(
          _FailingSettingsRepository(database),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(settingsProvider, (_, _) {});

    await container.read(settingsProvider.notifier).toggleOfflineMode(true);

    final settings = await container.read(settingsProvider.future);
    expect(settings.isOfflineMode, isFalse);
  });
}
