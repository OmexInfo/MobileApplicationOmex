import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../api/dashboard_api.dart';
import '../api/login_api.dart';
import '../apihandle/app_exceptions.dart';
import '../apihandle/dio_client.dart';
import '../component/internet_connection_manager.dart';
import '../component/language.dart';
import '../database/database_helper.dart';
import '../model/lang_model.dart';
import '../screen/Dashboard.dart';
import '../services/notification_services.dart';
import '../utils/constants.dart';
import '../utils/network.dart';
import '../utils/preference_utils.dart';
import '../utils/url.dart';
import '../utils/utils.dart';
import '../widgets/navigation.dart';
import '../widgets/snackbar.dart';

class DashboardController extends GetxController {
  DatabaseHelperNew dbHelper = DatabaseHelperNew.instance;
  RxList<Map<String, dynamic>> users = <Map<String, dynamic>>[].obs;

  TextEditingController userNameController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  InternetConnectionManager internetConnectionManager = InternetConnectionManager();

  RxString addACAPIErrorMSg = ''.obs;

  NotificationServices notificationServices = NotificationServices();
  var internetConnectionCheck = false.obs;

  List<dynamic> languagesList = [];
  RxBool isAddAnotherACLoading = false.obs;
  RxBool isDashContentLoading = false.obs;
  bool isMounted = false;

  var isDisable = false.obs;

  List planList = [];
  List fitmentList = [];
  List mostRecentList = [];
  String strRunningPlan = '';
  String strEbayPlan = '';

  String strFitInfoParts = '';
  String strFitInfoFitment = '';
  String strFitInfoPartsType = '';
  String strIsUniversalCollectionAccess = '';

  String strFitInfoCollection = '';
  String strFitInfoCollectionWithoutParts = '';
  String strFitInfoUniParts = '';

  String strUpdateFitInfoParts = '';
  String strUpdateFitInfoFitment = '';
  String strUpdateFitInfoPartsType = '';

  bool isMostRecentExpo = false;
  String? isPlanExpiredCheck = 'no';
  String myPanLbl = '';
  String fitmentInfoLbl = '';
  String totalPartsLbl = '';
  String totalFitmentLbl = '';
  String totalPartsTypeLbl = '';
  String totalCollectionLbl = '';
  String totalCollectionWithoutPartsLbl = '';
  String totalUniversalPartsLbl = '';
  String updateFitmentInfoLbl = '';
  String mostRecentExportLbl = '';
  String mostRecentExportDtLbl = '';
  String mostRecentExportTypeLbl = '';

  var homeLbl = ''.obs;
  var myPartAndFitmentLbl = ''.obs;
  var batchUploadLbl = ''.obs;
  String submitToAmzLbl = '';
  String submitToWallmartLbl = '';
  String submitToEbayLbl = '';
  String submitTicketLbl = '';
  String helpLbl = '';
  String myAccountLbl = '';
  String autoSyncLbl = '';
  String languageLbl = '';
  String selectLanguageLbl = '';
  String versionLbl = '';
  String poweredByLbl = '';
  String poweredByNameLbl = '';

  String logoutLbl = '';
  String logoutDlLbl = '';
  String logoutDlContentLbl = '';
  String logoutDlNoLbl = '';
  String logoutDlYesLbl = '';

  String multipleAcLbl = '';
  String multipleAcCancelLbl = '';
  String multipleAcAddLbl = '';

  String addMultipleAcLbl = '';
  String addMultipleAcUserEmailLbl = '';
  String addMultipleAcPasswordLbl = '';
  String addMultipleAcBtnLbl = '';

  String planAccountExpiredTitleLbl = '';
  String planAccountExpiredBodyLbl = '';
  String upgradePlanTitleLbl = '';
  String upgradePlanBodyLbl = '';

  String internetTitleLbl = '';
  String internetMsgLbl = '';
  String retryBtnLbl = '';
  String version = '';
  String buildNumber = '';

  Future<void> init(BuildContext context) async {
    // appInfo();

    notificationServices.requestNotificationPermission();
    notificationServices.firebaseInit(context);
    notificationServices.setUpInterMsg(context);

    internetConnectionManager.checkInternetConnection(() async {
      internetConnectionCheck.value = internetConnectionManager.internetCheck;
      if (internetConnectionCheck.value) {
        isDashContentLoading.value = true;
        await multipleCall(context);
      }
    });
  }

