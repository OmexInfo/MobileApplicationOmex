import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NetworkManager extends GetxController {
  static NetworkManager get instance => Get.find();

  final Connectivity _connectivity = Connectivity();
  late StreamSubscription<List<ConnectivityResult>> _connectivitySubscription;
  final RxList<ConnectivityResult> _connectionStatus = <ConnectivityResult>[ConnectivityResult.none].obs;

  @override
  void onInit() {
    super.onInit();
    _initConnectivity();
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(_updateConnectionStatus);
  }

  Future<void> _initConnectivity() async {
    try {
      final result = await _connectivity.checkConnectivity();
      _updateConnectionStatus(result);
    } catch (e) {
      debugPrint('Error initializing connectivity: $e');
    }
  }

  void _updateConnectionStatus(List<ConnectivityResult> result) {
    _connectionStatus.value = result;

    // Check if there's no connectivity at all
    if (result.contains(ConnectivityResult.none) || result.isEmpty) {
      _showNoInternetSnackbar();
    } else {
      if (Get.isSnackbarOpen) {
        Get.closeAllSnackbars();
      }
    }
  }

  void _showNoInternetSnackbar() {
    Get.showSnackbar(
      GetSnackBar(
        title: 'No Internet Connection',
        message: 'Please check your internet connection',
        icon: const Icon(Icons.wifi_off, color: Colors.white),
        duration: const Duration(days: 1), // Keep showing until reconnected
        backgroundColor: Colors.red.shade700,
        isDismissible: false,
        snackPosition: SnackPosition.TOP,
      ),
    );
  }

  bool get isConnected =>
      !_connectionStatus.contains(ConnectivityResult.none) &&
          _connectionStatus.isNotEmpty;

  List<ConnectivityResult> get connectionStatus => _connectionStatus;

  Future<bool> checkConnectivity() async {
    try {
      final result = await _connectivity.checkConnectivity();
      return !result.contains(ConnectivityResult.none) && result.isNotEmpty;
    } catch (e) {
      debugPrint('Error checking connectivity: $e');
      return false;
    }
  }

  Future<bool> isInternetAvailable() async {
    // You can add additional logic here to ping a server
    // to verify actual internet access, not just connectivity
    return await checkConnectivity();
  }

  @override
  void onClose() {
    _connectivitySubscription.cancel();
    super.onClose();
  }
}