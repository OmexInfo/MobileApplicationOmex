import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:omex_admin_exam/core/utils/custom_snackbar.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../routes/admin_route.dart';

class LoginController extends GetxController {
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  final FirebaseAuth auth = FirebaseAuth.instance;

  RxBool isLoading = false.obs;

  static const loggedIn = 'logIn';
  static const user_email = 'userEmail';
  static const fcm_token = 'fcm_token';

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  @override
  void onInit() {
    super.onInit();
    checkLoginStatus();
  }

  Future<void> checkLoginStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool isLoggedIn = prefs.getBool(loggedIn) ?? false;

    if (isLoggedIn) {
      Get.offNamed(AdminAppRoutes.dashboardScreen);
    }
  }

  Future<void> saveLoginState(String userEmail, String? fcmToken) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(loggedIn, true);
    await prefs.setString(user_email, userEmail);
    if (fcmToken != null) {
      await prefs.setString(fcm_token, fcmToken);
    }
  }

  static Future<void> clearLogin() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(loggedIn);
    await prefs.remove(user_email);
    await prefs.remove(fcm_token);
  }

  Future<void> signIn(String email, String password) async {
    isLoading.value = true;
    try {
      UserCredential userCredential = await auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user != null) {
        print("-------------------------------");
        print(userCredential.user);
        print(
          "--------------userCredential.user-----------------${userCredential.user}",
        );
        // String? fcmToken = await FirebaseMessaging.instance.getToken(vapidKey: "BNKgmWWv2aZpKDbQmWt_BhBpav-nzZMUfjZyCOTPNvDamMu7kdmWHOz2kKbWphXB-wZriK9EmtAb7OVwf46KHUg");
        // String? fcmToken = await FirebaseMessaging.instance.getToken();
        String? fcmToken = "";
        if (!kIsWeb) {
          fcmToken = await FirebaseMessaging.instance.getToken();
        }
        // String? fcmToken = await FirebaseMessaging.instance.getToken(vapidKey: "JK9h6_hZWnndDk75DHQuHL0uxVseSvP7YRfpFghMLyo");
        String uid = userCredential.user!.uid;
        print("fcmToken");
        print(fcmToken);
        print("end fcmToken");
        /* if (fcmToken != null) {
          await FirebaseFirestore.instance.collection('admin').doc(uid).update({'fcm_token': fcmToken});
        }*/
        await saveLoginState(email, fcmToken);
        Get.offNamed(AdminAppRoutes.dashboardScreen);
      } else {
        SnackbarUtil.show(
          title: 'Error',
          message: 'Please enter the correct email and password',
          backgroundColor: Colors.redAccent,
        );
      }
    } catch (e) {
      SnackbarUtil.show(
        title: 'Error',
        message: e.toString(),
        backgroundColor: Colors.redAccent,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> onLogin() async {
    if (emailController.text.isEmpty) {
      SnackbarUtil.show(
        title: 'Error',
        message: 'Email field is empty.',
        backgroundColor: Colors.redAccent,
      );
      return;
    }

    // Check if email contains uppercase letters
    if (emailController.text != emailController.text.toLowerCase()) {
      SnackbarUtil.show(
        title: 'Error',
        message: 'Email must be in lowercase letters only.',
        backgroundColor: Colors.redAccent,
      );
      return;
    }

    if (!GetUtils.isEmail(emailController.text)) {
      SnackbarUtil.show(
        title: "Error",
        message: "Please enter a valid email address",
        backgroundColor: Colors.redAccent,
      );
      return;
    }

    if (passwordController.text.isEmpty) {
      SnackbarUtil.show(
        title: "Error",
        message: "Please enter your password.",
        backgroundColor: Colors.redAccent,
      );
      return;
    }

    await signIn(emailController.text, passwordController.text);
  }
}
