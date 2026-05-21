import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:divine_savior_2507/data/providers/dio_client.dart';
import 'package:divine_savior_2507/model/login_response.dart';
import 'package:divine_savior_2507/utils/constants.dart';
import 'package:divine_savior_2507/utils/network.dart';
import 'package:divine_savior_2507/utils/preference_utils.dart';
import 'package:divine_savior_2507/utils/url.dart';
import 'package:divine_savior_2507/utils/utility.dart';
import 'package:divine_savior_2507/widget/widget/custom_snackbar.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../app/app_routes.dart';
import '../../../data/repositories/user_repository.dart';
import '../../../services/notification_services.dart';
import '../../product/controllers/home_view_controller.dart';

class LoginController extends GetxController {
  final UserRepository userRepository;

  LoginController({required this.userRepository});

  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  var isLoading = false.obs;
  var message = ''.obs;

  var currentUser = Rx<LoginData?>(null);
  var isObscured = true.obs;

  final NotificationServices notificationServices = NotificationServices();

  Future<void> requestNotificationPermission1() async {
    notificationServices.getToken();
    FirebaseMessaging messaging = FirebaseMessaging.instance;
    messaging.setForegroundNotificationPresentationOptions(alert: true, badge: true, sound: true);
    NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      if (kDebugMode) {
        print("✅ User allowed push notifications");
      }
    } else {
      if (kDebugMode) {
        print("❌ User denied push notifications");
      }
    }
  }

  void printDeviceId() async {
    String? deviceId = await getDeviceId();
    printE(deviceId);
    PreferenceUtils.setDeviceId(deviceId!);
  }

  Future<String?> getDeviceId() async {
    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();

    if (Platform.isAndroid) {
      AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
      return androidInfo.id; // Unique Android device ID
    } else if (Platform.isIOS) {
      IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
      return iosInfo.identifierForVendor; // Unique iOS device ID
    }
    return null;
  }

  Future<void> login2() async {
    try {
      isLoading(true);
      var fcmToken = PreferenceUtils.getFCMId();

      if (await Network.isConnected()) {
        if (fcmToken.isEmpty) {
          fcmToken = "fcm token not get yet";
        }

        Map<String, dynamic> param = {
          'UserName': usernameController.text.trim(),
          'Password': passwordController.text.trim(),
          'FCMToken': fcmToken,
          'DeviceID': PreferenceUtils.getDeviceId(),
          'IsTermsAndConditionAccept': 'true',
          'IsPrivacyPolicyAccept': 'true',
        };
        var json = await DioClient().post(loginURL, param);
        LoginResponse response = LoginResponse.fromJson(json);

        if (response.statusCode == 200 && response.status == 'OK') {
          var userData = response.data;
          int userId = userData.id;
          PreferenceUtils.setLoginUserId(userId.toString());
          PreferenceUtils.setAuthToken('Bearer ${userData.token}');
          PreferenceUtils.setLoginUserName(userData.userName);
          PreferenceUtils.setLoginFullName(userData.fullName);
          PreferenceUtils.setProfileURL(userData.imagePath);
          PreferenceUtils.setByDefaultCategoryName(userData.category);
          PreferenceUtils.setIsLogin(true);
          PreferenceUtils.setIsLoginFirstTime(true);

          if (PreferenceUtils.getByDefaultCategoryName().isEmpty) {
            CustomSnackBarHelper.showGetXCustomSnackBar(
              message: "You are not assigned to any category.",
            );
            return;
          }
          Get.offAllNamed(AppRoutes.dashboard);
        } else {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response.message);
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      CustomSnackBarHelper.showGetXCustomSnackBar(
        message: e
            .toString()
            .replaceAll('Instance of ', '')
            .replaceAll('"', '')
            .replaceAll("'", ''),
      );
    } finally {
      isLoading(false);
    }
  }
}
