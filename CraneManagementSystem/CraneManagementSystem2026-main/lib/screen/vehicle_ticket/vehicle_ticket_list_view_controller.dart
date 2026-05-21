import 'package:fleet_management/api/dio_client.dart';
import 'package:fleet_management/utils/app_utils.dart';
import 'package:fleet_management/utils/constants.dart';
import 'package:fleet_management/utils/network.dart';
import 'package:fleet_management/utils/preference_utils.dart';
import 'package:fleet_management/utils/url.dart';
import 'package:fleet_management/widget/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class VehicleTicketListViewController extends GetxController {
  var craneTicketList = <Map<String, dynamic>>[].obs;
  var isLoading = false.obs;
  var currentPage = 1.obs;
  var totalPages = 1.obs;
  final TextEditingController searchController = TextEditingController();

  var statusValue = false.obs;

  var statusCode = 0;

  String commentTicketID = '';
  var commentList = <Map<String, dynamic>>[].obs;
  TextEditingController writeComment = TextEditingController();

  bool snackbarShow = false;

  String selectedStatus = 'ALL';
  List<String> statues = ['ALL', 'OPEN', 'PENDING', 'CLOSE'];

  List<dynamic> craneNoListFinal = [].obs;

  List<dynamic> issueCategoryList = [].obs;
  List<Map<String, dynamic>> issueCategorySearchList = [];

  //List<String> selectedIssueCategory = [];
  String selectedIssueCategory = '';

  List<dynamic> assignEmployeeList = [].obs;
  List<Map<String, dynamic>> assignEmployeeSearchList = [];

  List<String> selectedAssignEmployeeIDs = [];

  // String selectedAssignEmployeeID = '';
  String selectedAssignEmployeeName = '';

  Future<void> fetchData(String strSearch, String strStatus) async {
    try {
      if (await Network.isConnected()) {
        isLoading.value = true;

        Map<String, dynamic> param = {
          'UserID': PreferenceUtils.getLoginUserId(),
          'pageNumber': currentPage.toString(),
          'Search': strSearch,
          'MstrSiteID': PreferenceUtils.getLoginSiteId(),
          'Status': strStatus,
        };
        var response = await DioClient().getQueryParam(vehicleTicketURL, queryParams: param);

        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          final data = response['data'];
          if (data != null && data is List) {
            craneTicketList.clear();
            craneTicketList.addAll(data.cast<Map<String, dynamic>>());
            statusValue.value = craneTicketList[0]['Status'].toString().toLowerCase() == 'close' ||
                craneTicketList[0]['Status'].toString().toLowerCase() == 'c';
          }
          currentPage.value++;
          totalPages.value = (response['totalPages'] ?? 1);
        } else {
          snackbarShow = true;
          statusCode = response['StatusCode'];
          if (response['StatusCode'] == 204) {
            craneTicketList.clear();
          } else if (response['StatusCode'] != 204) {
            CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message']);
          }
        }
      } else {
        snackbarShow = true;
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      snackbarShow = true;
      printData("crane list error", e);
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> insertTicketCommentAPICall(
    BuildContext context,
    String checkListId,
    String vehicleTicketCommentId,
    String vehicleTicketId,
    String userName,
    String note,
    String flagDeleted,
    String createdBy,
    String createdDate,
    String updateBy,
    String updateDate,
    String vehicleTicketNo,
    String vehicleTicketPrefix,
    String emailUserID,
    String machineID,
  ) async {
    try {
      if (await Network.isConnected()) {
        Map<String, dynamic> param = {
          "TicketCheckListID": checkListId,
          "TicketCommentID": vehicleTicketCommentId,
          "CraneTicketID": vehicleTicketId,
          "UserName": userName,
          "UserID": PreferenceUtils.getLoginUserId(),
          "Note": note,
          "Flagdeleted": flagDeleted,
          "Createdby": createdBy,
          "CreatedDate": createdDate,
          "UpdatedBy": updateBy,
          "UpdatedDate": updateDate,
          "CraneTicketNo": vehicleTicketNo,
          "CraneTicketPrefix": vehicleTicketPrefix,
          "EmailUserID": emailUserID,
          "MstrCraneID": machineID,
          "MstrSiteID": PreferenceUtils.getLoginSiteId(),
        };

        var response = await DioClient().post(vehicleTicketInsertCommentURL, param);

        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          writeComment.text = '';
          writeComment.clear();

          fetchDataComment(commentTicketID);
        } else {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message']);
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      printData("crane ticket insert error", e);
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    }
  }

  Future<void> fetchDataComment(String vehicleId) async {
    try {
      if (await Network.isConnected()) {
        isLoading.value = true;
        commentList.clear();

        Map<String, dynamic> param = {
          'CraneTicketID': vehicleId,
        };

        var response = await DioClient().getQueryParam(vehicleTicketCommentURL, queryParams: param);
        printData("title", response);

        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          final data = response['data'];
          if (data != null && data is List) {
            commentList.addAll(data.cast<Map<String, dynamic>>());
          }
        } else {
          printData("commentList", response['Message']);
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      printData("crane ticket comment ", e);
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> insertUpdateTicketAPICall(
    BuildContext context,
    String vehicleTicketId,
    String status,
    String updateBy,
    String updateDate,
    String userName,
    String vehicleTicketNo,
    String vehicleTicketPrefix,
    String emailUserID,
    String vehicleID,
    String issueCategoryID,
    String closeRemarks,
  ) async {
    try {
      isLoading.value = true;

      // Check if network is available
      if (await Network.isConnected()) {
        Map<String, dynamic> param = {
          "CraneTicketID": vehicleTicketId,
          "Status": status,
          "UpdatedBy": updateBy,
          "UpdatedDate": updateDate,
          "UserName": userName,
          "CraneTicketNo": vehicleTicketNo,
          "CraneTicketPrefix": vehicleTicketPrefix,
          "EmailUserID": emailUserID,
          "MstrCraneID": vehicleID,
          "MstrSiteID": PreferenceUtils.getLoginSiteId(),
          "IssueCategoryIDs": issueCategoryID,
          "ClosingRemarks": closeRemarks,
          "UserID": PreferenceUtils.getLoginUserId(),
        };

        var response = await DioClient().post(vehicleTicketUpdateURL, param);

        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message'], backgroundColor: Colors.green);

          if (context.mounted) {
            Navigator.pop(context);
          }

          final VehicleTicketListViewController controller = Get.put(VehicleTicketListViewController());
          controller.currentPage = 1.obs;
          if (controller.currentPage.value == 1) {
            controller.craneTicketList.clear();
          }
          controller.fetchVehicleNoDropdownAPICall(
            PreferenceUtils.getLoginSiteId(),
          );
          controller.fetchData(controller.searchController.text, controller.selectedStatus);
        } else {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message']);
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      printData("crane ticket update", e);
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchVehicleNoDropdownAPICall(String siteId) async {
    try {
      if (await Network.isConnected()) {
        final Map<String, dynamic> params = {
          'MstrSiteID': siteId,
          'UserID': PreferenceUtils.getLoginUserId(),
          'TransactionID': '',
          'TransactionType': 'craneticket',
        };
        final response = await DioClient().getQueryParam(getCraneNoURL, queryParams: params);

        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          craneNoListFinal.assignAll(response['data']);
        } else {
          printData("crane no", response['Message']);
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      printData("crane error", e);
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    }
  }

  Future<void> deleteFinalMachineTicketAPICall(
    String vehicleTicketId,
    String vehicleID,
    String vehicleTicketPrefix,
    String vehicleTicketNo,
    String emailUserID,
  ) async {
    try {
      isLoading.value = true;
      if (await Network.isConnected()) {
        Map<String, dynamic> param = {
          "CraneTicketID": vehicleTicketId,
          "MstrCraneID": vehicleID,
          "CraneTicketPrefix": vehicleTicketPrefix,
          "CraneTicketNo": vehicleTicketNo,
          "EmailUserID": emailUserID,
          "UpdatedBy": PreferenceUtils.getLoginUserId(),
          "MstrSiteID": PreferenceUtils.getLoginSiteId(),
        };

        var response = await DioClient().post(vehicleTicketListDeleteURL, param);

        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message'], backgroundColor: Colors.green);

          final VehicleTicketListViewController controller = Get.put(VehicleTicketListViewController());
          controller.currentPage = 1.obs;
          if (controller.currentPage.value == 1) {
            controller.craneTicketList.clear();
          }

          controller.fetchVehicleNoDropdownAPICall(PreferenceUtils.getLoginSiteId());
          controller.fetchData(searchController.text, PreferenceUtils.getLoginSiteId());
        } else {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message']);
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      printData("crane ticket error", e);
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchIssueCategoryDropdownAPICall(String search) async {
    try {
      if (await Network.isConnected()) {
        final Map<String, dynamic> params = {
          'Search': search,
        };

        final response = await DioClient().getQueryParam(vehicleTicketIssueCategoryURL, queryParams: params);

        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          issueCategoryList.assignAll(response['data']);

          issueCategorySearchList.clear();
          List<dynamic> data = response['data'];
          issueCategorySearchList.addAll(data.map((item) {
            return {
              'Text': item['Text'],
              'value': item['value'],
            };
          }).toList());
        } else {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message']);
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      printData("crane ticket issue error", e);
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    }
  }

  Future<void> fetchAssignEmployeeDropdownAPICall(String search) async {
    try {
      if (await Network.isConnected()) {
        final Map<String, dynamic> params = {
          'MstrSiteID': PreferenceUtils.getLoginSiteId(),
          'Search': search,
        };

        final response = await DioClient().getQueryParam(vehicleTicketGetAssignUserURL, queryParams: params);

        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          assignEmployeeList.assignAll(response['data']);

          assignEmployeeSearchList.clear();
          List<dynamic> data = response['data'];
          assignEmployeeSearchList.addAll(data.map((item) {
            return {
              'Text': item['Text'],
              'value': item['value'],
            };
          }).toList());
        } else {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message']);
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      printData("crane ticket get assign list error", e);
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    }
  }

  Future<void> insertAssignEmployeeAPICall(
    BuildContext context,
    String vehicleTicketId,
    String vehicleID,
    String vehicleNo,
    String siteID,
    String emailUserID,
    String status,
    String updateBy,
    String updateDate,
    String siteName,
    String userName,
    String vehicleTicketNo,
    String vehicleTicketPrefix,
    String assignID,
    String assignName,
    String assignRemarks,
  ) async {
    try {
      if (await Network.isConnected()) {
        Map<String, dynamic> param2 = {
          "CraneTicketID": vehicleTicketId,
          "MstrCraneID": vehicleID,
          "CraneRegistrationNumber": vehicleNo,
          "MstrSiteID": siteID,
          "EmailUserID": emailUserID,
          "Status": status,
          "UpdatedBy": updateBy,
          "UpdatedDate": updateDate,
          "MstrSiteName": siteName,
          "Username": userName,
          "CraneTicketNo": vehicleTicketNo,
          "CraneTicketPrefix": vehicleTicketPrefix,
          "AssigneeIDs": assignID,
          "AssineeName": assignName,
          "AssigneeRemarks": assignRemarks,
          "UserName": PreferenceUtils.getLoginUserName(),
          "UserID": PreferenceUtils.getLoginUserId(),
        };

        Map<String, dynamic> param = {
          "CraneTicketID": vehicleTicketId,
          "MstrCraneID": vehicleID,
          "MstrSiteID": siteID,
          "AssigneeIDs": assignID.replaceAll('[', '').replaceAll(']', '').replaceAll(' ', ''),
          "CraneTicketPrefix": vehicleTicketPrefix,
          "CraneTicketNo": vehicleTicketNo,
          "UserName": PreferenceUtils.getLoginUserName(),
          "UserID": PreferenceUtils.getLoginUserId(),
        };
        var response = await DioClient().post(vehicleTicketAssignURL, param);
        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message'], backgroundColor: Colors.green);

          final VehicleTicketListViewController controller = Get.put(VehicleTicketListViewController());
          controller.currentPage = 1.obs;
          if (controller.currentPage.value == 1) {
            controller.craneTicketList.clear();
          }

          if (context.mounted) {
            Navigator.pop(context);
          }

          controller.fetchVehicleNoDropdownAPICall(PreferenceUtils.getLoginSiteId());
          controller.fetchData(controller.searchController.text, controller.selectedStatus);
        } else {
          printData("some thing wrong", response['Message']);
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message']);
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      printData("crane ticket assign error", e);
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    }
  }

  @override
  void onInit() {
    super.onInit();
    fetchVehicleNoDropdownAPICall(PreferenceUtils.getLoginSiteId());
    fetchIssueCategoryDropdownAPICall('');
    fetchAssignEmployeeDropdownAPICall('');
    fetchData(searchController.text, selectedStatus);
  }
}
