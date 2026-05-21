import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:prosis_pro/theme/app_theme.dart';

enum AppSnackBarVariant { info, success, error }

abstract final class AppSnackBar {
  static void show(
    String title, {
    AppSnackBarVariant variant = AppSnackBarVariant.info,
    Duration duration = const Duration(seconds: 4),
  }) {
    final scheme = Get.theme.colorScheme;

    final Color background = switch (variant) {
      AppSnackBarVariant.error => scheme.error,
      AppSnackBarVariant.success => AppTheme.snackSuccessGreen,
      AppSnackBarVariant.info => AppTheme.primaryBlue,
    };

    final Color foreground = switch (variant) {
      AppSnackBarVariant.error => scheme.onError,
      AppSnackBarVariant.success => Colors.white,
      AppSnackBarVariant.info => scheme.onPrimary,
    };

    Get.rawSnackbar(
      title: title,
      message: '', // required by GetX but hidden via titleText
      titleText: Text(
        title,
        style: TextStyle(
          color: foreground,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
      messageText: const SizedBox.shrink(), // hides description completely
      backgroundColor: background,
      borderRadius: 10,
      margin: EdgeInsets.only(
        top: Get.mediaQuery.padding.top + 12,
        left: 16,
        right: 16,
      ),
      snackPosition: SnackPosition.TOP,
      duration: duration,
      isDismissible: true,
      forwardAnimationCurve: Curves.easeOutCubic,
      reverseAnimationCurve: Curves.easeInCubic,
    );
  }
}

extension AppSnackBarContext on BuildContext {
  void showAppSnackBar(
    String title, {
    AppSnackBarVariant variant = AppSnackBarVariant.info,
    Duration duration = const Duration(seconds: 4),
  }) {
    AppSnackBar.show(title, variant: variant, duration: duration);
  }
}
