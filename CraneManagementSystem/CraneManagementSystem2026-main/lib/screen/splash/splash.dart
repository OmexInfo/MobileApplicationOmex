import 'dart:async';

import 'package:fleet_management/component/color_config.dart';
import 'package:fleet_management/screen/auth/biometric/biometric_view.dart';
import 'package:fleet_management/screen/auth/login/login_view_new.dart';
import 'package:fleet_management/screen/home/home_view_new.dart';
import 'package:fleet_management/utils/preference_utils.dart';
import 'package:fleet_management/utils/url.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SplashViewScreen extends StatefulWidget {
  const SplashViewScreen({super.key});

  @override
  State<SplashViewScreen> createState() => _SplashViewScreenState();
}

class _SplashViewScreenState extends State<SplashViewScreen> {
  Timer? timer;

  @override
  void initState() {
    super.initState();
    timer = Timer(const Duration(seconds: 1), () {
      if (mounted) {
        if (PreferenceUtils.getIsLogin()) {
          if (PreferenceUtils.getIsBiometricEnable() &&
              !baseURL.contains("30")) {
            Get.offAll(() => const BiometricViewScreen());
          } else {
            Get.offAll(() => const HomeViewNewScreen());
          }

          //Get.offAll(const HomeViewNewScreen());
        } else {
          Get.offAll(() => const LoginViewNewScreen());
        }
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    //SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    //  statusBarColor: Colors.white, // Change this to your desired color
    //  statusBarIconBrightness: Brightness.light, // Optional
    //));

    /*return Scaffold(
      body: Container(
        color: Colors.amber.shade400,
        child: Center(
          child: Transform(
            alignment: Alignment.center,
            transform: Matrix4.rotationY(false ? 0 : 3.14),
            child: Image.asset(
              'assets/images/ic_app_logo.gif',
              height: 100,
              width: 100,
              fit: BoxFit.contain,
            ),
          ),
        ),
        //child: FlutterLogo(size: MediaQuery.of(context).size.height),
      ),
    );*/

    return Scaffold(
      backgroundColor: ColorConfig.lightPrimaryColor,
      body: Center(
        child: Hero(
          tag: 'logo', // Unique tag for the logo
          child: Image.asset(
            'assets/images/ic_app_login_logo.png',
            //height: 500,
            width: 300,
            fit: BoxFit.contain,
          ),

          //child : SvgPicture.asset(
          //  'assets/images/ic_fms_splash_logo.svg',
          //  fit: BoxFit.contain,
          //)
        ),
      ),
    );
  }
}
