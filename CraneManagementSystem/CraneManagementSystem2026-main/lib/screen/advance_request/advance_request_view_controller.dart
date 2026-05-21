import 'package:fleet_management/model/common_dropdown_model.dart';
import 'package:fleet_management/utils/app_utils.dart';
import 'package:fleet_management/utils/constants.dart';
import 'package:fleet_management/utils/network.dart';
import 'package:fleet_management/utils/preference_utils.dart';
import 'package:fleet_management/utils/url.dart';
import 'package:fleet_management/widget/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../api/dio_client.dart';

class AdvanceRequestViewController extends GetxController {
  var advanceReqList = <Map<String, dynamic>>[].obs;
  var isLoading = false.obs;
  var currentPage = 1.obs;
  var totalPages = 1.obs;
  final TextEditingController searchController = TextEditingController();
  var statusCode = 0;

  bool snackBarShow = false;

  RxList vehicleNoListFinal = [].obs;

  @override
  void onInit() {
    super.onInit();
    fetchAdvanceReqList(searchController.text);
    fetchVehicleNoDropdownAPICall();
  }

  Future<void> fetchVehicleNoDropdownAPICall() async {
    try {
      if (await Network.isConnected()) {
        final Map<String, dynamic> params = {
          'MstrSiteID': PreferenceUtils.getLoginSiteId(),
          'UserID': PreferenceUtils.getLoginUserId(),
          'TransactionID': '',
          'TransactionType': '',
        };

        final json = await DioClient().getQueryParam(getCraneNoURL, queryParams: params);
        CommonListResponseModel response = CommonListResponseModel.fromJson(json);
        if (response.statusCode == 200 && response.status == 'OK' && response.data != null) {
          vehicleNoListFinal.value = response.data!;
        } else {
          if (response.statusCode != 204) {
            CustomSnackBarHelper.showGetXCustomSnackBar(message: response.message ?? '');
          }
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
      printData("error", e);
    }
  }

  Future<void> fetchAdvanceReqList(String strSearch) async {
    try {
      if (await Network.isConnected()) {
        isLoading.value = true;
        Map<String, dynamic> param = {
          'UserID': PreferenceUtils.getLoginUserId(),
          'pageNumber': currentPage.toString(),
          'Search': strSearch,
          'MstrSiteID': PreferenceUtils.getLoginSiteId(),
        };
        printData("param", param);
        var response = await DioClient().getQueryParam(getAdvanceRequestList, queryParams: param);
        printData("response", response);
        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          final data = response['data'];
          if (data != null && data is List) {
            advanceReqList.clear();
            advanceReqList.addAll(data.cast<Map<String, dynamic>>());
          }
          currentPage.value++;
          totalPages.value = (response['totalPages'] ?? 1);
        } else {
          snackBarShow = true;
          // Handle error

          statusCode = response['StatusCode'];
          if (response['StatusCode'] == 204) {
            if (currentPage.value == 1) {
              advanceReqList.clear();
            }
          } else {
            CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message']);
          }
        }
      } else {
        snackBarShow = true;
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      snackBarShow = true;
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteAdvanceReq(String advReqId, String advReqPrefix, String advReqCode, String userName) async {
    try {
      if (await Network.isConnected()) {
        isLoading.value = true;

        Map<String, dynamic> param = {
          'AdvanceRequestID': advReqId,
          'AdvanceRequestPrefix': advReqPrefix,
          'AdvanceRequestNo': advReqCode,
          'UserID': PreferenceUtils.getLoginUserId(),
          'UserName': userName,
        };

        var response = await DioClient().post(deleteAdvanceRequest, param);

        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message'], backgroundColor: Colors.green);
        } else {
          snackBarShow = true;
          statusCode = response['StatusCode'];
          if (response['StatusCode'] == 204) {
          } else {
            CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message']);
          }
        }
      } else {
        snackBarShow = true;
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      snackBarShow = true;
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> advanceReqConfirmation(
      String advReqId, String advReqPrefix, String advReqCode, String userName, String status, String remarks) async {
    try {
      if (await Network.isConnected()) {
        isLoading.value = true;
        Map<String, dynamic> param = {
          'AdvanceRequestID': advReqId,
          'AdvanceRequestPrefix': advReqPrefix,
          'AdvanceRequestNo': advReqCode,
          'UserName': userName,
          'UserID': PreferenceUtils.getLoginUserId(),
          'Status': status,
          'Remarks': remarks,
        };
        var response = await DioClient().post(advanceRequestConfirmation, param);
        printData("advanceReqConfirmation", response);

        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message'], backgroundColor: Colors.green);
        } else {
          snackBarShow = true;
          statusCode = response['StatusCode'];
          if (response['StatusCode'] == 204) {
          } else {
            CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message']);
          }
        }
      } else {
        snackBarShow = true;
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      printData("advanceReqConfirmation" "errpor", e);
      snackBarShow = true;
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }
}
