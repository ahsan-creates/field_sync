import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:field_sync/shared/data/services/crash_reporter.dart';
import 'package:field_sync/shared/domain/models/api_failure.dart';
import 'package:field_sync/shared/data/services/photo_store.dart';

part 'crash_providers.g.dart';

/// Replaced at startup when Firebase is set up.
@Riverpod(keepAlive: true)
CrashReporter crashReporter(Ref ref) => const NoCrashReporter();

/// Reports providers that fail. Their errors are shown on screen and would
/// otherwise never reach us.
final class CrashReportingObserver extends ProviderObserver {
  CrashReportingObserver(this._reporter);

  final CrashReporter _reporter;

  @override
  void providerDidFail(
    ProviderObserverContext context,
    Object error,
    StackTrace stackTrace,
  ) {
    // Expected, such as being offline.
    if (error is ApiFailure || error is PhotoFailure) return;
    _reporter.record(error, stackTrace);
  }
}
