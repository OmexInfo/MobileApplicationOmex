import 'dart:io';

import 'package:android_id/android_id.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:logger/logger.dart';

import '../helper/cart_database.dart';
import 'custom_snackbar.dart';

class Utils {
  Future<String?> getDeviceId() async {
    var deviceInfo = DeviceInfoPlugin();
    if (Platform.isIOS) {
      var iosDeviceInfo = await deviceInfo.iosInfo;
      return iosDeviceInfo.identifierForVendor;
    } else if (Platform.isAndroid) {
      return const AndroidId().getId();
    }
    return null;
  }
}

Color getColorWithOpacity(Color color, double opacity) {
  assert(opacity >= 0.0 && opacity <= 1.0, 'Opacity must be between 0.0 and 1.0');
  return color.withAlpha((opacity * 255).round());
}

void printData(String title, Object message) {
  final logger = Logger();
  logger.e(title, error: message);
}

void printError(String title, Object message) {
  final logger = Logger();
  logger.e(title, error: message);
}

void printDebug(String title, Object message) {
  final logger = Logger();
  logger.d(title, error: message);
}

void printInfo(String title, Object message) {
  final logger = Logger();
  logger.i(title, error: message);
}

void printVerb(String title, Object message) {
  final logger = Logger();
  logger.v(title, error: message);
}

Future<String?> getDeviceUniqueId() async {
  String? deviceIdentifier;
  final DeviceInfoPlugin deviceInfoPlugin = DeviceInfoPlugin();

  try {
    if (kIsWeb) {
      final WebBrowserInfo webInfo = await deviceInfoPlugin.webBrowserInfo;
      deviceIdentifier =
          webInfo.vendor! + webInfo.userAgent! + webInfo.hardwareConcurrency.toString();
    } else if (Platform.isAndroid) {
      final AndroidDeviceInfo androidInfo = await deviceInfoPlugin.androidInfo;
      deviceIdentifier = androidInfo.id;
    } else if (Platform.isIOS) {
      final IosDeviceInfo iosInfo = await deviceInfoPlugin.iosInfo;
      deviceIdentifier = iosInfo.identifierForVendor;
    } else if (Platform.isLinux) {
      final LinuxDeviceInfo linuxInfo = await deviceInfoPlugin.linuxInfo;
      deviceIdentifier = linuxInfo.machineId;
    }
  } on Exception {
    deviceIdentifier = "Unknown";
  }

  return deviceIdentifier;
}

Future<void> showClearCartConfirmationDialog(BuildContext context) async {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        title: const Text('Clear Cart'),
        content: const SingleChildScrollView(
          child: ListBody(
            children: <Widget>[Text('Are you sure you want to clear all items from your cart?')],
          ),
        ),
        actions: <Widget>[
          TextButton(
            child: const Text('Cancel'),
            onPressed: () {
              Navigator.of(dialogContext).pop();
            },
          ),
          TextButton(
            child: const Text('Clear'),
            onPressed: () async {
              await CartDatabase.instance.clearCart();
              if (context.mounted) {
                CustomSnackBarHelper.snackBarErrorMsg(
                  context,
                  "Cart cleared successfully!",
                  ErrorType.isSuccess,
                );
              }
              Navigator.of(dialogContext).pop();
            },
          ),
        ],
      );
    },
  );
}
