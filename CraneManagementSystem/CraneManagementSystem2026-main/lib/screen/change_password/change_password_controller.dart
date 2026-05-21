import 'package:fleet_management/screen/home/home_view_new.dart';
import 'package:fleet_management/utils/constants.dart';
import 'package:fleet_management/utils/network.dart';
import 'package:fleet_management/utils/preference_utils.dart';
import 'package:fleet_management/widget/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../api/dio_client.dart';
import '../../utils/url.dart';

class ChangePasswordController extends GetxController {
  var isLoading = false.obs;

  final TextEditingController oldPasswordController = TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  bool isOldObscured = true;
  bool isNewObscured = true;
  bool isConfirmObscured = true;

  Color borderColor = Colors.black;
  String oldPasswordErrorText = '';
  String newPasswordErrorText = '';
  String confirmPasswordErrorText = '';

  Future<void> changePassword(
    String oldPassword,
    String newPassword,
    String confirmPassword,
  ) async {
    try {
      isLoading.value = true;

      // Check if network is available
      if (await Network.isConnected()) {
        Map<String, dynamic> param = {
          'UserID': PreferenceUtils.getLoginUserId(),
          'OldPassword': oldPassword,
          'NewPassword': newPassword,
          'ConfirmPassword': confirmPassword,
        };

        var response = await DioClient().post(changePasswordURL, param);

        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          CustomSnackBarHelper.showGetXCustomSnackBar(
              message: response['Message'], backgroundColor: Colors.green);

          //Navigator.pop(context);
          Get.offAll(() => const HomeViewNewScreen());
        } else {
          // Handle error

          CustomSnackBarHelper.showGetXCustomSnackBar(
              message: response['Message']);
        }
      } else {
        // No network connectivity

        CustomSnackBarHelper.showGetXCustomSnackBar(
            message: Constants.networkMsg);
      }
    } catch (e) {
      // Handle error

      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }
}
