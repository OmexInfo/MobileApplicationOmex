import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:get/get.dart';

class CustomSnackBarHelper {
  static void snackBarSuccessMsg(BuildContext context, String text) {
    // Clear any existing snackbars before showing the new one
    ScaffoldMessenger.of(context).clearSnackBars();

    final snackBar = SnackBar(
      behavior: SnackBarBehavior.floating,
      content: Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 12, color: Colors.white),
      ),
      elevation: 6.0,
      duration: const Duration(seconds: 2),
      backgroundColor: Colors.green,
      // action: SnackBarAction(label: 'Dismiss', textColor: Colors.white, onPressed: () {}),
    );
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  static void snackBarErrorMsgWithPosition(BuildContext context, String text) {
    // Clear any existing snackbars before showing the new one
    ScaffoldMessenger.of(context).clearSnackBars();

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
      // action: SnackBarAction(label: 'Dismiss', textColor: Colors.white, onPressed: () {}),
    );
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }


  static void snackBarErrorMsg(BuildContext context, String text, ErrorType type, {int duration = 2}) {
    Get.closeAllSnackbars();
    var clr = Colors.black;

    if (type == ErrorType.isError) {
      clr = Colors.red;
    } else if (type == ErrorType.isWarning) {
      clr = Colors.orange;
    } else if (type == ErrorType.isSuccess) {
      clr = Colors.green;
    }
    // Clear any existing snackbars before showing the new one
    ScaffoldMessenger.of(context).clearSnackBars();

    final snackBar = SnackBar(
      behavior: SnackBarBehavior.floating,
      content: Html(
       data:  text,
      ),
      elevation: 6.0,
      duration: Duration(seconds: 2),
      backgroundColor: clr,
      // action: SnackBarAction(label: 'Dismissss', textColor: Colors.white, onPressed: () {}),
    );
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  static void showGetXCustomSnackBar({
    required String message,
    Color backgroundColor = Colors.green,
  }) {
    // Close any existing snackbars before showing the new one
    Get.closeAllSnackbars();

    Get.showSnackbar(
      GetSnackBar(
        messageText: Html(
          data: message,
          style: {
            "body": Style(
              color: Colors.white,
              fontSize: FontSize(14.0),
              margin: Margins.zero,
              padding: HtmlPaddings.zero,
            ),
          },
        ),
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
    // Close any existing snackbars before showing the new one
    Get.closeAllSnackbars();

    // printData("Try Catch Error", message.toString());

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

enum ErrorType { isError, isWarning, isSuccess }