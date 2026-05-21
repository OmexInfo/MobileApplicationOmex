import 'package:fleet_management/api/dio_client.dart';
import 'package:fleet_management/model/common_dropdown_model.dart';
import 'package:fleet_management/utils/app_utils.dart';
import 'package:fleet_management/utils/constants.dart';
import 'package:fleet_management/utils/network.dart';
import 'package:fleet_management/utils/preference_utils.dart';
import 'package:fleet_management/utils/url.dart';
import 'package:fleet_management/widget/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../model/crane_activity_list_model.dart';

class VehicleActivityListViewController extends GetxController {
  var craneActivityList = <CraneActivityListModel>[].obs;
  var craneActivityByIdList = <CraneActivityListModel>[].obs;
  var isGetById = false.obs;

  var isLoading = false.obs;
  var currentPage = 1.obs;
  var totalPages = 1.obs;
  TextEditingController searchController = TextEditingController();
  var statusCode = 0;

  bool snackbarShow = false;
  var craneNoListFinal = <CommonDropdownData>[].obs;

  Future<void> fetchData(String strSearch) async {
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
            craneActivityList.clear();
            craneActivityList.addAll(data.map((item) => CraneActivityListModel.fromJson(item)).toList());
          }
          currentPage.value++;
          totalPages.value = (response['totalPages'] ?? 1);
        } else {
          snackbarShow = true;
          statusCode = response['StatusCode'];
          if (response['StatusCode'] == 204) {
            craneActivityList.clear();
          } else if (response['StatusCode'] != 204) {
            CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message']);
            printData("else", response['Message']);
          }
        }
      } else {
        snackbarShow = true;
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      snackbarShow = true;
      printData("error", e);
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteFinalMachineActivityAPICall(
    String vehicleActivityId,
    String userName,
    String no,
  ) async {
    try {
      if (await Network.isConnected()) {
        Map<String, dynamic> param = {
          "CraneActivityID": vehicleActivityId,
          "UserID": PreferenceUtils.getLoginUserId(),
          "DeletedUser": userName,
          "CraneActivityNo": no,
          "MstrSiteID": PreferenceUtils.getLoginSiteId(),
        };

        var response = await DioClient().post(vehicleActivityDeleteURL, param);

        final VehicleActivityListViewController controller = Get.put(VehicleActivityListViewController());
        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message'], backgroundColor: Colors.green);
          printData("else", response['Message']);

          controller.currentPage = 1.obs;
          if (controller.currentPage.value == 1) {
            controller.craneActivityList.clear();
          }
          controller.fetchVehicleNoDropdownAPICall(PreferenceUtils.getLoginSiteId());
          controller.fetchData(searchController.text);
        } else {
          if (response['StatusCode'] == 204) {
            controller.craneActivityList.clear();
          } else {
            CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message']);
          }
          printData("else", response['Message']);
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      printData("error", e);
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    }
  }

  Future<void> fetchVehicleNoDropdownAPICall(String siteId) async {
    try {
      if (await Network.isConnected()) {
        final Map<String, dynamic> params = {
          'MstrSiteID': siteId,
          'UserID': PreferenceUtils.getLoginUserId(),
          'TransactionID': '',
          'TransactionType': 'craneactivity',
        };
        final json = await DioClient().getQueryParam(getCraneNoURL, queryParams: params);
        CommonListResponseModel response = CommonListResponseModel.fromJson(json);
        if (response.statusCode == 200 && response.status == 'OK' && response.data!.isNotEmpty) {
          craneNoListFinal.value = response.data!;
        } else {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response.message.toString());
          printData("else", response.message.toString());
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      printData("error", e);
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    }
  }

  Future<void> fetchCraneActivityByID(String vehicleActivityId) async {
    try {
      isLoading.value = true;

      if (await Network.isConnected()) {
        Map<String, dynamic> param = {
          'CraneActivityID': vehicleActivityId,
        };

        var response = await DioClient().getQueryParam(vehicleActivityViewURL, queryParams: param);

        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          craneActivityByIdList.clear();
          final data = response['data'];
          if (data != null && data is List) {
            craneActivityByIdList.addAll(data.map((item) => CraneActivityListModel.fromJson(item)).toList());

            isGetById.value = true;
          }
        } else {
          printData("else", response['Message']);
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message']);
          isGetById.value = false;
        }
      } else {
        isGetById.value = false;
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      isGetById.value = false;
      printData("error", e);
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onInit() {
    super.onInit();
    fetchVehicleNoDropdownAPICall(PreferenceUtils.getLoginSiteId());
    fetchData(searchController.text);
  }
}
