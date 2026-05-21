import 'package:flutter/material.dart';

void snackBarSuccessMsg(BuildContext context, String text) {
  final snackBar = SnackBar(
    behavior: SnackBarBehavior.floating,
    content: Text(
      text,
      style: Theme.of(context).snackBarTheme.contentTextStyle?.copyWith(
            fontWeight: FontWeight.w500,
            fontSize: 12,
          ),
    ),
    elevation: 6.0,
    duration: const Duration(seconds: 2),
    backgroundColor: Colors.green,
  );
  ScaffoldMessenger.of(context).showSnackBar(snackBar);
}

void snackBarErrorMsg(BuildContext context, String text) {
  final snackBar = SnackBar(
    behavior: SnackBarBehavior.floating,
    content: Text(
      text,
      style: Theme.of(context).snackBarTheme.contentTextStyle?.copyWith(
            fontWeight: FontWeight.w500,
            fontSize: 12,
          ),
    ),
    elevation: 6.0,
    duration: const Duration(seconds: 2),
    backgroundColor: Colors.red,
  );
  ScaffoldMessenger.of(context).showSnackBar(snackBar);
}
