import 'package:flutter/material.dart';
import 'package:logger/logger.dart';

void showCustomDialog(
  BuildContext context,
  String title,
  String content,
  String yesBtnTxt,
  String closeBtnTxt,
) {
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

void printError1(String title, Object message) {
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
