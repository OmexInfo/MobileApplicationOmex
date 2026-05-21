import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/app_constants.dart';
import '../../../utils/network.dart';
import '../../../utils/preference_utils.dart';
import '../../core/network/dio_client.dart';
import '../../core/network/endpoints.dart';
import '../../widgets/custom_snackbar.dart';
import '../home/home_view.dart';
import 'model/login_response_model.dart';

class LoginController extends GetxController {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController captchaController = TextEditingController();

  var isObscured = true.obs;
  var isLoading = false.obs;
  var isDisable = false.obs;
  var usernameErrorText = ''.obs;
  var passwordErrorText = ''.obs;
  var captchaErrorText = ''.obs;
  var captchaText = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _initializeDeviceToken();
    generateCaptcha();
  }

  @override
  void onClose() {
    usernameController.dispose();
    passwordController.dispose();
    captchaController.dispose();
    super.onClose();
  }

  void _initializeDeviceToken() async {
    // String? token = await notificationServices.getDeviceToken();
    // PreferenceUtils.setFCMId(token);
  }

  void toggleObscured() {
    isObscured.value = !isObscured.value;
  }

  void generateCaptcha() {
    const String chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
    final Random random = Random();
    String result = '';

    for (int i = 0; i < 6; i++) {
      result += chars[random.nextInt(chars.length)];
    }

    captchaText.value = result;
    captchaController.clear();
    captchaErrorText.value = '';
  }

  bool _validateCaptcha() {
    String input = captchaController.text.trim();
    String actual = captchaText.value.trim();

    if (input.isEmpty) {
      captchaErrorText.value = 'Please enter captcha';
      return false;
    }

    if (input != actual) {
      captchaErrorText.value = 'Invalid captcha. Please try again.';
      CustomSnackBarHelper.showGetXCustomSnackBar(message: "Invalid captcha. Please try again");

      generateCaptcha();
      return false;
    }
    print("Entered: $input");
    print("Actual: $actual");

    captchaErrorText.value = '';
    return true;
  }

  Future<void> login() async {
    usernameErrorText.value = '';
    passwordErrorText.value = '';
    captchaErrorText.value = '';

    if (usernameController.text.isEmpty) {
      usernameErrorText.value = 'Please enter username';
      return;
    }

    if (passwordController.text.isEmpty) {
      passwordErrorText.value = 'Please enter password';
      return;
    }

    if (!_validateCaptcha()) {
      return;
    }

    isLoading.value = true;
    isDisable.value = true;

    try {
      if (await Network.isConnected()) {
        Map<String, dynamic> param = {
          'user_name': usernameController.text,
          'password': passwordController.text,
          'captcha': captchaController.text,
        };

        var json = await DioClient().post(loginURL, param);
        var response = LoginResponseModel.fromJson(json);

        if (response.statusCode == 200 && response.status == 'OK') {
          var data = response.data!;

          PreferenceUtils.setAuthToken('Bearer ${data.token}');
          PreferenceUtils.setLoginUserId(data.customerID.toString());
          PreferenceUtils.setLoginUserType(data.customerType.toString());
          PreferenceUtils.setLoginFullName(data.fullName.toString());
          PreferenceUtils.setLoginUserName(data.userName.toString());
          PreferenceUtils.setLoginUserProfilePath(data.customerType.toString());
          PreferenceUtils.setLoginIsSearchFromWeb(data.isSearchFromWeb);

          PreferenceUtils.setIsLogin(true);

          _clearFormData();

          Get.off(() => HomeView());
        } else {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response.message);
          generateCaptcha();
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      Get.snackbar(
        "Error",
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      generateCaptcha();
    } finally {
      isLoading.value = false;
      isDisable.value = false;
    }
  }

  void _clearFormData() {
    usernameController.clear();
    passwordController.clear();
    captchaController.clear();
    usernameErrorText.value = '';
    passwordErrorText.value = '';
    captchaErrorText.value = '';
  }
}
