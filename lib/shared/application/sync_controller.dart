import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:field_sync/shared/application/auth_session_provider.dart';
import 'package:field_sync/shared/application/crash_providers.dart';
import 'package:field_sync/shared/application/dashboard_stats_provider.dart';
import 'package:field_sync/shared/application/notices_provider.dart';
import 'package:field_sync/shared/application/projects_provider.dart';
import 'package:field_sync/shared/application/observations_provider.dart';
import 'package:field_sync/shared/application/photo_providers.dart';
import 'package:field_sync/shared/application/repository_providers.dart';
import 'package:field_sync/shared/application/sync_providers.dart';
import 'package:field_sync/shared/application/settings_provider.dart';
import 'package:field_sync/shared/application/sync_queue_provider.dart';
import 'package:field_sync/shared/data/services/network.dart';
import 'package:field_sync/shared/data/sync/sync_engine.dart';
import 'package:field_sync/shared/domain/models/api_failure.dart';
import 'package:field_sync/shared/domain/models/sync_item.dart';
import 'package:field_sync/l10n/l10n.dart';

part 'sync_controller.g.dart';

enum SyncOutcome {
  done,
  someFailed,
  offline,
  waitingForWifi,
  signInNeeded,
  unreachable,
  turnedOff,
}

/// What to tell someone who asked for a sync.
String syncMessage(AppLocalizations l10n, SyncOutcome outcome) =>
    switch (outcome) {
      SyncOutcome.done => l10n.syncDone,
      SyncOutcome.someFailed => l10n.syncSomeFailed,
      SyncOutcome.offline => l10n.syncOffline,
      SyncOutcome.waitingForWifi => l10n.syncWaitingForWifi,
      SyncOutcome.signInNeeded => l10n.syncSignInNeeded,
      SyncOutcome.unreachable => l10n.syncUnreachable,
      SyncOutcome.turnedOff => l10n.syncTurnedOff,
    };

/// The wait after the first failure; it doubles up to [_longestWait].
const Duration _firstWait = Duration(seconds: 5);
const Duration _longestWait = Duration(minutes: 5);

/// Decides when to sync. Its state is whether a sync is running.
@Riverpod(keepAlive: true)
class SyncController extends _$SyncController {
  Future<SyncOutcome>? _running;
  bool _askedAgain = false;
  Timer? _retry;
  int _failures = 0;
  Set<String> _queued = {};

  @override
  bool build() {
    final network = ref.watch(networkProvider);
    final subscription = network.changes.listen((kind) {
      if (kind != NetworkKind.none) unawaited(sync());
    });
    ref.onDispose(() {
      subscription.cancel();
      _retry?.cancel();
    });

    ref.listen(authSessionProvider, (previous, next) {
      final signedIn = next.value?.isAuthenticated ?? false;
      final wasSignedIn = previous?.value?.isAuthenticated ?? false;
      if (signedIn && !wasSignedIn) {
        unawaited(Future(sync));
        unawaited(Future(() => ref.read(noticesProvider).askPermission()));
      }
    }, fireImmediately: true);

    // A new or retried entry in the queue is sent without being asked.
    ref.listen(syncQueueProvider, (_, next) {
      final queued = {
        for (final item in next.value ?? const <SyncItem>[])
          if (item.status == SyncStatus.pending)
            '${item.id} ${item.retryCount}',
      };
      final isNew = queued.difference(_queued).isNotEmpty;
      _queued = queued;
      if (isNew) unawaited(Future(sync));
    }, fireImmediately: true);

    return false;
  }

  /// Syncs now if allowed. [manual] is a request from the researcher, which
  /// also works when automatic sync is off.
  Future<SyncOutcome> sync({bool manual = false}) {
    final running = _running;
    if (running != null) {
      // Something may have been added since that run read the queue.
      _askedAgain = true;
      return running;
    }
    return _running = _sync(manual).whenComplete(() {
      _running = null;
      if (_askedAgain) {
        _askedAgain = false;
        // Not after a failure: that waits for its turn.
        if (_retry == null) unawaited(Future(sync));
      }
    });
  }

  Future<SyncOutcome> _sync(bool manual) async {
    _retry?.cancel();
    _retry = null;

    final user = await ref.read(authSessionProvider.future);
    if (user == null || !user.isAuthenticated) return SyncOutcome.signInNeeded;
    final settings = await ref.read(settingsProvider.future);
    if (!manual && settings.isOfflineMode) return SyncOutcome.turnedOff;
    final kind = await ref.read(networkProvider).current();
    if (kind == NetworkKind.none) return SyncOutcome.offline;
    if (settings.syncOverWifiOnly && kind != NetworkKind.wifi) {
      return SyncOutcome.waitingForWifi;
    }

    final run = ref.read(syncRunsProvider).start();
    final engine = SyncEngine(
      ref.read(appDatabaseProvider),
      ref.read(apiClientProvider),
      ref.read(photoStoreProvider),
      ref.read(settingsRepositoryProvider),
    );
    state = true;
    try {
      final failed = await engine.run(
        run,
        retentionDays: settings.retentionDays,
      );
      _failures = 0;
      // Someone who asked for the sync is told on screen.
      if (!manual && failed > 0) {
        unawaited(ref.read(noticesProvider).uploadsFailed(failed));
      }
      await _refreshProjects(run);
      return failed == 0 ? SyncOutcome.done : SyncOutcome.someFailed;
    } on ApiFailure catch (failure) {
      if (failure.code == ApiFailure.invalidSession) {
        return SyncOutcome.signInNeeded;
      }
      _tryLater();
      return SyncOutcome.unreachable;
    } on SyncCancelled {
      return SyncOutcome.signInNeeded;
    } on Exception catch (error, stack) {
      // A full disk, for instance. The queue is untouched.
      unawaited(ref.read(crashReporterProvider).record(error, stack));
      _tryLater();
      return SyncOutcome.someFailed;
    } finally {
      state = false;
      if (!run.isCancelled) {
        if (!manual && run.delayedUploads > 0) {
          unawaited(ref.read(noticesProvider).uploaded(run.delayedUploads));
        }
        ref.invalidate(observationsProvider);
        ref.invalidate(syncQueueProvider);
        ref.invalidate(dashboardStatsProvider);
      }
    }
  }

  /// So that a project added meanwhile appears without restarting the app.
  Future<void> _refreshProjects(SyncRun run) async {
    if (run.isCancelled) return;
    try {
      await ref.read(projectsProvider.notifier).refresh();
    } on ApiFailure {
      // The stored list serves until next time.
    }
  }

  void _tryLater() {
    final wait = _firstWait * (1 << _failures.clamp(0, 10));
    _failures++;
    _retry = Timer(wait > _longestWait ? _longestWait : wait, () {
      _retry = null;
      unawaited(sync());
    });
  }
}
