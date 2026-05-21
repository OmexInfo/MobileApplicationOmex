import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:fleet_management/model/attendance_model.dart';
import 'package:fleet_management/model/common_dropdown_model.dart';
import 'package:fleet_management/screen/auth/login/login_view_new.dart';
import 'package:fleet_management/utils/app_utils.dart';
import 'package:fleet_management/utils/preference_utils.dart';
import 'package:fleet_management/widget/custom_snackbar.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';

import '../../../api/dio_client.dart';
import '../../../utils/constants.dart';
import '../../../utils/network.dart';
import '../../../utils/url.dart';
import '../../model/crane_activity_list_model.dart';

class HomeController extends GetxController {
  var isCheckInVisible = false.obs;
  var isCheckOutVisible = false.obs;
  var checkInTime = ''.obs;
  var checkOutTime = ''.obs;
  var attendanceID = ''.obs;
  var selectedCrane = CommonDropdownData().obs;
  Position? position;
  var vehicleNoListFinal = <CommonDropdownData>[].obs;
  var vehicleDropdownErrorText = '';

  checkIn() {
    insertAttendanceAPICall();
  }

  int currentPageIndicator = 0;

  List<Map<String, dynamic>> siteNameSearchList = [];
  List<dynamic> siteNameListFinal = [].obs;
  String? siteNameDropdownID;
  String siteNameDropdownText = '';

  var isLoading = false.obs;

  var totalVehicleCount = '0'.obs;
  var numberOfVehicleList = <Map<String, dynamic>>[].obs;
  Map<String, double> dataMapForVehicle = {};

  var totalTicketCount = '0'.obs;
  var numberOfTicketList = <Map<String, dynamic>>[].obs;
  Map<String, double> dataMapForTicket = {};

  var totalConsumptionCount = '0'.obs;
  var numberOfConsumptionList = <Map<String, dynamic>>[].obs;
  Map<String, double> dataMapForConsumption = {};

  var menuList = <dynamic>[].obs;
  var statusCode = 0;
  String dashAccess = '';
  Rx<bool> isUserLock = false.obs;

  int drawerSelectedIndex = 0;
  int selectedIndex = 0;
  DateTime? currentBackPressTime;

  bool isDashContentLoading = false;

  String version = '';
  String buildNumber = '';

  ValueNotifier<String> fullName = ValueNotifier<String>('');
  ValueNotifier<String> profileImageValue = ValueNotifier<String>('');

  var vehicleActivityList = <CraneActivityListModel>[].obs;

  var currentPage = 1.obs;
  var totalPages = 1.obs;
  TextEditingController searchController = TextEditingController();
  String strImage = '';

