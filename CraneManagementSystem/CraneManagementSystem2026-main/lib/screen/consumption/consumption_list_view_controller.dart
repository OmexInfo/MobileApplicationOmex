import 'package:fleet_management/model/common_dropdown_model.dart';
import 'package:fleet_management/model/consumption_list_model.dart';
import 'package:fleet_management/utils/constants.dart';
import 'package:fleet_management/utils/network.dart';
import 'package:fleet_management/utils/preference_utils.dart';
import 'package:fleet_management/utils/url.dart';
import 'package:fleet_management/widget/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../api/dio_client.dart';

class ConsumptionListViewController extends GetxController {
  var consumptionList = <ConsumptionData>[].obs;
  var consumptionItem = Rx<ConsumptionData?>(null);
  var isLoading = false.obs;
  var currentPage = 1.obs;
  var totalPages = 1.obs;

  final TextEditingController searchController = TextEditingController();
  var statusCode = 0.obs;

  bool snackBarShow = false;
  var craneNoListFinal = <CommonDropdownData>[].obs;

  Future<void> fetchData(String strSearch) async {
    isLoading.value = true;
    try {
      if (await Network.isConnected()) {
        Map<String, dynamic> param = {
          'UserID': PreferenceUtils.getLoginUserId(),
          'pageNumber': currentPage.toString(),
          'Search': strSearch,
          'MstrSiteID': PreferenceUtils.getLoginSiteId(),
        };
        var response = await DioClient().getQueryParam(consumptionListURL, queryParams: param);
        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          final data = response['data'];
          if (data != null && data is List) {
            if (currentPage.value == 1) {
              consumptionList.clear();
            }
            consumptionList.addAll(data.map((item) => ConsumptionData.fromJson(item)).toList());
          }
          currentPage.value++;
          totalPages.value = (response['totalPages'] ?? 1);
        } else {
          snackBarShow = true;

          if (response['StatusCode'] == 204) {
            statusCode.value = response['StatusCode'];
            consumptionList.clear();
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

  @override
  void onInit() {
    super.onInit();
    fetchVehicleNoDropdownAPICall(PreferenceUtils.getLoginSiteId());
    fetchData(searchController.text);
  }

  Future<void> deleteFinalFlueFeedingAPICall(
    int position,
  ) async {
    try {
      if (await Network.isConnected()) {
        var cunData = consumptionList[position];
        Map<String, dynamic> param = {
          "ConsumptionID": cunData.consumptionID.toString(),
          "UserID": PreferenceUtils.getLoginUserId(),
          "DeletedUser": PreferenceUtils.getLoginUserName(),
          "ConsumptionNo": cunData.consumptionPrefix.toString() + cunData.consumptionNo.toString(),
          "MstrSiteID": PreferenceUtils.getLoginSiteId(),
        };
        var response = await DioClient().post(consumptionDeleteURL, param);
        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message'], backgroundColor: Colors.green);
          final ConsumptionListViewController controller = Get.put(ConsumptionListViewController());
          controller.currentPage = 1.obs;
          if (controller.currentPage.value == 1) {
            controller.consumptionList.clear();
          }
          controller.fetchVehicleNoDropdownAPICall(PreferenceUtils.getLoginSiteId());
          controller.fetchData(controller.searchController.text);
        } else {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message']);
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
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
          'TransactionType': '',
        };
        final json = await DioClient().getQueryParam(getCraneNoURL, queryParams: params);
        CommonListResponseModel respo = CommonListResponseModel.fromJson(json);
        if (respo.statusCode == 200 && respo.status == 'OK' && respo.data != null && respo.data!.isNotEmpty) {
          craneNoListFinal.clear();
          craneNoListFinal.value = respo.data!;
        } else {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: respo.message.toString());
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    }
  }

  Future<void> fetchConsumptionDetail(String consumptionId) async {
    try {
      isLoading.value = true;
      if (await Network.isConnected()) {
        Map<String, dynamic> param = {
          'ConsumptionID': consumptionId,
        };
        var response = await DioClient().getQueryParam(consumptionViewURL, queryParams: param);
        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          final data = response['data'];
          if (data != null && data is List) {
            var item1 = ConsumptionData.fromJson(data[0]);
            consumptionItem.value = item1;
          }
        } else {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message']);
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }
}
