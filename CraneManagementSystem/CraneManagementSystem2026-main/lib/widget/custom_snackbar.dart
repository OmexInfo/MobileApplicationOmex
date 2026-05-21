import 'package:fleet_management/utils/app_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CustomSnackBarHelper {
  static void snackBarSuccessMsg(BuildContext context, String text) {
    final snackBar = SnackBar(
      behavior: SnackBarBehavior.floating,
      content: Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 12, color: Colors.white),
      ),
      elevation: 6.0,
      duration: const Duration(seconds: 2),
      backgroundColor: Colors.green,
      action: SnackBarAction(
        label: 'Dismiss',
        textColor: Colors.white,
        onPressed: () {},
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  static void snackBarErrorMsg(BuildContext context, String text) {
    final snackBar = SnackBar(
      behavior: SnackBarBehavior.floating,
      content: Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 12, color: Colors.white),
      ),
      elevation: 6.0,
      duration: const Duration(seconds: 2),
      backgroundColor: Colors.red,
      action: SnackBarAction(
        label: 'Dismiss',
        textColor: Colors.white,
        onPressed: () {},
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  static void snackBarErrorMsgWithPosition(BuildContext context, String text) {
    final snackBar = SnackBar(
      behavior: SnackBarBehavior.floating,
      content: Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 12, color: Colors.white),
      ),
      margin: const EdgeInsets.only(bottom: 75.0, left: 20.0, right: 20.0),
      elevation: 6.0,
      duration: const Duration(seconds: 2),
      backgroundColor: Colors.red,
      action: SnackBarAction(
        label: 'Dismiss',
        textColor: Colors.white,
        onPressed: () {},
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  static void showGetXCustomSnackBar({
    required String message,
    Color backgroundColor = Colors.red,
  }) {
    Get.showSnackbar(
      GetSnackBar(
        message: message,
        backgroundColor: backgroundColor,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16.0),
        duration: const Duration(seconds: 2),
        borderRadius: 5,
      ),
    );
  }

  static void showGetXCustomSnackBarCatch({
    required String message,
    Color backgroundColor = Colors.red,
  }) {
    printData("Try Catch Error", message.toString());

    Get.showSnackbar(
      GetSnackBar(
        message: message,
        backgroundColor: backgroundColor,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16.0),
        duration: const Duration(seconds: 2),
        borderRadius: 5,
      ),
    );
  }
}
