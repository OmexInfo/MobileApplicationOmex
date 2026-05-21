import 'package:divine_savior_2507/modules/product/controllers/home_view_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/app_routes.dart';
import '../../../data/providers/dio_client.dart';
import '../../../utils/network.dart';
import '../../../utils/preference_utils.dart';
import '../../../utils/url.dart';
import '../../../utils/utility.dart';
import '../../../widget/widget/custom_snackbar.dart';
import '../../notification/controllers/notification_controller.dart';
import '../../profile/controllers/profile_controller.dart';

class DashboardController extends GetxController {
  final selectedIndex = 0.obs;
  final ProfileController profileController = Get.put(ProfileController());

  final List<String> titles = [
    'Home',
    PreferenceUtils.getProductCategoryTitleLabel(),
    'Add Doctor',
    'Notifications',
    'Profile',
  ];

  @override
  void onInit() {
    super.onInit();
    Get.put(HomeViewController());
    Get.put(NotificationController());
    Get.put(ProfileController());

    // selectedIndex.listen((index) {
    //   if (index != 4) {
    //     profileController.userNameController.clear();
    //     profileController.fullNameController.clear();
    //     profileController.mobileNoController.clear();
    //     profileController.emailIdController.clear();
    //     profileController.newPasswordController.value.clear();
    //     profileController.confirmPasswordController.value.clear();
    //
    //     profileController.usernameErrorText.value = '';
    //     profileController.fullNameErrorText.value = '';
    //     profileController.mobileNoErrorText.value = '';
    //     profileController.emailIdErrorText.value = '';
    //     profileController.newPasswordErrorText.value = '';
    //     profileController.confirmPasswordErrorText.value = '';
    //   } else {
    //     profileController.fetchUserProfileJson();
    //   }
    // });
  }

  void changeTabIndex(int index) {
    selectedIndex.value = index;
  }

  Future<void> logoutAPICall(String deviceId) async {
    try {
      if (await Network.isConnected()) {
        Map<String, dynamic> param = {"DeviceId": deviceId};

        print("2***********************");
        print(param);
        print("2***********************");
        var response = await DioClient().post(logoutURL, param);

        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          CustomSnackBarHelper.showGetXCustomSnackBar(
            message: response['Message'],
            backgroundColor: Colors.green,
          );
          PreferenceUtils.clearAllPreferences();
          PreferenceUtils.setProfileURL('');
          PreferenceUtils.setIsLogin(false);
          deleteAllDownloadedJson();
          Get.offAllNamed(AppRoutes.login);
        } else {
          handleErrorResponse(response);
        }
      } else {
        showNetworkError();
      }
    } catch (e) {
      // handleException(e);
      printDataE("Error in Logout", e);
    }
  }
}
