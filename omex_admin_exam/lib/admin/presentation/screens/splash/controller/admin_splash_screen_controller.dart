import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Assuming these are your route and controller paths. Adjust if necessary.
import '../../../../routes/admin_route.dart';
import '../../Login/controller/login_controller.dart';

class SplashController extends GetxController with GetTickerProviderStateMixin {

  Timer? timer;
  late AnimationController logoController;
  late AnimationController questionsController;
  late AnimationController pulsController;
  late AnimationController floatingController;

  late Animation<double> logoScaleAnimation;
  late Animation<double> logoFadeAnimation;
  late Animation<Offset> questionSlideAnimation;
  late Animation<double> questionFadeAnimation;
  late Animation<double> pulsAnimation;


  void initializeAnimations() {
    logoController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    questionsController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    pulsController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    floatingController = AnimationController(duration: const Duration(seconds: 3), vsync: this);

    logoScaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: logoController, curve: Curves.elasticOut));

    logoFadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: logoController, curve: Curves.easeIn));

    questionSlideAnimation = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: questionsController, curve: Curves.bounceOut));

    questionFadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: questionsController, curve: Curves.easeInOut));

    pulsAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(parent: pulsController, curve: Curves.easeInOut));

    logoController.forward();

    Timer(const Duration(milliseconds: 800), () {
      questionsController.forward();
    });

    Timer(const Duration(milliseconds: 1500), () {
      pulsController.repeat(reverse: true);
      floatingController.repeat();
    });
  }

  Future<void> initializeApp() async {
    final prefs = await SharedPreferences.getInstance();
    final bool isLoggedIn = prefs.getBool(LoginController.loggedIn) ?? false;

    timer = Timer(const Duration(seconds: 3), () {
      Get.toNamed(isLoggedIn ? AdminAppRoutes.dashboardScreen : AdminAppRoutes.loginScreen);
    });
  }

  @override
  void onInit() {
    super.onInit();
    initializeAnimations();
    initializeApp();
  }

  @override
  void onClose() {
    timer?.cancel();
    logoController.dispose();
    questionsController.dispose();
    pulsController.dispose();
    floatingController.dispose();
    super.onClose();
  }
}
