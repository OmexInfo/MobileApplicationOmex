import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:seabird_cargo_terminals/app/config/color_config.dart';
import 'package:seabird_cargo_terminals/app/modules/login/login_controller.dart';
import 'package:seabird_cargo_terminals/app/modules/splash/controllers/splash_controller.dart';
import 'package:seabird_cargo_terminals/utils/preference_utils.dart';

import '../../../routes/app_routes.dart';

class SplashScreenView extends StatefulWidget {
  const SplashScreenView({super.key});

  @override
  _SplashScreenViewState createState() => _SplashScreenViewState();
}

class _SplashScreenViewState extends State<SplashScreenView> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _animation;
  final SplashController _controller = Get.put(SplashController());

  @override
  void initState() {
    super.initState();

    _animController = AnimationController(
      vsync: this,
      duration: Duration(seconds: 3),
    );

    _animation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeInOut,
    );
    _animController.forward();
    _navigateToHome();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _navigateToHome() {
    // _controller.passwordController
    Future.delayed(Duration(milliseconds: 4500), () {
      if (PreferenceUtils.getIsLogin()) {
        Get.offAllNamed(AppRoutes.home);
      } else {
        Get.offAllNamed(AppRoutes.login);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    FocusScope.of(context).unfocus();

    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        color: ColorConfig.lightPrimaryColor,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ScaleTransition(
                scale: _animation,
                child: FadeTransition(
                  opacity: _animation,
                  child: Image.asset(
                    'assets/images/app_logo.webp',
                    // Adjust the size if needed
                  ).paddingAll(30),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
