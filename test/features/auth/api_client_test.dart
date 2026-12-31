import 'package:field_sync/shared/data/services/api_client.dart';
import 'package:field_sync/shared/domain/models/api_failure.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_server.dart';
import '../../support/server_overrides.dart';

void main() {
  late FakeServer server;
  late FakeSessionStore store;
  late ApiClient client;

  setUp(() {
    server = FakeServer();
    store = signedInStore();
    client = ApiClient(baseUrl: 'http://server', store: store, adapter: server);
  });
  tearDown(() => client.dispose());

  Matcher failsWith(String code) => throwsA(
    isA<ApiFailure>().having((failure) => failure.code, 'code', code),
  );

  test('gets an access token first and keeps the new refresh token', () async {
    await client.get('/me');

    expect(server.requests, ['/auth/refresh', '/me']);
    expect(store.session?.refreshToken, 'refresh-1');
  });

  test('renews an expired access token and repeats the request', () async {
    await client.get('/me');
    server.expireAccessToken();

    await client.get('/me');

    expect(server.count('/auth/refresh'), 2);
    expect(store.session?.refreshToken, 'refresh-2');
  });

  test('requests made together refresh only once', () async {
    await Future.wait([client.get('/me'), client.get('/projects')]);

    expect(server.count('/auth/refresh'), 1);
  });

  test('being offline does not end the session', () async {
    server.offline = true;

    await expectLater(client.get('/me'), failsWith(ApiFailure.unreachable));

    expect(store.session?.user.isAuthenticated, isTrue);
  });

  test('a rejected session is reported and not tried again', () async {
    server.rejectsRefresh = true;
    var reported = 0;
    client.sessionExpired.listen((_) => reported++);

    await expectLater(client.get('/me'), failsWith('invalid_session'));
    await expectLater(client.get('/me'), failsWith('invalid_session'));

    expect(store.session?.user.isAuthenticated, isFalse);
    expect(server.count('/auth/refresh'), 1);
    expect(reported, 1);
  });

  test('a build without a server address says so', () async {
    final unconfigured = ApiClient(baseUrl: '', store: store);
    addTearDown(unconfigured.dispose);

    await expectLater(
      unconfigured.get('/me'),
      failsWith(ApiFailure.notConfigured),
    );
  });
}
