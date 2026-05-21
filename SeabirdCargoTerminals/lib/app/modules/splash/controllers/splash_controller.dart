import 'package:get/get.dart';

class SplashController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    _startSplashTimer();
  }

  void _startSplashTimer() {
    Future.delayed(Duration(seconds: 3), () {
      Get.offAllNamed('/home'); // Navigate to Home screen
    });
  }
}
