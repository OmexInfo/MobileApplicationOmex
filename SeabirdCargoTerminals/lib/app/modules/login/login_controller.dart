import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:seabird_cargo_terminals/app/modules/home/home_view.dart';
import 'package:seabird_cargo_terminals/app/widgets/custom_snackbar.dart';
import 'package:seabird_cargo_terminals/utils/network.dart';

import '../../../utils/app_constants.dart';
import '../../../utils/preference_utils.dart';
import '../../core/network/dio_client.dart';
import '../../core/network/endpoints.dart';
import 'model/login_response_model.dart';

class LoginController extends GetxController {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  var isObscured = true.obs;
  var isLoading = false.obs;
  var isDisable = false.obs;
  var usernameErrorText = ''.obs;
  var passwordErrorText = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _initializeDeviceToken();
  }

  void _initializeDeviceToken() async {
    // String? token = await notificationServices.getDeviceToken();
    // PreferenceUtils.setFCMId(token);
  }

  void toggleObscured() {
    isObscured.value = !isObscured.value;
  }

  Future<void> login() async {
    if (usernameController.text.isEmpty) {
      usernameErrorText.value = 'Please enter username';
      return;
    }
    if (passwordController.text.isEmpty) {
      passwordErrorText.value = 'Please enter password';
      return;
    }

    isLoading.value = true;
    isDisable.value = true;

    try {
      if (await Network.isConnected()) {
        Map<String, dynamic> param = {
          'user_name': usernameController.text,
          'password': passwordController.text,
        };
        print(param);
        var json = await DioClient().post(loginURL, param);
        print("json");
        print(json);
        print("json");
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
          Get.off(() => HomeView());
        } else {
          print("error");
          print(json);
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response.message);
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      print(e);
      Get.snackbar("Error", e.toString(), snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.red);
    } finally {
      isLoading.value = false;
      isDisable.value = false;
    }
  }
}
