import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'constants.dart';

class PreferenceUtils {
  static SharedPreferences? _prefsInstance;

  static Future<SharedPreferences> init() async {
    _prefsInstance ??= await SharedPreferences.getInstance();
    return _prefsInstance!;
  }

  static Future<void> clearAllPreferences() async {
    await _prefsInstance?.clear();
  }

  static bool getIsTheme() {
    return _prefsInstance?.getBool(Constants.isTheme) ?? false;
  }

  static Future<bool> setIsTheme(bool isTheme) {
    _checkInitialized();
    return _prefsInstance!.setBool(Constants.isTheme, isTheme);
  }

  static bool getIsLogin() {
    return _prefsInstance?.getBool(Constants.isLogin) ?? false;
  }

  static Future<bool> setIsLogin(bool isLogin) {
    _checkInitialized();
    return _prefsInstance!.setBool(Constants.isLogin, isLogin);
  }

  static bool getIsLoginFirstTime() {
    return _prefsInstance?.getBool(Constants.isLoginFirstTime) ?? false;
  }

  static Future<bool> setIsLoginFirstTime(bool isLoginFirstTime) {
    _checkInitialized();
    return _prefsInstance!.setBool(Constants.isLoginFirstTime, isLoginFirstTime);
  }

  static bool getIsBiometricEnable() {
    return _prefsInstance?.getBool(Constants.isBiometricEnable) ?? false;
  }

  static Future<bool> setIsBiometricEnable(bool isBiometricEnable) {
    _checkInitialized();
    return _prefsInstance!.setBool(Constants.isBiometricEnable, isBiometricEnable);
  }

  static String getFCMId() {
    return _prefsInstance?.getString(Constants.fcmId) ?? '';
  }

  static Future<bool> setFCMId(String fcmId) {
    _checkInitialized();
    return _prefsInstance!.setString(Constants.fcmId, fcmId);
  }

  static String getMacAddress() {
    return _prefsInstance?.getString(Constants.macAddress) ?? '';
  }

  static Future<bool> setMacAddress(String macAddress) {
    _checkInitialized();
    return _prefsInstance!.setString(Constants.macAddress, macAddress);
  }

  static String getDeviceId() {
    return _prefsInstance?.getString(Constants.iemiNo) ?? '';
  }

  static Future<bool> setDeviceId(String iemiNo) {
    _checkInitialized();
    return _prefsInstance!.setString(Constants.iemiNo, iemiNo);
  }

  static String getLoginUserId() {
    _checkInitialized();
    return _prefsInstance?.getString(Constants.userId) ?? '';
  }

  static Future<bool> setLoginUserId(String userId) {
    _checkInitialized();
    return _prefsInstance!.setString(Constants.userId, userId);
  }

  static String getProfileURL() {
    _checkInitialized();
    return _prefsInstance?.getString(Constants.profileURL) ?? '';
  }

  static Future<bool> setProfileURL(String userId) {
    _checkInitialized();
    return _prefsInstance!.setString(Constants.profileURL, userId);
  }

  static String getAuthToken() {
    _checkInitialized();
    return _prefsInstance?.getString(Constants.token) ?? '';
  }

  static Future<bool> setAuthToken(String token) {
    _checkInitialized();
    return _prefsInstance!.setString(Constants.token, token);
  }

  static String getLoginEmail() {
    _checkInitialized();
    return _prefsInstance?.getString(Constants.loginEmail) ?? '';
  }

  static Future<bool> setLoginEmail(String loginEmail) {
    _checkInitialized();
    return _prefsInstance!.setString(Constants.loginEmail, loginEmail);
  }

  static String getLoginPassword() {
    _checkInitialized();
    return _prefsInstance?.getString(Constants.loginPassword) ?? '';
  }

  static Future<bool> setLoginPassword(String loginPassword) {
    _checkInitialized();
    return _prefsInstance!.setString(Constants.loginPassword, loginPassword);
  }

  static String getIsAdmin() {
    return _prefsInstance?.getString(Constants.isAdmin) ?? '';
  }

