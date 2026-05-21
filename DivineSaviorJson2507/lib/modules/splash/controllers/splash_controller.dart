import 'dart:async';

import 'package:get/get.dart';
import '../../../app/app_routes.dart';
import '../../../utils/preference_utils.dart';

class SplashController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    _navigateToNextScreen();
  }

  void _navigateToNextScreen() async {
    await Future.delayed(const Duration(milliseconds: 2500));

    final isLoggedIn = PreferenceUtils.getIsLogin();

    if (isLoggedIn) {
      Get.offAllNamed(AppRoutes.dashboard);
    } else {
      Get.offAllNamed(AppRoutes.login);
    }
  }
}
