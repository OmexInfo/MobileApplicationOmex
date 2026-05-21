import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CustomSnackBarHelper {
  static void snackBarSuccessMsg(BuildContext context, String text) {
    final snackBar = SnackBar(
      behavior: SnackBarBehavior.floating,
      content: Text(
        text,
        style: const TextStyle(
            fontWeight: FontWeight.w500, fontSize: 12, color: Colors.white),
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
        style: const TextStyle(
            fontWeight: FontWeight.w500, fontSize: 12, color: Colors.white),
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

  static void showGetXCustomSnackBar({
    required String message,
    Color backgroundColor = Colors.red,
    SnackPosition snackPosition =SnackPosition.BOTTOM,
  }) {
    Get.showSnackbar(
      GetSnackBar(
        message: message,
        backgroundColor: backgroundColor,
        snackPosition: snackPosition,
        margin: const EdgeInsets.only(left: 15,right: 15,bottom: 15),
        duration: const Duration(seconds: 2),
        borderRadius: 5,
      ),
    );
  }
}