  ValueNotifier<int> notificationCount = ValueNotifier<int>(0);
  var notificationList = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    _fetchVehicleNoDropdownAPICall();
    isUserLock.listen((onData) {
      if (onData) {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: "User is locked, Please contact the administrator.");
        logoutAPICall(PreferenceUtils.getDeviceId());
      }
    });
  }

  Future<void> fetchMachineData(String strSearch) async {
    try {
      if (await Network.isConnected()) {
        isLoading.value = true;

        Map<String, dynamic> param = {
          'UserID': PreferenceUtils.getLoginUserId(),
          'pageNumber': currentPage.toString(),
          'Search': strSearch,
          'MstrSiteID': PreferenceUtils.getLoginSiteId(),
        };

        var response = await DioClient().getQueryParam(vehicleActivityURL, queryParams: param);

        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          final data = response['data'];
          if (data != null && data is List) {
            vehicleActivityList.addAll(data.map((item) => CraneActivityListModel.fromJson(item)).toList());

            strImage = vehicleActivityList[0].image ?? '';
          }
          currentPage.value++;
          totalPages.value = (response['totalPages'] ?? 1);
        } else {
          statusCode = response['StatusCode'];
          if (response['StatusCode'] != 204) {
            CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message']);
          }
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      printData("Error", e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchSiteNameAPICall() async {
    try {
      final Map<String, dynamic> params = {
        'UserID': PreferenceUtils.getLoginUserId(),
      };
      final response = await DioClient().getQueryParam(getSiteNameByUser, queryParams: params);

      if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
        siteNameListFinal.assignAll(response['data']);

        siteNameSearchList.clear();
        List<dynamic> data = response['data'];
        siteNameSearchList.addAll(data.map((item) {
          return {
            'Text': item['Text'],
            'value': item['value'],
          };
        }).toList());
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message']);
      }
    } catch (e) {
      printData("Error", e.toString());
    }
  }

  void _updateDashboardAccess(List<dynamic> data) {
    dashAccess = 'false';
    for (final item in data) {
      if (item is Map && item['Controller']?.toString().toLowerCase() == 'dashboard') {
        dashAccess = item['FlagView'].toString().toLowerCase();
        final isLockBool = item['UserIsLocked'] ?? 'false';
        isUserLock.value = isLockBool.toString().toLowerCase() != 'false';
        return;
      }
    }

    if (data.isNotEmpty && data.first is Map) {
      final firstItem = data.first as Map;
      dashAccess = firstItem['FlagView'].toString().toLowerCase();
      final isLockBool = firstItem['UserIsLocked'] ?? 'false';
      isUserLock.value = isLockBool.toString().toLowerCase() != 'false';
    }
  }

  void resetDashboardForSiteSwitch() {
    dashAccess = '';
    isDashContentLoading = false;
    dataMapForVehicle.clear();
    dataMapForTicket.clear();
    dataMapForConsumption.clear();
    numberOfVehicleList.clear();
    numberOfTicketList.clear();
    numberOfConsumptionList.clear();
    vehicleActivityList.clear();
    menuList.clear();
    drawerSelectedIndex = 0;
  }

  Future<void> fetchMenuData() async {
    try {
      isLoading.value = true;

      Map<String, dynamic> param = {
        'UserID': PreferenceUtils.getLoginUserId(),
        'MstrSiteID': PreferenceUtils.getLoginSiteId(),
      };

      var response = await DioClient().getQueryParam(menuAccessURL, queryParams: param);

      if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
        final data = response['data'];
        menuList.clear();
        menuList.addAll(data);
        _updateDashboardAccess(data);
        printData("isUserLock", isUserLock.value);
      } else {
        menuList.clear();
        dashAccess = 'false';
        statusCode = response['StatusCode'];
        CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message']);
      }
    } catch (e) {
      printData("Error", e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getTodayAttendance(String employeeID) async {
    try {
      isLoading.value = true;
      Map<String, dynamic> param = {
        'EmployeeID': employeeID,
      };
      var json = await DioClient().getQueryParam(gettodayattendence, queryParams: param);
      AttendanceResponse response = AttendanceResponse.fromJson(json);
      if (response.statusCode == 200 && response.status == 'OK') {
        attendanceID.value = response.attendanceID;
        final data = response.data![0];
        bool isCheckedIn = data.punchInTime != null;
        bool isCheckedOut = data.punchOutTime != null;

        isCheckInVisible.value = !isCheckedIn;
        isCheckOutVisible.value = isCheckedIn && !isCheckedOut;

        checkInTime.value = data.punchInTime ?? '';
        checkOutTime.value = data.punchOutTime ?? '';
      } else {
        isCheckInVisible.value = false;
        isCheckOutVisible.value = false;
        checkInTime.value = '';
        checkOutTime.value = '';
        attendanceID.value = '0';
        statusCode = response.statusCode;
      }
    } catch (e) {
      printData("Error", e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> insertAttendanceAPICall() async {
    var atId = attendanceID.value;
    try {
      isLoading.value = true;
      if (await Network.isConnected()) {
        Map<String, dynamic> param = {
          "EmployeeID": PreferenceUtils.getEmployeeID(),
          "AttendanceID": atId == "" ? "0" : atId,
          "UserID": PreferenceUtils.getLoginUserId(),
          "SiteID": atId == "" || atId == "0" ? PreferenceUtils.getLoginSiteId() : "0",
          "CraneID": atId == "" || atId == "0" ? selectedCrane.value.value ?? '0' : "0",
          "Latitude": position?.latitude.toString(),
          "Longitude": position?.longitude.toString()
        };
        var response = await DioClient().post(attendenceentry, param);

        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message'], backgroundColor: Colors.green);
          getTodayAttendance(PreferenceUtils.getEmployeeID());
        } else {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message']);
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      printData("Error", e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logoutAPICall(
    String deviceId,
  ) async {
    try {
      if (await Network.isConnected()) {
        Map<String, dynamic> param = {
          "DeviceId": deviceId,
        };

        var response = await DioClient().post(logoutURL, param);

        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message'], backgroundColor: Colors.green);

          drawerSelectedIndex = 0;

          PreferenceUtils.clearAllPreferences();
          PreferenceUtils.setProfileURL('');
          PreferenceUtils.setIsLogin(false);
          PreferenceUtils.setIsBiometricEnable(false);
          PreferenceUtils.setTitleName('Crane');

          Get.offAll(() => const LoginViewNewScreen());
        } else {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message']);
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      printData("Error", e.toString());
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
        print(iosInfo.identifierForVendor);
      }
      PreferenceUtils.setDeviceId(iosInfo.identifierForVendor!);
    }
  }

  Future<void> fetchDashboardData(String siteID) async {
    try {
      isLoading.value = true;

      if (await Network.isConnected()) {
        Map<String, dynamic> param = {
          'MstrSiteID': siteID,
        };

        var response = await DioClient().getQueryParam(dashboardVehicleCountURL, queryParams: param);

        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          final data = response['data'];
          numberOfVehicleList.clear();
          numberOfTicketList.clear();
          numberOfConsumptionList.clear();

          if (data != null && data is Map<String, dynamic>) {
            totalVehicleCount.value = data['CNTTotalCrane'].toString();
            totalTicketCount.value = data['CNTTotalCraneTicket'].toString();
            totalConsumptionCount.value = data['CNTTotalFuelConsumption'].toString();

            final numberOfMachineArray = data['LSTCraneStatus'];
            if (numberOfMachineArray != null && numberOfMachineArray is List) {
              numberOfVehicleList.addAll(numberOfMachineArray.cast<Map<String, dynamic>>());

              if (numberOfVehicleList.isNotEmpty) {
                for (var status in numberOfVehicleList) {
                  var machineStatusDesc = status["Crane_StatusDesc"];
                  var cntMachineStatus = status["CNTCraneStatus"];

                  if (machineStatusDesc != null && cntMachineStatus != null) {
                    int cntMachineStatusInt = int.parse(cntMachineStatus.toString());
                    double cntMachineStatusDouble = cntMachineStatusInt.toDouble();
                    dataMapForVehicle[machineStatusDesc] = cntMachineStatusDouble;
                  }
                }
              }
            }

            final numberOfTicketArray = data['LSTCraneTicket'];
            if (numberOfTicketArray != null && numberOfTicketArray is List) {
              numberOfTicketList.addAll(numberOfTicketArray.cast<Map<String, dynamic>>());
              if (numberOfTicketList.isNotEmpty) {
                for (var ticketStatus in numberOfTicketList) {
                  var machineStatusDesc = ticketStatus["Crane_StatusDesc"];
                  var cntMachineTicket = ticketStatus["CNTCraneTicket"];

                  if (machineStatusDesc != null && cntMachineTicket != null) {
                    int cntMachineTicketInt = int.parse(cntMachineTicket.toString());
                    double cntMachineTicketDouble = cntMachineTicketInt.toDouble();
                    dataMapForTicket[machineStatusDesc] = cntMachineTicketDouble;
                  }
                }
              }
            }

            final numberOfConsumptionArray = data['LSTFuelConsumption'];
            if (numberOfConsumptionArray != null && numberOfConsumptionArray is List) {
              numberOfConsumptionList.addAll(numberOfConsumptionArray.cast<Map<String, dynamic>>());

              if (numberOfConsumptionList.isNotEmpty) {
                for (var ticketStatus in numberOfConsumptionList) {
                  var machineStatusDesc = ticketStatus["Crane_StatusDesc"];
                  var cntMachineTicket = ticketStatus["CNTFuelConsumption"];

                  if (machineStatusDesc != null && cntMachineTicket != null) {
                    int cntMachineTicketInt = int.parse(cntMachineTicket.toString());
                    double cntMachineTicketDouble = cntMachineTicketInt.toDouble();
                    dataMapForConsumption[machineStatusDesc] = cntMachineTicketDouble;
                  }
                }
              }
            }
          }
        } else {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message']);
        }
      } else {
        numberOfVehicleList.clear();
        numberOfTicketList.clear();
        numberOfConsumptionList.clear();
      }
    } catch (e) {
      printData("Error", e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchUserProfile() async {
    try {
      if (await Network.isConnected()) {
        Map<String, dynamic> param = {'UserID': PreferenceUtils.getLoginUserId()};

        var response = await DioClient().getQueryParam(getProfileURL, queryParams: param);

        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          var userData = response['data'][0];
          profileImageValue.value = userData['ProfileImage'];
          fullName.value = userData['FullName'];

          PreferenceUtils.setLoginFullName(userData['FullName']);
          PreferenceUtils.setProfileURL(userData['ProfileImage']);
        } else {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message']);
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      printData("Error", e.toString());
    }
  }

  Future<void> fetchNotificationData() async {
    if (await Network.isConnected()) {
      Map<String, dynamic> param = {'UserID': PreferenceUtils.getLoginUserId()};

      var response = await DioClient().getQueryParam(notificationListURL, queryParams: param);

      notificationList.clear();

      if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
        int totalNotificationCount = response['ReadNotificationCount'];
        final data = response['data'];

        if (data != null && data is List) {
          notificationList.addAll(data.cast<Map<String, dynamic>>());
          notificationCount.value = totalNotificationCount;
        }
      } else {
        notificationCount.value = 0;
      }
    } else {
      CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
    }
  }

  Future<void> _fetchVehicleNoDropdownAPICall() async {
    try {
      if (await Network.isConnected()) {
        final Map<String, dynamic> params = {
          'MstrSiteID': PreferenceUtils.getLoginSiteId(),
          'UserID': PreferenceUtils.getLoginUserId(),
          'TransactionID': '',
          'TransactionType': '',
        };

        final response = await DioClient().getQueryParam(getCraneNoURL, queryParams: params);
        CommonListResponseModel model = CommonListResponseModel.fromJson(response);
        if (model.statusCode == 200 && model.status == 'OK') {
          if (model.data != null && model.data!.isNotEmpty) {
            vehicleNoListFinal.value = model.data!;
/*
            vehicleNoListFinal.value.add(CommonDropdownData(text: "Jay", value: "3"));
            vehicleNoListFinal.value.add(CommonDropdownData(text: "Jay2", value: "4"));
*/
            if (vehicleNoListFinal.length == 1) {
              selectedCrane.value = vehicleNoListFinal.first;
            }
          }
        } else {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message']);
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      printData("Error", e.toString());
    }
  }
}
