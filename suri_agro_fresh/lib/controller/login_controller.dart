import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:suri_agro_fresh/model/login_request.dart';
import 'package:suri_agro_fresh/model/login_response.dart';
import 'package:suri_agro_fresh/model/unit_list_response.dart';
import 'package:suri_agro_fresh/services/api_service.dart';
import 'package:suri_agro_fresh/utils/custom_snackbar.dart';
import 'package:suri_agro_fresh/utils/preference_utils.dart';

import '../services/notification_services.dart';
import '../utils/utils.dart';

class LoginController extends GetxController {
  final isLoading = false.obs;
  final errorMessage = RxString('');
  final userName = RxString('');
  final userData = Rxn<LoginData>();
  final selectedUnitName = 'R-Rai'.obs;
  final selectedUnitCode = ''.obs;
  final unitList = <UnitData>[].obs;
  final isLoadingUnits = false.obs;
  final obscurePassword = true.obs;
  final acceptedPrivacyPolicy = false.obs;
  final acceptedTermsConditions = false.obs;

  bool get isLoggedIn => PreferenceUtils.getAuthToken() != '';
  String fcmToken1 = '';
  final NotificationServices notificationServices = NotificationServices();

  void selectUnit(UnitData unit) {
    PreferenceUtils.setUnitCode(unit.unitCode);
    PreferenceUtils.setUnitName(unit.unitName);
    PreferenceUtils.setUnitId(unit.unitId);
    selectedUnitName.value = unit.unitName;
  }

  @override
  Future<void> onInit() async {
    super.onInit();
    fetchUnitNames();
    requestNotificationPermission1();
    await Utils().getDeviceId().then((onValue) {
      PreferenceUtils.setDeviceId(onValue!);
    });
  }

  Future<void> requestNotificationPermission1() async {
    notificationServices.getToken();
    FirebaseMessaging messaging = FirebaseMessaging.instance;
    messaging.setForegroundNotificationPresentationOptions(alert: true, badge: true, sound: true);
    NotificationSettings settings = await messaging.requestPermission(alert: true, badge: true, sound: true);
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

  void clearError() {
    errorMessage.value = '';
  }

  Future<bool> login({
    required String username,
    required String password,
    String unitCode = '',
    required String fcmToken,
    required String deviceId,
    required String isTermsAndConditionAccept1,
    required String isPrivacyPolicyAccept1,
    required String isWeb1,
  }) async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      var response = await ApiService.getLogin(
        LoginRequest(
          userName: username,
          password: password,
          unitCode: selectedUnitCode.value,
          fcmToken: fcmToken.isNotEmpty ? fcmToken : fcmToken1,
          deviceId: deviceId,
          isTermsAndConditionAccept: isTermsAndConditionAccept1,
          isPrivacyPolicyAccept: isPrivacyPolicyAccept1,
          isWeb: isWeb1,
        ),
      );
      if (response != null && response.statusCode == 200) {
        userData.value = response.data;
        await _saveUserCredentials();
        isLoadingUnits.value = false;
        return true;
      } else {
        print(response!.message);
        CustomSnackBarHelper.showGetXCustomSnackBarCatch(message: response.message.toString());
        isLoadingUnits.value = false;
        return false;
      }
    } catch (e) {
      // printInfo(username,e);
      printInfo("Error ", e.toString());
      CustomSnackBarHelper.showGetXCustomSnackBarCatch(message: e.toString());
      errorMessage.value = 'An unexpected error occurred: ${e.toString()}';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _saveUserCredentials() async {
    print(userData.value!.toJson());
    PreferenceUtils.setLoginUserName(userData.value!.userName.toString());
    PreferenceUtils.setAuthToken(userData.value!.token.toString());
    PreferenceUtils.setUnitId(userData.value!.unitId.toString());
    PreferenceUtils.setUnitCode(selectedUnitCode.value.toString());
    PreferenceUtils.setLoginUserId(userData.value!.userId.toString());
    PreferenceUtils.setGroupId(userData.value!.userGroupId.toString());
    PreferenceUtils.setGroupName(userData.value!.groupName.toString());
    PreferenceUtils.setIsAdmin(userData.value!.isAdmin);
  }

  Future<void> fetchUnitNames() async {
    isLoadingUnits.value = true;
    try {
      final response = await ApiService.getUnitName();
      if (response != null && response.data.isNotEmpty) {
        unitList.assignAll(response.data as List<UnitData>);

        if (unitList.isNotEmpty && !unitList.any((unit) => unit.unitCode == selectedUnitName.value)) {
          selectedUnitName.value = unitList.first.unitName;
          selectedUnitCode.value = unitList.first.unitCode;
          PreferenceUtils.setUnitName(selectedUnitName.value);
        }
      }
    } catch (e) {
      print("Error in fetchUnitNames: $e");
    } finally {
      isLoadingUnits.value = false;
    }
  }
}
