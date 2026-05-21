import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:divine_savior_2507/data/providers/dio_client.dart';
import 'package:divine_savior_2507/model/user_profile_response.dart';
import 'package:divine_savior_2507/utils/constants.dart';
import 'package:divine_savior_2507/utils/internet_connection_manager.dart';
import 'package:divine_savior_2507/utils/preference_utils.dart';
import 'package:divine_savior_2507/utils/url.dart';
import 'package:divine_savior_2507/utils/utility.dart';
import 'package:divine_savior_2507/widget/widget/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';

import '../../../new/json_data_controller.dart';
import '../../../utils/network.dart';

class ProfileController extends GetxController {
  var userEmail = 'john.doe@example.com'.obs;
  var userRole = 'Admin'.obs;
  var profileImageValue = ''.obs;
  var fullName = ''.obs;
  var isLoading = false.obs;
  var jsonDataController = Get.put(JsonDataController());

  final InternetConnectionManager internetConnectionManager = Get.find<InternetConnectionManager>();
  var isInternetConnectionChecker = true.obs;

  final userNameController = TextEditingController();
  final fullNameController = TextEditingController();
  final mobileNoController = TextEditingController();
  final emailIdController = TextEditingController();
  final newPasswordController = TextEditingController().obs;
  final confirmPasswordController = TextEditingController().obs;

  var usernameErrorText = ''.obs;
  var fullNameErrorText = ''.obs;
  var mobileNoErrorText = ''.obs;
  var emailIdErrorText = ''.obs;
  var newPasswordErrorText = ''.obs;
  var confirmPasswordErrorText = ''.obs;
  var borderColor = Colors.black.obs;

  var isPasswordChange = false.obs;
  var isNewObscured = true.obs;
  var isConfirmObscured = true.obs;

  var imageURL = '';
  var imageExt = '';
  var isImageUpload = false.obs;

  @override
  void onInit() {
    super.onInit();
    profileImageValue.value = PreferenceUtils.getProfileURL();
    print('User Name: ${PreferenceUtils.getLoginUserName()}');
    print('Full Name: ${PreferenceUtils.getLoginFullName()}');
    print('Mobile: ${PreferenceUtils.getLoginMobileNo()}');
    print('Email: ${PreferenceUtils.getLoginEmail()}');
    fetchUserProfileJson();
    someMethod();
  }

  Future<void> someMethod() async {
    var mobileAndEmail = await getMobileAndEmail();
    String mobile = mobileAndEmail['mobile'] ?? '';
    String email = mobileAndEmail['email'] ?? '';

    print('Mobile: $mobile');
    print('Email: $email');
  }

  @override
  void onClose() {
    newPasswordController.value.clear();
    confirmPasswordController.value.clear();
    super.onClose();
  }

  Future<void> fetchUserProfileJson() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = '${directory.path}/api_data';
      final userProfileFilePath = '$folderPath/user_profile.json';

