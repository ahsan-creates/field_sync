import 'dart:async';

import 'package:field_sync/shared/data/services/network.dart';

class FakeNetwork implements Network {
  NetworkKind kind = NetworkKind.wifi;
  final StreamController<NetworkKind> _changes = StreamController.broadcast();

  /// As when the phone connects or disconnects.
  void change(NetworkKind to) {
    kind = to;
    _changes.add(to);
  }

  @override
  Future<NetworkKind> current() async => kind;

  @override
  Stream<NetworkKind> get changes => _changes.stream;
}
