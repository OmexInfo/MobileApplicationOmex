import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:fleet_management/model/dropdown_model.dart';
import 'package:fleet_management/model/login_model.dart';
import 'package:fleet_management/screen/auth/biometric/biometric_view.dart';
import 'package:fleet_management/services/notification_services.dart';
import 'package:fleet_management/utils/app_utils.dart';
import 'package:fleet_management/utils/constants.dart';
import 'package:fleet_management/utils/network.dart';
import 'package:fleet_management/utils/preference_utils.dart';
import 'package:fleet_management/widget/custom_snackbar.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:local_auth/local_auth.dart';

import '../../../api/dio_client.dart';
import '../../../utils/url.dart';

class LoginController extends GetxController {
  final NotificationServices notificationServices = NotificationServices();

  var isLoading = false.obs;

  var selectedYearStatus = DropdownModel(text: '', value: '').obs;
  var yearList = <DropdownModel>[].obs;

  /// Value passed to [DropdownButtonFormField] — must exist in [yearList] or be null.
  DropdownModel? get selectedYearDropdownValue {
    final selected = selectedYearStatus.value;
    if (selected.value.isEmpty || yearList.isEmpty) {
      return null;
    }
    for (final year in yearList) {
      if (year == selected) {
        return year;
      }
    }
    return null;
  }

  List<DropdownModel> _buildUniqueYearList(List<dynamic> rawData) {
    final seen = <String>{};
    final uniqueYears = <DropdownModel>[];

    for (final data in rawData) {
      final text = data['Text']?.toString() ?? '';
      final value = data['value']?.toString() ?? '';
      if (value.isEmpty || seen.contains(value)) {
        continue;
      }
      seen.add(value);
      uniqueYears.add(DropdownModel(text: text, value: value));
    }

    return uniqueYears;
  }

  void _syncSelectedFinancialYear() {
    if (yearList.isEmpty) {
      selectedYearStatus.value = DropdownModel(text: '', value: '');
      PreferenceUtils.setLoginFinancialYearID('');
      return;
    }

    final preferredText = PreferenceUtils.getLoginFinancialYear();
    final match = yearList.where((year) => year.text == preferredText).firstOrNull;

    selectedYearStatus.value = match ?? yearList.first;
    PreferenceUtils.setLoginFinancialYear(selectedYearStatus.value.text);
    PreferenceUtils.setLoginFinancialYearID(selectedYearStatus.value.value);
  }

  Future<void> fetchFinancialYearData(String financialYearID) async {
    try {
      if (await Network.isConnected()) {
        final Map<String, dynamic> params = {'FinancialYearID': financialYearID};

        final response = await DioClient().getQueryParam(financialURL, queryParams: params);
        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          final List<dynamic> rawData = response['data'];
          yearList.assignAll(_buildUniqueYearList(rawData));

          final financialYearText = getFinancialYear(DateTime.now().year, DateTime.now().month);
          if (PreferenceUtils.getLoginFinancialYear().isEmpty) {
            PreferenceUtils.setLoginFinancialYear(financialYearText);
          }
          _syncSelectedFinancialYear();
        } else {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message']);
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      printData("title", e);
      // CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    }
  }

  Future<void> login(String username, String password, String fcmToken, String deviceID, String termsCondition, String privacyPolicy) async {
    try {
      isLoading(true);

      // Check if network is available
      if (await Network.isConnected()) {
        Map<String, dynamic> param = {
          'UserName': username,
          'Password': password,
          'FCMToken': fcmToken == '' ? "0" : fcmToken,
          'DeviceID': deviceID,
          'IsTermsAndConditionAccept': termsCondition,
          'IsPrivacyPolicyAccept': privacyPolicy,
          'IsWeb': "false",
        };
        printData("res", param);
        printData("loginURL", loginURL);

        var json = await DioClient().post(loginURL, param);
        printData("res", json);
        LoginResponse response = LoginResponse.fromJson(json);
        if (response.statusCode == 200 && response.status == 'OK') {
          var data = response.data;
          PreferenceUtils.setLoginUserId(data.id.toString());
          PreferenceUtils.setAuthToken('Bearer ${data.token}');
          PreferenceUtils.setLoginUserName(data.userName ?? '');
          PreferenceUtils.setLoginFullName(data.fullName ?? '');
          PreferenceUtils.setLoginSiteName(data.mstrSiteName.toString().toUpperCase());
          PreferenceUtils.setLoginSiteId(data.mstrSiteID.toString());
          PreferenceUtils.setIsAdmin(data.isAdmin.toString().toLowerCase());
          PreferenceUtils.setLoginAccess(data.isAccess.toString().toLowerCase());
          PreferenceUtils.setLoginDesignationName(data.roleName ?? '');
          PreferenceUtils.setProfileURL(data.imagePath ?? '');
          PreferenceUtils.setTitleName(data.keyValue ?? 'Crane');
          PreferenceUtils.setEmployeeID(data.employeeID ?? '');
          PreferenceUtils.setCompanyID(data.companyID.toString());
          PreferenceUtils.setIs24HourFormat(data.is24Hour ?? '');
          // PreferenceUtils.setIs24HourFormat("false");

          if (PreferenceUtils.getLoginAccess().toLowerCase() == 'false'.toLowerCase()) {
            CustomSnackBarHelper.showGetXCustomSnackBar(message: 'Access to the selected user is denied.Please contact your administrator.');
          } else if (PreferenceUtils.getLoginSiteName().isEmpty && PreferenceUtils.getLoginSiteId() == '0') {
            CustomSnackBarHelper.showGetXCustomSnackBar(message: 'You are not assigned to any site.Please contact your administrator to allocate a site.');
          } else {
            CustomSnackBarHelper.showGetXCustomSnackBar(message: response.message, backgroundColor: Colors.green);
            Get.off(() => const BiometricViewScreen());
          }
        } else {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response.message);
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      printData("--error--", e);
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    } finally {
      isLoading(false);
    }
  }

  Future<void> getDeviceDetails() async {
    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();

    if (Platform.isAndroid) {
      AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
      if (kDebugMode) {
        print(androidInfo.id);
      }
      PreferenceUtils.setDeviceId(androidInfo.id);
    } else if (Platform.isIOS) {
      IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
      if (kDebugMode) {
        print('ios${iosInfo.identifierForVendor}');
      }
      PreferenceUtils.setDeviceId(iosInfo.identifierForVendor!);
    }
  }

  Future<bool> isBiometricAvailable() async {
    try {
      final localAuth = LocalAuthentication();
      bool isAvailable = await localAuth.canCheckBiometrics;
      return isAvailable;
    } catch (e) {
      return false;
    }
  }

  String getFinancialYear(int year, int month) {
    if (month >= 4) {
      int startYear = year;
      int endYear = year + 1;
      return '${startYear.toString().substring(2)}-${endYear.toString().substring(2)}';
    } else {
      int startYear = year - 1;
      int endYear = year;
      return '${startYear.toString().substring(2)}-${endYear.toString().substring(2)}';
    }
  }
}
