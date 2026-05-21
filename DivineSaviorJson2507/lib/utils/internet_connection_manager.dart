import 'package:flutter/foundation.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';

class InternetConnectionManager {
  bool isDeviceConnected = false;

  bool internetCheck = false;

  void checkInternetConnection(VoidCallback setStateCallback) async {
    isDeviceConnected = await InternetConnectionChecker().hasConnection;
    internetCheck = isDeviceConnected;
    if (!isDeviceConnected) {
      if (kDebugMode) {
        print("No internet connection");
      }
    }

    setStateCallback();

    InternetConnectionChecker().onStatusChange.listen((status) {
      if (status == InternetConnectionStatus.connected) {
        internetCheck = true;

        setStateCallback();
        if (kDebugMode) {
          print("Internet connected");
        }
      } else {
        internetCheck = false;
        setStateCallback();
        if (kDebugMode) {
          print("Internet disconnected");
        }
      }
    });
  }
}
