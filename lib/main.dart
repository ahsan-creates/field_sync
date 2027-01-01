import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:field_sync/app/router.dart';
import 'package:field_sync/core/theme/app_theme.dart';
import 'package:field_sync/shared/application/crash_providers.dart';
import 'package:field_sync/shared/application/settings_provider.dart';
import 'package:field_sync/shared/application/sync_controller.dart';
import 'package:field_sync/shared/data/services/crash_reporter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:field_sync/l10n/l10n.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // The bundled font's licence, shown with the others under Legal & Licenses.
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'Outfit',
    ], await rootBundle.loadString('assets/fonts/OFL.txt'));
  });

  final reporter = await startCrashReporting();
  reportUnhandledErrors(reporter);

  runApp(
    ProviderScope(
      overrides: [crashReporterProvider.overrideWithValue(reporter)],
      observers: [CrashReportingObserver(reporter)],
      child: const FieldSyncApp(),
    ),
  );
}

class FieldSyncApp extends ConsumerStatefulWidget {
  const FieldSyncApp({super.key});

  @override
  ConsumerState<FieldSyncApp> createState() => _FieldSyncAppState();
}

class _FieldSyncAppState extends ConsumerState<FieldSyncApp> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Reading it starts syncing; returning to the app syncs again.
    final sync = ref.read(syncControllerProvider.notifier);
    _lifecycle = AppLifecycleListener(onResume: sync.sync);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'FieldSync',
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode:
          ref.watch(settingsProvider).value?.themeMode ?? ThemeMode.system,
      routerConfig: ref.watch(routerProvider),
      debugShowCheckedModeBanner: false,
    );
  }
}
