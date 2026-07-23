import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class ConnectivityService {
  ConnectivityService(this._connectivity);
  final Connectivity _connectivity;

  // onConnectivityChanged emits a single ConnectivityResult per event
  Stream<ConnectivityResult> get connectivityStream =>
      // Some versions of connectivity_plus may emit a List<ConnectivityResult>
      // so normalize to a single ConnectivityResult per event.
      _connectivity.onConnectivityChanged.map((event) {
        if (event.isNotEmpty) {
          return event.first;
        }

        return ConnectivityResult.none;
      });

  String getConnectionType(ConnectivityResult result) => switch (result) {
        ConnectivityResult.wifi => 'WiFi',
        ConnectivityResult.mobile => 'Mobile Data',
        ConnectivityResult.ethernet => 'Ethernet',
        ConnectivityResult.bluetooth => 'Bluetooth',
        ConnectivityResult.none => 'No Connection',
        ConnectivityResult.vpn => 'VPN',
        ConnectivityResult.satellite => 'Satellite',
        ConnectivityResult.other => 'Other',
      };

  Future<bool> isConnected() async {
    final result = await _connectivity.checkConnectivity();
    return result.isNotEmpty && result.first != ConnectivityResult.none;
  }

  Future<bool> isMobile() async {
    final result = await _connectivity.checkConnectivity();
    return result.isNotEmpty && result.first == ConnectivityResult.mobile;
  }

  Future<bool> isWifi() async {
    final result = await _connectivity.checkConnectivity();
    return result.isNotEmpty && result.first == ConnectivityResult.wifi;
  }
}