  // Add account logic
  Future<void> addNewAccount(BuildContext context) async {
    try {
      isAddAnotherACLoading.value = true;
      isDisable.value = true;
      addACAPIErrorMSg.value = '';

      await useDioLoginAPICall(context);

      // Reload user list after successful addition
      await loadMultipleUserList();
    } catch (e) {
      addACAPIErrorMSg.value = 'Error adding account: ${e.toString()}';
    } finally {
      isAddAnotherACLoading.value = false;
      isDisable.value = false;
    }
  }

  Future<void> useDioLoginAPICall(BuildContext context) async {
    if (await Network.isConnected()) {
      String userEmail = userNameController.text;
      String password = passwordController.text;
      final response = await LoginAPI.loginAPICall(context, userEmail, password, PreferenceUtils.getFCMId(), PreferenceUtils.getDeviceId(),
          PreferenceUtils.getTermsCondition(), PreferenceUtils.getPrivacyPolicy(), PreferenceUtils.getWhichDevice(), PreferenceUtils.getModelName());

      isAddAnotherACLoading.value = false;
      isDisable.value = false;

      if (response['StatusCode'] == 200) {
        PreferenceUtils.setAuthToken('Bearer ${response['data']['token']}');
        dynamic userIdValue = response['data']['Id'];
        String userIdAsString = userIdValue != null ? userIdValue.toString() : '';
        PreferenceUtils.setLoginUserId(userIdAsString);
        PreferenceUtils.setLoginEmail(response['data']['Email']);
        PreferenceUtils.setLoginUserName(response['data']['TenantName']);
        PreferenceUtils.setLoginPassword(password);

        FocusScope.of(context).unfocus();

        insertDBLoginData(context, response['data']['TenantName'], userEmail, password, userIdAsString, response['Message']);
      } else {
        passwordController.text = "";
        passwordController.clear();
        addACAPIErrorMSg.value = response['Message'];
        Future.delayed(const Duration(seconds: 3), () {
          addACAPIErrorMSg.value = '';
        });
      }
    } else {
      addACAPIErrorMSg.value = Constants.networkMsg;
      Future.delayed(const Duration(seconds: 3), () {
        addACAPIErrorMSg.value = '';
      });
    }
  }

  Future<void> loadMultipleUserList() async {
    try {
      final userList = await dbHelper.getUsers();
      users.value = userList;
    } catch (e) {
      print('Error loading users: $e');
    }
  }

  Future<void> multipleCall(BuildContext context) async {
    if (await Network.isConnected()) {
      languagesAPICall(context);
      dashAPICall(context);
    } else {
      isAddAnotherACLoading.value = false;
      isDashContentLoading.value = false;
      isDisable.value = false;

      if (context.mounted) snackBarErrorMsg(context, Constants.networkMsg);
    }
  }

