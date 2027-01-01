import 'package:connectivity_plus/connectivity_plus.dart';

/// How the phone is connected. Wired counts as Wi-Fi: it costs no data.
enum NetworkKind { none, wifi, other }

abstract class Network {
  Future<NetworkKind> current();
  Stream<NetworkKind> get changes;
}

class DeviceNetwork implements Network {
  DeviceNetwork([Connectivity? connectivity])
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  @override
  Future<NetworkKind> current() async =>
      _kind(await _connectivity.checkConnectivity());

  @override
  Stream<NetworkKind> get changes =>
      _connectivity.onConnectivityChanged.map(_kind);

  NetworkKind _kind(List<ConnectivityResult> results) {
    if (results.contains(ConnectivityResult.wifi) ||
        results.contains(ConnectivityResult.ethernet)) {
      return NetworkKind.wifi;
    }
    final connected = results.any((r) => r != ConnectivityResult.none);
    return connected ? NetworkKind.other : NetworkKind.none;
  }
}
