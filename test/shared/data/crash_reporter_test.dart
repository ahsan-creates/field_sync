import 'package:field_sync/shared/application/crash_providers.dart';
import 'package:field_sync/shared/data/services/crash_reporter.dart';
import 'package:field_sync/shared/domain/models/api_failure.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Keeps what would have been sent.
class _Crashlytics implements FirebaseCrashlytics {
  final List<Object?> sent = [];

  @override
  dynamic noSuchMethod(Invocation invocation) {
    sent.addAll(invocation.positionalArguments);
    sent.addAll(invocation.namedArguments.values);
    return Future<void>.value();
  }
}

class _Reporter extends NoCrashReporter {
  final List<Object> errors = [];

  @override
  Future<void> record(
    Object error,
    StackTrace? stack, {
    bool fatal = false,
  }) async => errors.add(error);
}

void main() {
  test('sends the kind of error, never its message', () async {
    final crashlytics = _Crashlytics();

    await FirebaseCrashReporter(
      crashlytics,
    ).record(StateError('Orchid at -3.1, -60.0'), StackTrace.current);

    expect(crashlytics.sent, contains('StateError'));
    expect(crashlytics.sent.join(), isNot(contains('Orchid')));
  });

  test('without Firebase the app starts and reports nothing', () async {
    TestWidgetsFlutterBinding.ensureInitialized();

    final reporter = await startCrashReporting();

    expect(reporter.isEnabled, isFalse);
  });

  test('errors nothing else handled are reported', () {
    final showError = FlutterError.onError;
    final platform = PlatformDispatcher.instance.onError;
    addTearDown(() {
      FlutterError.onError = showError;
      PlatformDispatcher.instance.onError = platform;
    });
    FlutterError.onError = (_) {};
    final reporter = _Reporter();

    reportUnhandledErrors(reporter);
    FlutterError.onError!(FlutterErrorDetails(exception: StateError('a')));
    PlatformDispatcher.instance.onError!(ArgumentError('b'), StackTrace.empty);

    expect(reporter.errors, [isStateError, isArgumentError]);
  });

  test('a failing provider is reported, being offline is not', () async {
    final reporter = _Reporter();
    final container = ProviderContainer(
      observers: [CrashReportingObserver(reporter)],
      retry: (_, _) => null,
    );
    addTearDown(container.dispose);

    final broken = Provider<int>((ref) => throw StateError('broken'));
    final offline = FutureProvider<int>(
      (ref) async => throw const ApiFailure(ApiFailure.unreachable),
    );

    expect(() => container.read(broken), throwsA(anything));
    container.listen(offline, (_, _) {});
    await pumpEventQueue();

    expect(reporter.errors, hasLength(1));
  });
}
