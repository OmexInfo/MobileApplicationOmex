import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_constants.dart';

class PreferenceUtils {
  static SharedPreferences? _prefsInstance;

  static Future<SharedPreferences> init() async {
    _prefsInstance ??= await SharedPreferences.getInstance();
    debugPrint('SharedPreferences initialized');
    return _prefsInstance!;
  }

  static Future<void> clearAllPreferences() async {
    await _prefsInstance?.clear();
  }

  static bool getIsLogin() {
    return _prefsInstance?.getBool(Constants.isLogin) ?? false;
  }

  static Future<bool> setIsLogin(bool isLogin) {
    _checkInitialized();
    return _prefsInstance!.setBool(Constants.isLogin, isLogin);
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

  static String getLoginUserType() {
    _checkInitialized();
    return _prefsInstance?.getString(Constants.userType) ?? '';
  }

  static Future<bool> setLoginUserType(String userType) {
    _checkInitialized();
    return _prefsInstance!.setString(Constants.userType, userType);
  }

  static String getLoginUserProfilePath() {
    _checkInitialized();
    return _prefsInstance?.getString(Constants.userProfilePath) ?? '';
  }

  static Future<bool> setLoginUserProfilePath(String userType) {
    _checkInitialized();
    return _prefsInstance!.setString(Constants.userProfilePath, userType);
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

  static String getSystemCountryCode() {
    return _prefsInstance?.getString(Constants.systemCountryCode) ?? WidgetsBinding.instance.platformDispatcher.locale.countryCode!;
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

  static bool getLoginIsSearchFromWeb() {
    return _prefsInstance?.getBool(Constants.isSearchFromWeb) ?? false;
  }

  static Future<bool> setLoginIsSearchFromWeb(bool isSearchFromWeb) {
    _checkInitialized();
    return _prefsInstance!.setBool(Constants.isSearchFromWeb, isSearchFromWeb);
  }
}
