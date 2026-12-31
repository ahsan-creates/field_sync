import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:field_sync/shared/application/active_project_provider.dart';
import 'package:field_sync/shared/application/dashboard_stats_provider.dart';
import 'package:field_sync/shared/application/observations_provider.dart';
import 'package:field_sync/shared/application/photo_providers.dart';
import 'package:field_sync/shared/application/projects_provider.dart';
import 'package:field_sync/shared/application/repository_providers.dart';
import 'package:field_sync/shared/application/settings_provider.dart';
import 'package:field_sync/shared/application/sync_providers.dart';
import 'package:field_sync/shared/application/sync_queue_provider.dart';
import 'package:field_sync/shared/data/repositories/auth_repository.dart';
import 'package:field_sync/shared/domain/models/api_failure.dart';
import 'package:field_sync/shared/domain/models/observation.dart';
import 'package:field_sync/shared/domain/models/user_session.dart';

part 'auth_session_provider.g.dart';

/// Asks whether another account's [unsent] observations may be deleted.
typedef ConfirmReplace = Future<bool> Function(int unsent);

/// Who is signed in on this device, or null. `isAuthenticated` is false when
/// the server wants the password again; the app stays usable meanwhile.
@Riverpod(keepAlive: true)
class AuthSession extends _$AuthSession {
  @override
  FutureOr<UserSession?> build() async {
    final repository = ref.watch(authRepositoryProvider);
    final subscription = repository.sessionExpired.listen((_) {
      final user = state.value;
      if (user != null) {
        state = AsyncData(user.copyWith(isAuthenticated: false));
      }
    });
    ref.onDispose(subscription.cancel);

    final user = await repository.current();
    if (user != null) unawaited(Future(_refreshProjects));
    return user;
  }

  /// Throws [ApiFailure].
  Future<void> signIn(
    String email,
    String password, {
    required ConfirmReplace confirmReplace,
  }) async => _complete(
    await ref.read(authRepositoryProvider).signIn(email, password),
    confirmReplace,
  );

  /// Sets a password with an invite code and signs in. Throws [ApiFailure].
  Future<void> acceptInvite(
    String email,
    String code,
    String password, {
    required ConfirmReplace confirmReplace,
  }) async => _complete(
    await ref.read(authRepositoryProvider).acceptInvite(email, code, password),
    confirmReplace,
  );

  /// How many observations would be lost by removing the data: all that have
  /// not synced, whether or not they are still in the outbox.
  Future<int> unsentCount() async {
    final observations = await ref
        .read(observationRepositoryProvider)
        .getObservations();
    return observations
        .where((o) => o.status != ObservationStatus.synced)
        .length;
  }

  /// Signs out and removes the account's data from the device.
  Future<void> signOut() async {
    await _removeData();
    await ref.read(authRepositoryProvider).signOut();
    state = const AsyncData(null);
    _reload();
  }

  Future<void> _complete(
    PendingSignIn signIn,
    ConfirmReplace confirmReplace,
  ) async {
    final settings = ref.read(settingsRepositoryProvider);
    final owner = await settings.getOwnerId();

    // Data that is not this account's must not be shown to it. With no owner
    // it predates sign-in: sample and test entries.
    if (owner != signIn.user.id) {
      final unsent = owner == null ? 0 : await unsentCount();
      if (unsent > 0 && !await confirmReplace(unsent)) {
        await ref.read(authRepositoryProvider).discard(signIn);
        return;
      }
      await _removeData();
      await settings.saveOwnerId(signIn.user.id);
    }

    await ref.read(authRepositoryProvider).keep(signIn);
    _reload();
    await _refreshProjects();
    state = AsyncData(signIn.user);
  }

  Future<void> _removeData() async {
    // A sync still running must not write the old account's data back.
    ref.read(syncRunsProvider).cancel();
    await ref.read(appDatabaseProvider).clear();
    await ref.read(photoStoreProvider).deleteAll();
  }

  void _reload() {
    ref.invalidate(projectsProvider);
    ref.invalidate(activeProjectProvider);
    ref.invalidate(observationsProvider);
    ref.invalidate(syncQueueProvider);
    ref.invalidate(dashboardStatsProvider);
    ref.invalidate(settingsProvider);
  }

  /// The stored projects serve until the server can be reached.
  Future<void> _refreshProjects() async {
    try {
      await ref.read(projectsProvider.notifier).refresh();
    } on ApiFailure {
      // Offline, or the session ended; the latter is reported separately.
    }
  }
}
