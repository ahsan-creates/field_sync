import 'package:field_sync/shared/application/notices_provider.dart';
import 'package:field_sync/shared/application/repository_providers.dart';
import 'package:field_sync/shared/application/sync_providers.dart';
import 'package:field_sync/shared/data/services/api_client.dart';
import 'package:field_sync/shared/domain/models/user_session.dart';
import 'package:field_sync/shared/data/services/session_store.dart';

import 'package:flutter_riverpod/misc.dart';

import 'fake_network.dart';
import 'fake_notifier.dart';
import 'fake_server.dart';

const signedInUser = UserSession(
  id: 'user-a',
  email: 'user-a@example.org',
  name: 'Jane Smith',
  isAuthenticated: true,
);

/// A store that already holds [signedInUser].
FakeSessionStore signedInStore() => FakeSessionStore()
  ..session = const StoredSession(
    user: signedInUser,
    refreshToken: 'refresh-0',
  );

/// Puts [server] and [store] behind the app's real client.
List<Override> serverOverrides(
  FakeServer server,
  FakeSessionStore store, {
  FakeNetwork? network,
  FakeNotifier? notifier,
}) => [
  sessionStoreProvider.overrideWithValue(store),
  networkProvider.overrideWithValue(network ?? FakeNetwork()),
  notifierProvider.overrideWithValue(notifier ?? FakeNotifier()),
  apiClientProvider.overrideWithValue(
    ApiClient(baseUrl: 'http://server', store: store, adapter: server),
  ),
];