  static Future<bool> setIsAdmin(String isAdmin) {
    _checkInitialized();
    return _prefsInstance!.setString(Constants.isAdmin, isAdmin);
  }

  static String getLoginUserName() {
    return _prefsInstance?.getString(Constants.userName) ?? '';
  }

  static Future<bool> setLoginUserName(String userName) {
    _checkInitialized();
    return _prefsInstance!.setString(Constants.userName, userName);
  }

  static String getLoginFullName() {
    return _prefsInstance?.getString(Constants.fullName) ?? '';
  }

  static Future<bool> setLoginFullName(String fullName) {
    _checkInitialized();
    return _prefsInstance!.setString(Constants.fullName, fullName);
  }

  static String getLoginMobileNo() {
    return _prefsInstance?.getString(Constants.mobileNo) ?? '';
  }

  static Future<bool> setLoginMobileNo(String mobileNo) {
    _checkInitialized();
    return _prefsInstance!.setString(Constants.mobileNo, mobileNo);
  }

  static String getLoginSiteId() {
    return _prefsInstance?.getString(Constants.loginSiteId) ?? '';
  }

  static Future<bool> setLoginSiteId(String siteId) {
    _checkInitialized();
    return _prefsInstance!.setString(Constants.loginSiteId, siteId);
  }

  static String getLoginSiteName() {
    return _prefsInstance?.getString(Constants.loginSiteName) ?? '';
  }

  static Future<bool> setLoginSiteName(String siteId) {
    _checkInitialized();
    return _prefsInstance!.setString(Constants.loginSiteName, siteId);
  }

  static String getLoginAccess() {
    return _prefsInstance?.getString(Constants.loginAccess) ?? '';
  }

  static Future<bool> setLoginAccess(String loginAccess) {
    _checkInitialized();
    return _prefsInstance!.setString(Constants.loginAccess, loginAccess);
  }

  static String getLoginDesignationName() {
    return _prefsInstance?.getString(Constants.loginDesignationName) ?? '';
  }

  static Future<bool> setLoginDesignationName(String designationName) {
    _checkInitialized();
    return _prefsInstance!.setString(Constants.loginDesignationName, designationName);
  }

  static String getSystemLangCode() {
    return _prefsInstance?.getString(Constants.systemLangCode) ??
        WidgetsBinding.instance.platformDispatcher.locale.languageCode;
  }

  static Future<bool> setSystemLangCode(String systemLangCode) {
    _checkInitialized();
    return _prefsInstance!.setString(Constants.systemLangCode, systemLangCode);
  }

  static String getSystemCountryCode() {
    return _prefsInstance?.getString(Constants.systemCountryCode) ??
        WidgetsBinding.instance.platformDispatcher.locale.countryCode!;
  }

  static Future<bool> setSystemCountryCode(String systemCountryCode) {
    _checkInitialized();
    return _prefsInstance!.setString(Constants.systemCountryCode, systemCountryCode);
  }

  static void _checkInitialized() {
    assert(_prefsInstance != null, 'SharedPreferences not initialized');
  }

  static String getLanguageCode() {
    return _prefsInstance?.getString(Constants.languageCode) ?? 'zh';
  }

  static Future<bool> setLanguageCode(String langCode) {
    ArgumentError.checkNotNull(langCode, Constants.languageCode);
    return _prefsInstance!.setString(Constants.languageCode, langCode);
  }

  static String getTermsCondition() {
    return _prefsInstance?.getString(Constants.termsCondition) ?? '';
  }

  static Future<bool> setTermsCondition(String termsCondition) {
    _checkInitialized();
    return _prefsInstance!.setString(Constants.termsCondition, termsCondition);
  }

  static String getPrivacyPolicy() {
    return _prefsInstance?.getString(Constants.privacyPolicy) ?? '';
  }

  static Future<bool> setPrivacyPolicy(String privacyPolicy) {
    _checkInitialized();
    return _prefsInstance!.setString(Constants.privacyPolicy, privacyPolicy);
  }

