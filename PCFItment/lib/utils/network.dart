import 'package:connectivity_plus/connectivity_plus.dart';

enum NetworkSpeed {
  unknown,
  slow,
  moderate,
  fast,
}

class Network {
  static Future<bool> isConnected() async {
    var connectivityResult = await Connectivity().checkConnectivity();

    if (connectivityResult.contains(ConnectivityResult.mobile) || connectivityResult.contains(ConnectivityResult.wifi)) {
      var networkSpeed = _inferNetworkSpeed();
      if (networkSpeed == NetworkSpeed.fast || networkSpeed == NetworkSpeed.moderate) {
        return true;
      } else {
        return false;
      }
    } else {
      return false;
    }
  }

  static NetworkSpeed _inferNetworkSpeed() {
    if (Duration.zero < const Duration(milliseconds: 500)) {
      return NetworkSpeed.fast;
    } else if (const Duration(milliseconds: 500) < const Duration(milliseconds: 1500)) {
      return NetworkSpeed.moderate;
    } else {
      return NetworkSpeed.slow;
    }
  }
}
