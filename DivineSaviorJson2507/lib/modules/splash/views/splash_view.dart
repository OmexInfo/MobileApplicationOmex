import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/splash_controller.dart';

class SplashView extends GetView<SplashController> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(SplashController());

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Center(
              child: Image.asset('assets/images/ic_logo.png', width: 250, fit: BoxFit.contain),
            ),
            const CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.red)),
          ],
        ),
      ),
    );
  }
}
