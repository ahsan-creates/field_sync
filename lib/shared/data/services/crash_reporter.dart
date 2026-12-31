import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Tells us when the app fails on someone's phone.
///
/// Only the kind of error and where it happened are sent. Error messages can
/// quote what a researcher wrote or where they were, so they stay on the phone.
abstract class CrashReporter {
  /// False when this build has no Firebase project to report to.
  bool get isEnabled;

  Future<void> record(Object error, StackTrace? stack, {bool fatal = false});

  /// Closes the app on purpose, to check that reports arrive.
  void crash();
}

class NoCrashReporter implements CrashReporter {
  const NoCrashReporter();

  @override
  bool get isEnabled => false;

  @override
  Future<void> record(
    Object error,
    StackTrace? stack, {
    bool fatal = false,
  }) async => debugPrint('$error\n${stack ?? ''}');

  @override
  void crash() {}
}

class FirebaseCrashReporter implements CrashReporter {
  FirebaseCrashReporter(this._crashlytics);

  final FirebaseCrashlytics _crashlytics;

  @override
  bool get isEnabled => true;

  @override
  Future<void> record(Object error, StackTrace? stack, {bool fatal = false}) {
    if (kDebugMode) debugPrint('$error\n${stack ?? ''}');
    return _crashlytics.recordError(
      '${error.runtimeType}',
      stack,
      fatal: fatal,
      // It would print the report again.
      printDetails: false,
    );
  }

  @override
  void crash() => _crashlytics.crash();
}

/// Debug builds report to the development Firebase project and release builds
/// to the production one, chosen by which configuration files were built in.
/// Without them the app runs and reports nothing.
Future<CrashReporter> startCrashReporting() async {
  try {
    await Firebase.initializeApp();
    return FirebaseCrashReporter(FirebaseCrashlytics.instance);
  } catch (error) {
    debugPrint('Crash reporting is off: $error');
    return const NoCrashReporter();
  }
}

/// Sends every error nothing else handled to [reporter].
void reportUnhandledErrors(CrashReporter reporter) {
  final showError = FlutterError.onError;
  FlutterError.onError = (details) {
    showError?.call(details);
    if (!details.silent) reporter.record(details.exception, details.stack);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    reporter.record(error, stack, fatal: true);
    return true;
  };
}
