import 'dart:io';

import 'package:android_id/android_id.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:logger/logger.dart';

void showCustomDialog(BuildContext context, String title, String content, String yesBtnTxt, String closeBtnTxt) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // Close the dialog
            },
            child: Text(yesBtnTxt),
          ),
          const SizedBox(width: 20),
          const SizedBox(width: 20),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // Close the dialog
            },
            child: Text(closeBtnTxt),
          ),
        ],
      );
    },
  );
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

Future<String?> getDeviceId() async {
  var deviceInfo = DeviceInfoPlugin();
  if (Platform.isIOS) {
    var iosDeviceInfo = await deviceInfo.iosInfo;
    return iosDeviceInfo.identifierForVendor; // unique ID on iOS
  } else if (Platform.isAndroid) {
    return const AndroidId().getId(); // unique ID on Android
  }
  return null;
}

Color getColorWithOpacity(Color color, double opacity) {
  assert(opacity >= 0.0 && opacity <= 1.0, 'Opacity must be between 0.0 and 1.0');
  return color.withAlpha((opacity * 255).round());
}
