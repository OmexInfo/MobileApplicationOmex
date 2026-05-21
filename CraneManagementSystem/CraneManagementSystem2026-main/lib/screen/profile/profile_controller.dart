import 'package:fleet_management/widget/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../api/dio_client.dart';
import '../../utils/constants.dart';
import '../../utils/network.dart';
import '../../utils/preference_utils.dart';
import '../../utils/url.dart';

class ProfileController extends GetxController {
  var isLoading = false.obs;

  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController userNameController = TextEditingController();
  final TextEditingController mobileNoController = TextEditingController();
  final TextEditingController emailIdController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController stateController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  bool isPasswordChange = false;

  bool isNewObscured = true;
  bool isConfirmObscured = true;

  Color borderColor = Colors.black;
  String usernameErrorText = '';
  String fullNameErrorText = '';
  String mobileNoErrorText = '';
  String emailIdErrorText = '';
  String newPasswordErrorText = '';
  String confirmPasswordErrorText = '';

  bool validateEmail(String email) {
    // Regular expression pattern for validating email addresses
    // This pattern checks for a basic email format with an '@' symbol and domain.
    // It does not cover all possible valid email formats.
    // You might need to adjust it based on your specific requirements.
    String emailPattern = r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$';
    RegExp regex = RegExp(emailPattern);
    return regex.hasMatch(email);
  }

  bool isImageUpload = false;
  String networkImage = '';
  String imageURL = '';
  String imageExt = '';

  @override
  void onInit() {
    super.onInit();
    fetchUserProfile();
  }

  Future<void> fetchUserProfile() async {
    try {
      isLoading.value = true;

      if (await Network.isConnected()) {
        Map<String, dynamic> param = {
          'UserID': PreferenceUtils.getLoginUserId(),
        };

        var response =
            await DioClient().getQueryParam(getProfileURL, queryParams: param);

        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          var userData = response['data'][0];

          isImageUpload = false;
          fullNameController.text = userData['FullName'];
          userNameController.text = userData['Username'];
          mobileNoController.text = userData['ContactNo'];
          emailIdController.text = userData['Email'];
          networkImage = userData['ProfileImage'];
          PreferenceUtils.setProfileURL(userData['ProfileImage']);

          //newPasswordController.text = userData['Password'];
          //confirmPasswordController.text = userData['Password'];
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

  Future<void> profileUpdate(
    String fullName,
    String userName,
    String email,
    String contactNo,
    String confirmPassword,
    String updateBy,
    bool isChangePassword,
    String imageUrl,
    String imageExt,
    bool isUpdateImage,
  ) async {
    try {
      isLoading.value = true;

      // Check if network is available
      if (await Network.isConnected()) {
        Map<String, dynamic> param = {
          'UserID': PreferenceUtils.getLoginUserId(),
          'FullName': fullName,
          'Username': userName,
          'Email': email,
          'ContactNo': contactNo,
          'Password': confirmPassword,
          'UpdatedBy': updateBy,
          'IsChangePassword': isChangePassword,
          'ProfileImage': imageUrl,
          'ImageExt': imageExt,
          'IsUpdateImage': isUpdateImage,
        };

        var response = await DioClient().post(profileUpdateURL, param);

        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          //Get.offAll(const HomeViewNewScreen());

          CustomSnackBarHelper.showGetXCustomSnackBar(
              message: response['Message'], backgroundColor: Colors.green);

          isPasswordChange = false;
          newPasswordController.text = '';
          confirmPasswordController.text = '';

          fetchUserProfile();

          //Navigator.pop(context);
        } else {
          // Handle error//ADMIN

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