  void snackBarErrorMsg(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  void appInfo() {
    PackageInfo.fromPlatform().then((PackageInfo packageInfo) {
      version = packageInfo.version;
      buildNumber = packageInfo.buildNumber;

      print("version");
      print(version);
    });
  }

  Future<void> languagesAPICall(BuildContext context) async {
    final response = await DashboardAPI.getLanguageAPICall(context);
    if (response['StatusCode'] == 200) {
      if (context.mounted) {
        languagesList = response['data'];
      }
    } else {
      if (context.mounted) {
        snackBarErrorMsg(context, response != null ? response['Message'] : 'Invalid response from server');
      }
    }
  }

  Future<bool> languagesDetailsAPICall(BuildContext context) async {
    if (await Network.isConnected()) {
      try {
        if (context.mounted) {
          final response = await DashboardAPI.getLanguageDetailsAPICall(context, PreferenceUtils.getSystemLangCode(), PreferenceUtils.getDeviceId());
          if (response['StatusCode'] == 200) {
            DatabaseHelperNew dbHelper = DatabaseHelperNew.instance;
            await dbHelper.deleteTable(DatabaseHelperNew.langTable);

            List<dynamic> languagesDetailsList = response['data']['LanguageWiseLabels'];
            List<LangModel> languagesData = languagesDetailsList.map((data) => LangModel.fromJson(data)).toList();
            await dbHelper.insertLang(languagesData);

            return true;
          } else {
            if (context.mounted) {
              snackBarErrorMsg(context, response != null ? response['Message'] : 'Invalid response from server');
            }
            return false;
          }
        }
      } catch (e) {
        if (context.mounted) {
          snackBarErrorMsg(context, Constants.contactMsg);
        }
        return false;
      }
      return false;
    } else {
      isAddAnotherACLoading.value = false;
      isDashContentLoading.value = false;
      isDisable.value = false;
      if (context.mounted) {
        snackBarErrorMsg(context, Constants.networkMsg);
      }
      return false;
    }
  }

  Future<void> dashAPICall(BuildContext context) async {
    if (await Network.isConnected()) {
      isDashContentLoading.value = true;

      Map<String, dynamic> param = {
        'tenantID': PreferenceUtils.getLoginUserId(),
      };

      try {
        var value = await DioClient().getQueryParam(dashboardUrl, queryParams: param);

        if (value != null) {
          if (value['StatusCode'] == 200) {
            isDashContentLoading.value = false;

            planList = value['data']['TenantPlanDetails'];
            fitmentList = value['data']['FitmentsSummary'];
            mostRecentList = value['data']['MostRecentExport'];

            strRunningPlan = planList[0]['RunningPlan'].toString();
            strEbayPlan = planList[0]['eBayPlan'].toString();

            strFitInfoParts = fitmentList[0]['TotalParts'].toString();
            strFitInfoFitment = fitmentList[0]['TotalFitments'].toString();
            strFitInfoPartsType = fitmentList[0]['TotalPartType'].toString();
            strIsUniversalCollectionAccess = fitmentList[0]['isUniversalCollectionAcess'].toString().toLowerCase();
            strFitInfoCollection = fitmentList[0]['TotalCollection'].toString();
            strFitInfoCollectionWithoutParts = fitmentList[0]['TotalCollectionWithoutParts'].toString();
            strFitInfoUniParts = fitmentList[0]['TotalUniParts'].toString();

            strUpdateFitInfoParts = fitmentList[0]['NewParts'].toString();
            strUpdateFitInfoFitment = fitmentList[0]['NewFitments'].toString();
            strUpdateFitInfoPartsType = fitmentList[0]['NewPartType'].toString();

            if (mostRecentList.isEmpty) {
              isMostRecentExpo = false;
            } else {
              isMostRecentExpo = true;
            }

            isPlanExpiredCheck = value['data']['IsUserExpired'].toString().toLowerCase();
          } else {
            isDashContentLoading.value = false;

            if (context.mounted) {
              snackBarErrorMsg(context, value != null ? value['Message'] ?? 'Invalid response from server' : 'Invalid response from server');
            }
          }
        } else {
          isDashContentLoading.value = false;

          if (context.mounted) {
            snackBarErrorMsg(context, 'Invalid response from server');
          }
        }
      } on FetchDataException catch (e) {
        isDashContentLoading.value = false;

        if (context.mounted) snackBarErrorMsg(context, e.message!);
      } on ApiNotRespondingException catch (e) {
        isDashContentLoading.value = false;

        if (context.mounted) snackBarErrorMsg(context, e.message!);
      } catch (e) {
        if (context.mounted) {
          isDashContentLoading.value = false;
          handleError(context, e);
        }
      }
    } else {
      isDashContentLoading.value = false;

      if (context.mounted) snackBarErrorMsg(context, Constants.networkMsg);
    }
  }

  void dashboardMultipleAPICall(BuildContext context) async {
    if (isMounted) {
      try {
        List<Map<String, dynamic>>? data =
            await DashboardAPI.multipleAPIFetchData(context, PreferenceUtils.getLoginUserId(), PreferenceUtils.getAuthToken());
        if (data!.isNotEmpty) {
          if (isMounted) {
            strRunningPlan = data[0]['RunningPlan'].toString();
            strEbayPlan = data[0]['eBayPlan'].toString();

            strFitInfoParts = data[1]['TotalParts'].toString();
            strFitInfoFitment = data[1]['TotalFitments'].toString();
            strFitInfoPartsType = data[1]['TotalPartType'].toString();
            strIsUniversalCollectionAccess = data[1]['isUniversalCollectionAccess'].toString().toLowerCase();
            strFitInfoCollection = data[1]['TotalCollection'].toString();
            strFitInfoCollectionWithoutParts = data[1]['TotalCollectionWithoutParts'].toString();
            strFitInfoUniParts = data[1]['TotalUniParts'].toString();

            strUpdateFitInfoParts = data[1]['NewParts'].toString();
            strUpdateFitInfoFitment = data[1]['NewFitments'].toString();
            strUpdateFitInfoPartsType = data[1]['NewPartType'].toString();

            mostRecentList = data[2]['MostRecentExportsList'];

            if (mostRecentList.isEmpty) {
              isMostRecentExpo = false;
            } else {
              isMostRecentExpo = true;
            }

            isDashContentLoading.value = false;
          }
        } else {
          isDashContentLoading.value = false;

          if (context.mounted) snackBarErrorMsg(context, data.toString());
        }
      } on Exception catch (e) {
        isDashContentLoading.value = false;
        handleError(context, e);
      }
    }
  }

  void insertDBLoginData(BuildContext context, String username, String userEmail, String password, String userId, String msg) async {
    DatabaseHelperNew dbHelper = DatabaseHelperNew.instance;
    List<Map<String, dynamic>> existingUsers = await dbHelper.getUserByUserId(userId);
    if (existingUsers.isNotEmpty) {
      if (context.mounted) Navigator.pop(context);
      if (context.mounted) snackBarSuccessMsg(context, 'User already exists!');
    } else {
      // Username doesn't exist, proceed with inserting the new user
      Map<String, dynamic> user = {
        DatabaseHelperNew.columnLoginUserName: username,
        DatabaseHelperNew.columnLoginUserEmail: userEmail,
        DatabaseHelperNew.columnLoginUserPassword: password,
        DatabaseHelperNew.columnLoginUserId: userId,
      };

      await dbHelper.insertUser(user).then((value) => {
            Navigation.pushReplacement(context, const DashboardPage()),
            snackBarSuccessMsg(context, msg),
          });
    }
  }

  Future<void> logout(BuildContext context) async {
    Map<String, dynamic> param = {'DeviceId': PreferenceUtils.getDeviceId()};

    print(param);

    DioClient().postDash(logoutUrl, param).then((value) async {
      if (value['StatusCode'] == 200 && value['Status'] == 'OK') {
        snackBarSuccessMsg(context, value['Message']);
        PreferenceUtils.clearAllPreferences();
        String? strCountryCode = WidgetsBinding.instance.platformDispatcher.locale.countryCode;
        if (strCountryCode != null) {
          PreferenceUtils.setSystemCountryCode(strCountryCode);
        }
        String? strLanguageCode = WidgetsBinding.instance.platformDispatcher.locale.languageCode;
        if (PreferenceUtils.getSystemLangCode().isEmpty) {
          PreferenceUtils.setSystemLangCode(strLanguageCode);
        }
        PreferenceUtils.setIsLogin('false');
      } else {
        snackBarErrorMsg(context, value != null ? value['Message'] : 'Invalid response from server');
      }
    }).catchError((error) {
      if (kDebugMode) {
        print(error);
      }
    });
  }

  Future<void> dataLableFetch() async {
    myPanLbl = await LanguageChange().strTranslatedValue('My Plan');

    fitmentInfoLbl = await LanguageChange().strTranslatedValue('Fitment Information');
    totalPartsLbl = await LanguageChange().strTranslatedValue('Total of Parts');
    totalFitmentLbl = await LanguageChange().strTranslatedValue('Total of Fitment');
    totalPartsTypeLbl = await LanguageChange().strTranslatedValue('Total of Part Type');
    totalCollectionLbl = await LanguageChange().strTranslatedValue('Total Collection');
    totalCollectionWithoutPartsLbl = await LanguageChange().strTranslatedValue('Total Collection Without Parts');
    totalUniversalPartsLbl = await LanguageChange().strTranslatedValue('Total Universal Parts');
    updateFitmentInfoLbl = await LanguageChange().strTranslatedValue('Updated Info Since Last Data Submission');
    mostRecentExportLbl = await LanguageChange().strTranslatedValue('Most Recent Export');
    mostRecentExportDtLbl = await LanguageChange().strTranslatedValue('Export Date');
    mostRecentExportTypeLbl = await LanguageChange().strTranslatedValue('Export Type');

    homeLbl.value = await LanguageChange().strTranslatedValue('Home');
    homeLbl.value = homeLbl.isNotEmpty ? homeLbl.value : 'Home';

    myPartAndFitmentLbl.value = await LanguageChange().strTranslatedValue('My Parts Fitment');
    myPartAndFitmentLbl.value = myPartAndFitmentLbl.isNotEmpty ? myPartAndFitmentLbl.value : 'My Parts Fitment';

    batchUploadLbl.value = await LanguageChange().strTranslatedValue('Batch Upload');
    submitToAmzLbl = await LanguageChange().strTranslatedValue('Submit To Amazon');
    submitToAmzLbl = submitToAmzLbl.isNotEmpty ? submitToAmzLbl : 'Submit To Amazon';

    submitToWallmartLbl = await LanguageChange().strTranslatedValue('Submit To Walmart');
    submitToWallmartLbl = submitToWallmartLbl.isNotEmpty ? submitToWallmartLbl : 'Submit To Walmart';

    submitToEbayLbl = await LanguageChange().strTranslatedValue('Submit To eBay');
    submitToEbayLbl = submitToEbayLbl.isNotEmpty ? submitToEbayLbl : 'Submit To eBay';

    submitTicketLbl = await LanguageChange().strTranslatedValue('Submit Ticket');
    submitTicketLbl = submitTicketLbl.isNotEmpty ? submitTicketLbl : 'Submit To Ticket';

    helpLbl = await LanguageChange().strTranslatedValue('Help?');
    helpLbl = helpLbl.isNotEmpty ? helpLbl : 'Help?';

    myAccountLbl = await LanguageChange().strTranslatedValue('My Account');
    myAccountLbl = myAccountLbl.isNotEmpty ? myAccountLbl : 'My Account';

    autoSyncLbl = await LanguageChange().strTranslatedValue('AutoSync');
    autoSyncLbl = autoSyncLbl.isNotEmpty ? autoSyncLbl : 'Auto Sync';

    languageLbl = await LanguageChange().strTranslatedValue('Language');
    languageLbl = languageLbl.isNotEmpty ? languageLbl : 'Language';

    selectLanguageLbl = await LanguageChange().strTranslatedValue('Select Language');

    logoutLbl = await LanguageChange().strTranslatedValue('Logout');
    logoutLbl = logoutLbl.isNotEmpty ? logoutLbl : 'Logout';

    logoutDlContentLbl = await LanguageChange().strTranslatedValue('LogoutMsg');

    logoutDlNoLbl = await LanguageChange().strTranslatedValue('No');

    logoutDlYesLbl = await LanguageChange().strTranslatedValue('Yes');

    versionLbl = await LanguageChange().strTranslatedValue('Version');
    print("------versionLbl-------");
    print(versionLbl);

    poweredByLbl = await LanguageChange().strTranslatedValue('Powered By');
    poweredByLbl = poweredByLbl.isNotEmpty ? poweredByLbl : 'Powered By ';

    poweredByNameLbl = poweredByNameLbl.isNotEmpty ? poweredByNameLbl : 'Parts Connects';

    multipleAcLbl = await LanguageChange().strTranslatedValue('Multiple Account');

    multipleAcCancelLbl = await LanguageChange().strTranslatedValue('Cancel');

    multipleAcAddLbl = await LanguageChange().strTranslatedValue('Add');

    addMultipleAcLbl = await LanguageChange().strTranslatedValue('Add Multiple Account');

    addMultipleAcUserEmailLbl = await LanguageChange().strTranslatedValue('Useremail');

    addMultipleAcPasswordLbl = await LanguageChange().strTranslatedValue('Password');

    addMultipleAcBtnLbl = await LanguageChange().strTranslatedValue('Add Another Account');

    planAccountExpiredTitleLbl = await LanguageChange().strTranslatedValue('Account Title');

    planAccountExpiredBodyLbl = await LanguageChange().strTranslatedValue('Account Body');

    upgradePlanTitleLbl = await LanguageChange().strTranslatedValue('Upgrade Title');

    upgradePlanBodyLbl = await LanguageChange().strTranslatedValue('Upgrade Body');

    internetTitleLbl = await LanguageChange().strTranslatedValue('Internet Title');
    internetTitleLbl = internetTitleLbl.isNotEmpty ? internetTitleLbl : Constants.networkTitleMsg;

    internetMsgLbl = await LanguageChange().strTranslatedValue('Internet Message');
    internetMsgLbl = internetMsgLbl.isNotEmpty ? internetMsgLbl : Constants.networkMsg;

    retryBtnLbl = await LanguageChange().strTranslatedValue('Retry');
    retryBtnLbl = retryBtnLbl.isNotEmpty ? retryBtnLbl : 'Retry';
  }
}
