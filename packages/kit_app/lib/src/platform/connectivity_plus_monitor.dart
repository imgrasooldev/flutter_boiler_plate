import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:kit_core/kit_core.dart';

/// [ConnectivityMonitor] backed by `connectivity_plus`: "online" means the
/// device has Wi-Fi, mobile data, Ethernet or VPN. See the interface docs —
/// it is a hint, not proof of internet.
class ConnectivityPlusMonitor implements ConnectivityMonitor {
  new([Connectivity? connectivity])
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  @override
  Future<bool> isOnline() async =>
      _hasNetwork(await _connectivity.checkConnectivity());

  @override
  Stream<bool> watchOnline() async* {
    yield await isOnline();
    yield* _connectivity.onConnectivityChanged.map(_hasNetwork).distinct();
  }

  static bool _hasNetwork(List<ConnectivityResult> results) => results.any(
    (r) => r != ConnectivityResult.none && r != ConnectivityResult.bluetooth,
  );
}
