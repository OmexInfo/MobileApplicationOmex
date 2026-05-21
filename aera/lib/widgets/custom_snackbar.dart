import 'package:aera/widgets/custom_border_radius.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SnackbarUtil {
  static void show({
    required String title,
    required String message,
    bool isError = false,
    Color backgroundColor = Colors.black87,
    Color textColor = Colors.white,
    Duration duration = const Duration(seconds: 2),
    SnackPosition position = SnackPosition.BOTTOM,
  }) {
    ScaffoldMessenger.of(Get.context!).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(message, style: TextStyle(color: textColor)),
            ),
          ],
        ),
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.br),
        ),
        margin: const EdgeInsets.all(16),
      ),
    ); // Added closing parenthesis
  }
}