  static List<String>? getChecklistItems() {
    return _prefsInstance?.getStringList(Constants.checklistItems);
  }

  static Future<void> setChecklistItems(List<String> items) {
    _checkInitialized();
    return _prefsInstance!.setStringList(Constants.checklistItems, items);
  }

  static Future<void> clearChecklistItems() {
    return _prefsInstance!.remove(Constants.checklistItems);
  }

  static String getQueryMachineID() {
    return _prefsInstance?.getString(Constants.queryMachineID) ?? '';
  }

  static Future<bool> setQueryMachineID(String queryMachineID) {
    _checkInitialized();
    return _prefsInstance!.setString(Constants.queryMachineID, queryMachineID);
  }

  static String getTitleName() {
    return _prefsInstance?.getString(Constants.titleName) ?? 'Crane';
  }

  static Future<bool> setTitleName(String titleName) {
    _checkInitialized();
    return _prefsInstance!.setString(Constants.titleName, titleName);
  }

  static String getByDefaultCategoryName() {
    return _prefsInstance?.getString(Constants.byDefaultCategory) ?? 'ALL';
  }

  static Future<bool> setByDefaultCategoryName(String byDefaultCategory) {
    _checkInitialized();
    return _prefsInstance!.setString(Constants.byDefaultCategory, byDefaultCategory);
  }

  static String getProductTitleLabel() {
    return _prefsInstance?.getString(Constants.productTitleLabel) ?? 'All Doctor';
  }

  static Future<bool> setProductTitleLabel(String bottomIndex) {
    _checkInitialized();
    return _prefsInstance!.setString(Constants.productTitleLabel, bottomIndex);
  }

  static String getDoctorNameLabel() {
    return _prefsInstance?.getString(Constants.productNameLabel) ?? 'Doct. Name';
  }

  static String getAddressNameLabel() {
    return _prefsInstance?.getString(Constants.addressNameLabel) ?? 'Address name';
  }

  static Future<bool> setProductNameLabel(String bottomIndex) {
    _checkInitialized();
    return _prefsInstance!.setString(Constants.productNameLabel, bottomIndex);
  }

  static String getProductCategoryTitleLabel() {
    return _prefsInstance?.getString(Constants.productCategoryTitleLabel) ?? 'Category';
  }

  static Future<bool> setProductCategoryTitleLabel(String bottomIndex) {
    _checkInitialized();
    return _prefsInstance!.setString(Constants.productCategoryTitleLabel, bottomIndex);
  }

  static String getAddUserLabel() {
    return _prefsInstance?.getString(Constants.addUserLabel) ?? 'Add';
  }

  static Future<bool> setAddUserLabel(String addUserLabel) {
    _checkInitialized();
    return _prefsInstance!.setString(Constants.addUserLabel, addUserLabel);
  }

  static String getUpdateUserLabel() {
    return _prefsInstance?.getString(Constants.updateUserLabel) ?? 'Update';
  }

  static Future<bool> setUpdateUserLabel(String addUserLabel) {
    _checkInitialized();
    return _prefsInstance!.setString(Constants.updateUserLabel, addUserLabel);
  }

  static String getLoginScreenBGImage() {
    return _prefsInstance?.getString(Constants.loginBgImageUrl) ?? '';
  }

  static Future<bool> setLoginScreenBGImage(String image) {
    _checkInitialized();
    return _prefsInstance!.setString(Constants.loginBgImageUrl, image);
  }

  static Future<void> setBool(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  static bool getBool(String key, {bool defaultValue = false}) {
    try {
      final prefs = SharedPreferences.getInstance();
      return prefs.then((p) => p.getBool(key) ?? defaultValue) as bool;
    } catch (e) {
      return defaultValue;
    }
  }

  // OR if you're using synchronous access:
  static bool getBoolSync(String key, {bool defaultValue = false}) {
    try {
      return getBool(key) ;
    } catch (e) {
      return defaultValue;
    }
  }
}