      final file = File(userProfileFilePath);
      if (await file.exists()) {
        final String response = await file.readAsString();
        final data = jsonDecode(response);

        if (data['response'] != null &&
            data['response']['data'] != null &&
            data['response']['data'] is List &&
            data['response']['data'].isNotEmpty) {
          var userProfileResponse = UserProfileResponse.fromJson(data['response']);

          if (userProfileResponse.data.isNotEmpty) {
            var userData = userProfileResponse.data[0];

            print('API Response - Full Name: ${userData.fullName}');
            print('API Response - Username: ${userData.username}');
            print('API Response - Email: ${userData.email}');
            print('API Response - Mobile: ${userData.contactNo}');

            profileImageValue.value = userData.profileImage;
            userNameController.text = userData.username;
            fullNameController.text = userData.fullName;
            mobileNoController.text = userData.contactNo;
            emailIdController.text = userData.email;
            PreferenceUtils.setLoginUserName(userData.username);
            PreferenceUtils.setLoginFullName(userData.fullName);
            PreferenceUtils.setProfileURL(userData.profileImage);
            PreferenceUtils.setLoginEmail(userData.email);
            PreferenceUtils.setLoginMobileNo(userData.contactNo);
            validateField('mobile', PreferenceUtils.getLoginMobileNo());
            validateField('email', PreferenceUtils.getLoginEmail());
            print('Successfully fetched mobile: ${userData.contactNo}');
            print('Successfully fetched email: ${userData.email}');
          }
        } else {
          printE("Invalid user profile data structure");
        }
      } else {
        printE("user_profile.json file not found!");
      }
    } catch (e) {
      printE("Error reading user profile file: $e");
    }
  }

  Future<Map<String, String>> getMobileAndEmail() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = '${directory.path}/api_data';
      final userProfileFilePath = '$folderPath/user_profile.json';

      final file = File(userProfileFilePath);
      if (await file.exists()) {
        final String response = await file.readAsString();
        final data = jsonDecode(response);

        if (data['response'] != null &&
            data['response']['data'] != null &&
            data['response']['data'] is List &&
            data['response']['data'].isNotEmpty) {
          var userProfileResponse = UserProfileResponse.fromJson(data['response']);

          if (userProfileResponse.data.isNotEmpty) {
            var userData = userProfileResponse.data[0];

            return {'mobile': userData.contactNo, 'email': userData.email};
          }
        }
      }

      return {'mobile': '', 'email': ''};
    } catch (e) {
      printE("Error fetching mobile and email: $e");
      return {'mobile': '', 'email': ''};
    }
  }

  Future<UserProfile?> getUserProfile() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = '${directory.path}/api_data';
      final userProfileFilePath = '$folderPath/user_profile.json';

      final file = File(userProfileFilePath);
      if (await file.exists()) {
        final String response = await file.readAsString();
        final data = jsonDecode(response);

        if (data['response'] != null &&
            data['response']['data'] != null &&
            data['response']['data'] is List &&
            data['response']['data'].isNotEmpty) {
          var userProfileResponse = UserProfileResponse.fromJson(data['response']);
          return userProfileResponse.data.isNotEmpty ? userProfileResponse.data[0] : null;
        }
      }
      return null;
    } catch (e) {
      printE("Error fetching user profile: $e");
      return null;
    }
  }

  Future<void> profileImageUpdate() async {
    printE("=====profileImageUpdate======");

    if (imageURL.isEmpty || imageExt.isEmpty) {
      CustomSnackBarHelper.showGetXCustomSnackBar(message: 'No image selected for upload.');
      return;
    }
    Map<String, dynamic> param = {
      'UserID': PreferenceUtils.getLoginUserId(),
      'FullName': fullNameController.text,
      'Username': userNameController.text,
      'Email': emailIdController.text,
      'ContactNo': mobileNoController.text,
      'Password': confirmPasswordController.value.text,
      'UpdatedBy': PreferenceUtils.getLoginUserId(),
      'IsChangePassword': isPasswordChange.value,
      'ProfileImage': imageURL,
      'ImageExt': imageExt,
      'IsUpdateImage': isImageUpload.value,
      'UserAddress': "",
    };
    if (await Network.isConnected()) {
      if (isInternetConnectionChecker.value) {
        try {
          var json = await DioClient().post(profileUpdateURL, param);
          // printE("json---profileUpdateURL");
          // printE(json);

          var response = json;
          if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
            profileImageValue.value = imageURL;
            PreferenceUtils.setProfileURL(profileImageValue.value);
            CustomSnackBarHelper.showGetXCustomSnackBar(
              message: 'Profile image updated successfully!',
              backgroundColor: Colors.green,
            );
          } else {
            CustomSnackBarHelper.showGetXCustomSnackBar(
              message: response['Message'] ?? 'Failed to update profile image.',
            );
            // printE(response['message'] ?? 'Failed to update profile image.');
          }
        } catch (e) {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: 'Error updating profile image: $e');
          // printE("Error updating profile image: $e");
        } finally {
          isImageUpload.value = false;
          imageURL = '';
          imageExt = '';
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } else {
      await _updateProfileOffline(param, false);
    }
  }

  //[  +43 ms] I/flutter (24529): Error updating profile image: Converting object to an encodable object failed: Instance of 'RxBool'
  void updateProfile() async {
    if (isPasswordChange.value) {
      validationWithCheckChangePassword();
    } else {
      validationWithoutCheckChangePassword();
    }
  }

  void handleFullName() {
    String fullName = fullNameController.text.trim();
    if (fullName.isEmpty) {
      fullNameErrorText.value = 'Full Name is required';
    } else {
      fullNameErrorText.value = '';
    }
  }

  // Enhanced Mobile Number Validation
  void handleMobileNo() {
    String mobile = mobileNoController.text.trim();

    if (mobile.isEmpty) {
      mobileNoErrorText.value = 'Mobile number is required';
    } else if (mobile.length != 10) {
      mobileNoErrorText.value = 'Mobile number must be exactly 10 digits';
    } else {
      mobileNoErrorText.value = '';
    }
  }

  // Enhanced Email Validation
  void handleEmailId() {
    String email = emailIdController.text.trim();

    if (email.isEmpty) {
      emailIdErrorText.value = 'Email address is required';
    } else if (!GetUtils.isEmail(email)) {
      emailIdErrorText.value = 'Please enter a valid email address';
    } else if (email.length > 100) {
      emailIdErrorText.value = 'Email address is too long';
    } else {
      emailIdErrorText.value = '';
    }
  }

  // Enhanced Password Validation
  void handleNewPassword() {
    String password = newPasswordController.value.text.trim();

    if (password.isEmpty) {
      newPasswordErrorText.value = 'New password is required';
    } else {
      newPasswordErrorText.value = '';
    }

    if (confirmPasswordController.value.text.isNotEmpty) {
      handleConfirmPassword();
    }
  }

  // Enhanced Confirm Password Validation
  void handleConfirmPassword() {
    String newPassword = newPasswordController.value.text.trim();
    String confirmPassword = confirmPasswordController.value.text.trim();

    if (confirmPassword.isEmpty) {
      confirmPasswordErrorText.value = 'Please confirm your password';
    } else if (confirmPassword != newPassword) {
      confirmPasswordErrorText.value = 'Passwords do not match';
    } else {
      confirmPasswordErrorText.value = '';
    }
  }

  void validateField(String fieldType, String value) {
    switch (fieldType) {
      case 'fullName':
        handleFullName();
        break;
      case 'mobile':
        handleMobileNo();
        break;
      case 'email':
        handleEmailId();
        break;
      case 'newPassword':
        handleNewPassword();
        break;
      case 'confirmPassword':
        handleConfirmPassword();
        break;
    }
  }

  bool get isFormValid {
    return fullNameErrorText.value.isEmpty &&
        mobileNoErrorText.value.isEmpty &&
        emailIdErrorText.value.isEmpty &&
        (!isPasswordChange.value ||
            (newPasswordErrorText.value.isEmpty && confirmPasswordErrorText.value.isEmpty));
  }

  // Enhanced validation for form submission
  bool validateAllFields() {
    handleFullName();
    handleMobileNo();
    handleEmailId();

    if (isPasswordChange.value) {
      handleNewPassword();
      handleConfirmPassword();
    }

    return isFormValid;
  }

  void validationWithoutCheckChangePassword() async {
    handleFullName();
    handleMobileNo();
    handleEmailId();

    if (fullNameErrorText.isEmpty && mobileNoErrorText.isEmpty && emailIdErrorText.isEmpty) {
      await _callUpdateProfileAPI(includePassword: false);
      newPasswordController.value.clear();
      confirmPasswordController.value.clear();
    } else {
      CustomSnackBarHelper.showGetXCustomSnackBar(
        message: 'Please correct the errors in the form.',
      );
    }
  }

  void validationWithCheckChangePassword() async {
    handleFullName();
    handleMobileNo();
    handleEmailId();
    handleNewPassword();
    handleConfirmPassword();

    if (fullNameErrorText.isEmpty &&
        mobileNoErrorText.isEmpty &&
        emailIdErrorText.isEmpty &&
        newPasswordErrorText.isEmpty &&
        confirmPasswordErrorText.isEmpty) {
      await _callUpdateProfileAPI(includePassword: true);
      newPasswordController.value.clear();
      confirmPasswordController.value.clear();
    } else {
      CustomSnackBarHelper.showGetXCustomSnackBar(
        message: 'Please correct the errors in the form.',
      );
    }
  }

  Future<void> _callUpdateProfileAPI({required bool includePassword}) async {
    printE("=====_callUpdateProfileAPI======");

    isLoading.value = true;
    Map<String, dynamic> body = {
      'UserID': PreferenceUtils.getLoginUserId(),
      'FullName': fullNameController.text,
      'ContactNo': mobileNoController.text,
      'Username': userNameController.text,
      'Email': emailIdController.text,
      'Password': confirmPasswordController.value.text,
      'UpdatedBy': PreferenceUtils.getLoginUserId(),
      'IsChangePassword': isPasswordChange.value,
      'ProfileImage': imageURL,
      'ImageExt': imageExt,
      'IsUpdateImage': isImageUpload.value,
      'UserAddress': "",
    };

    if (includePassword) {
      body['NewPassword'] = newPasswordController.value.text.trim();
      body['ConfirmPassword'] = confirmPasswordController.value.text.trim();
    }

    try {
      // Check if we're online or offline
      if (await Network.isConnected()) {
        // Online - make API call
        await _updateProfileOnline(body, includePassword);
      } else {
        // Offline - store for later sync
        await _updateProfileOffline(body, includePassword);
      }
    } catch (e) {
      CustomSnackBarHelper.showGetXCustomSnackBar(
        message: 'Error updating profile: $e',
        backgroundColor: Colors.red,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void toggleNewPasswordVisibility() {
    isNewObscured.value = !isNewObscured.value;
  }

  void toggleConfirmPasswordVisibility() {
    isConfirmObscured.value = !isConfirmObscured.value;
  }

  Future<void> _updateProfileOnline(Map<String, dynamic> body, bool includePassword) async {
    try {
      printE("=====Online Profile Update======");
      printE(profileUpdateURL);
      printE(body.toString());

      var json = await DioClient().post(profileUpdateURL, body);
      printE("=====profileUpdateURL Response======");
      printE(json);

      var response = json;
      if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
        // Update local preferences immediately
        await _updateLocalPreferences();

        CustomSnackBarHelper.showGetXCustomSnackBar(
          message: response['Message'] ?? 'Profile updated successfully!',
          backgroundColor: Colors.green,
        );

        if (includePassword) {
          isPasswordChange.value = false;
          newPasswordController.value.clear();
          confirmPasswordController.value.clear();
        }

        // Also update the local JSON file if it exists
        await _updateLocalProfileJson();
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(
          message: response['Message'] ?? 'Failed to update profile.',
          backgroundColor: Colors.red,
        );
      }
    } catch (e) {
      // If online update fails, fall back to offline mode
      log("Online update failed, falling back to offline: $e");
      await _updateProfileOffline(body, includePassword);
    }
  }

  Future<void> _updateProfileOffline(Map<String, dynamic> body, bool includePassword) async {
    try {
      printE("=====Offline Profile Update======");

      // Store the profile update for later sync
      final success = await jsonDataController.insertProfileUpdateToJson(body);

      if (success) {
        await _updateLocalPreferences();

        if (await Network.isConnected()) {
          CustomSnackBarHelper.showGetXCustomSnackBar(
            message: 'Profile updated successfully.',
            backgroundColor: Colors.green,
          );
        } else {
          CustomSnackBarHelper.showGetXCustomSnackBar(
            message: 'Profile updated offline. Changes will sync when online.',
            backgroundColor: Colors.orange,
          );
        }

        if (includePassword) {
          isPasswordChange.value = false;
          newPasswordController.value.clear();
          confirmPasswordController.value.clear();
        }

        // Update the local JSON file
        await _updateLocalProfileJson();
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(
          message: 'Failed to save profile changes offline.',
          backgroundColor: Colors.red,
        );
      }
    } catch (e) {
      log("Error in offline profile update: $e");
      CustomSnackBarHelper.showGetXCustomSnackBar(
        message: 'Error saving profile changes: $e',
        backgroundColor: Colors.red,
      );
    }
  }

  Future<void> _updateLocalProfileJson() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = '${directory.path}/api_data';
      final userProfileFilePath = '$folderPath/user_profile.json';

      final file = File(userProfileFilePath);
      if (await file.exists()) {
        final String response = await file.readAsString();
        final data = jsonDecode(response);

        if (data['response'] != null &&
            data['response']['data'] != null &&
            data['response']['data'] is List &&
            data['response']['data'].isNotEmpty) {
          // Update the first user profile in the JSON
          var userData = data['response']['data'][0];

          userData['FullName'] = fullNameController.text.trim();
          userData['ContactNo'] = mobileNoController.text.trim();
          userData['Email'] = emailIdController.text.trim();
          userData['Username'] = userNameController.text.trim();

          if (imageURL.isNotEmpty) {
            userData['ProfileImage'] = imageURL;
          }

          // Save the updated JSON back to file
          await file.writeAsString(const JsonEncoder.withIndent('  ').convert(data));

          log("Local profile JSON updated successfully");
        }
      }
    } catch (e) {
      log("Error updating local profile JSON: $e");
    }
  }

  // Add this method to check for pending profile updates
  Future<bool> hasPendingProfileUpdates() async {
    try {
      final stats = await jsonDataController.getPendingProfileUpdateStats();
      return (stats['profiles']?['pending'] ?? 0) > 0;
    } catch (e) {
      log("Error checking pending profile updates: $e");
      return false;
    }
  }

  // Add this method to get profile sync status
  Future<Map<String, dynamic>> getProfileSyncStatus() async {
    try {
      return await jsonDataController.getPendingProfileUpdateStats();
    } catch (e) {
      log("Error getting profile sync status: $e");
      return {
        'profiles': {'pending': 0, 'total': 0},
      };
    }
  }

  // Add this method to update local preferences
  Future<void> _updateLocalPreferences() async {
    try {
      PreferenceUtils.setLoginFullName(fullNameController.text.trim());
      PreferenceUtils.setLoginMobileNo(mobileNoController.text.trim());
      PreferenceUtils.setLoginEmail(emailIdController.text.trim());
      PreferenceUtils.setLoginUserName(userNameController.text.trim());

      if (imageURL.isNotEmpty) {
        PreferenceUtils.setProfileURL(imageURL);
        profileImageValue.value = imageURL;
      }

      log("Local preferences updated successfully");
    } catch (e) {
      log("Error updating local preferences: $e");
    }
  }
}
