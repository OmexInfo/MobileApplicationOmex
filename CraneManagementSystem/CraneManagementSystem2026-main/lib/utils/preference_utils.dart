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

  /*static Future<String> getIsLogin() async {
    _checkInitialized();
    String? isLogin = _prefsInstance?.getString(Constants.isLogin);
    return isLogin ?? 'false';
  }

  static Future<bool> setIsLogin(String isLogin) async {
    _checkInitialized();
    // Ensure isLogin is not null or empty here if necessary
    await _prefsInstance!.setString(Constants.isLogin, isLogin);
    return true; // Indicate success with a boolean value
  }*/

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
    //ArgumentError.checkNotNull(fcmId, Constants.fcmId);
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

  /*static SelectedLanguage getSelectedLanguage() {
    final String? language =
        _prefsInstance!.getString(Constants.selectedLanguage);
    return language != null
        ? SelectedLanguage.values.firstWhere(
            (lang) => lang.toString() == language,
            orElse: () =>
                SelectedLanguage.english) // Set default as Chinese if not found
        : SelectedLanguage.english;
  }*/

  /*static Future<bool> setSelectedLanguage(String langSelect) {
    ArgumentError.checkNotNull(langSelect, Constants.selectedLanguage);
    return _prefsInstance!.setString(Constants.selectedLanguage, langSelect);
  }*/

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

    //final prefs = await SharedPreferences.getInstance();
    //final storedItems = prefs.getStringList('checklistItems');
  }

  static Future<void> setChecklistItems(List<String> items) {
    _checkInitialized();
    return _prefsInstance!.setStringList(Constants.checklistItems, items);

    //final prefs = await SharedPreferences.getInstance();
    //await prefs.setStringList('checklistItems', items);
  }

  static Future<void> clearChecklistItems() {
    return _prefsInstance!.remove(Constants.checklistItems);
    //final prefs = await SharedPreferences.getInstance();
    //await prefs.remove('checklistItems');
  }

  static String getLoginFinancialYear() {
    return _prefsInstance?.getString(Constants.financialYear) ?? '';
  }

  static Future<bool> setLoginFinancialYear(String financialYear) {
    _checkInitialized();
    return _prefsInstance!.setString(Constants.financialYear, financialYear);
  }

  static String getLoginFinancialYearID() {
    return _prefsInstance?.getString(Constants.financialYearId) ?? '';
  }

  static Future<bool> setLoginFinancialYearID(String financialYear) {
    _checkInitialized();
    return _prefsInstance!.setString(Constants.financialYearId, financialYear);
  }

  static String getQueryMachineID() {
    return _prefsInstance?.getString(Constants.queryMachineID) ?? '';
  }

  static Future<bool> setQueryMachineID(String queryMachineID) {
    //ArgumentError.checkNotNull(fcmId, Constants.fcmId);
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

  static String getEmployeeID() {
    return _prefsInstance?.getString(Constants.employeeID) ?? '';
  }

  static Future<bool> setEmployeeID(String employeeID) {
    _checkInitialized();
    return _prefsInstance!.setString(Constants.employeeID, employeeID);
  }
  static String getCompanyID() {
    return _prefsInstance?.getString(Constants.companyID) ?? '';
  }

  static Future<bool> setCompanyID(String employeeID) {
    _checkInitialized();
    return _prefsInstance!.setString(Constants.companyID, employeeID);
  }

  static String getIs24HourFormat() {
    return _prefsInstance?.getString(Constants.is24HourFormat) ?? '';
  }

  static Future<bool> setIs24HourFormat(String is24HourFormat) {
    _checkInitialized();
    return _prefsInstance!.setString(Constants.is24HourFormat, is24HourFormat);
  }
}
