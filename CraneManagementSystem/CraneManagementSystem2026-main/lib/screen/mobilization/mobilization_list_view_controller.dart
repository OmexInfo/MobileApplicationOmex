import 'package:fleet_management/api/dio_client.dart';
import 'package:fleet_management/model/mobilization_list_model.dart';
import 'package:fleet_management/utils/app_utils.dart';
import 'package:fleet_management/utils/constants.dart';
import 'package:fleet_management/utils/network.dart';
import 'package:fleet_management/utils/preference_utils.dart';
import 'package:fleet_management/utils/url.dart';
import 'package:fleet_management/widget/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../model/common_dropdown_model.dart';

class MobilizationListViewController extends GetxController {
  var mobilizationList = <MobilizationData>[].obs;
  var isLoading = false.obs;
  var currentPage = 1.obs;
  var totalPages = 1.obs;
  final TextEditingController searchController = TextEditingController();
  var statusCode = 0.obs;

  bool snackbarShow = false;

  RxList vehicleNoListFinal = [].obs;
  var vehicleNoSearchList = <CommonDropdownData>[].obs;

  List<dynamic> siteToListFinal = [].obs;
  List<Map<String, dynamic>> siteToSearchList = [];

  Future<void> fetchData(String strSearch) async {
    try {
      if (await Network.isConnected()) {
        isLoading.value = true;

        Map<String, dynamic> param = {
          'pageNumber': currentPage.toString(),
          'Search': strSearch,
          'UserID': PreferenceUtils.getLoginUserId(),
          'SiteID': PreferenceUtils.getLoginSiteId(),
        };

        var json = await DioClient().getQueryParam(mobilizationListURL, queryParams: param);
        MobilizationResponseModel response = MobilizationResponseModel.fromJson(json);
        if (response.statusCode == 200 && response.status == 'OK') {
          final data = response.data;
          if (data != null && data.isNotEmpty) {
            mobilizationList.clear();
            mobilizationList.addAll(data);
          }
          currentPage.value++;
          totalPages.value = (response.totalPages ?? 1);
        } else {
          snackbarShow = true;
          statusCode.value = response.statusCode!;
          if (response.statusCode == 204) {
            mobilizationList.clear();
          } else if (response.statusCode != 204) {
            CustomSnackBarHelper.showGetXCustomSnackBar(message: response.message.toString());
          }
        }
      } else {
        snackbarShow = true;
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      snackbarShow = true;
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
      printData("error", e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchVehicleNoDropdownAPICall() async {
    try {
      if (await Network.isConnected()) {
        final Map<String, dynamic> params = {
          'MstrSiteID': PreferenceUtils.getLoginSiteId(),
          'UserID': PreferenceUtils.getLoginUserId(),
          'TransactionID': '0',
          'TransactionType': 'mobilization',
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

  Future<void> fetchSiteNameToAPICall(String siteID) async {
    try {
      if (await Network.isConnected()) {
        final Map<String, dynamic> params = {
          'UserID': PreferenceUtils.getLoginUserId(),
          'LoginSiteID': siteID,
        };

        final response = await DioClient().getQueryParam(mobilizationToSiteURL, queryParams: params);

        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          siteToListFinal.assignAll(response['data']);

          siteToSearchList.clear();
          List<dynamic> data = response['data'];
          siteToSearchList.addAll(data.map((item) {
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
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
      printData("error", e);
    }
  }

  Future<void> receivedMachineAPIData(BuildContext context, int position, String remark, String endDate) async {
    try {
      isLoading.value = true;
      var mobiItem = mobilizationList[position];
      if (await Network.isConnected()) {
        final Map<String, dynamic> params = {
          'MobilizationID': mobiItem.mobilizationID.toString(),
          'CraneRegistrationNumber': mobiItem.craneRegistrationNumber.toString(),
          'MstrToSiteName': mobiItem.mstrToSiteName.toString(),
          'Createdby': mobiItem.createdBy.toString(),
          'MobilizationNo': mobiItem.mobilizationNo.toString(),
          'MobilizationPrefix': mobiItem.mobilizationPrefix.toString(),
          'ReceiveRemarks': remark,
          'IsReceived': 'True',
          'MstrToSiteID': mobiItem.mstrToSiteID.toString(),
          'MstrFromSiteID': mobiItem.mstrFromSiteID.toString(),
          'MstrFromSiteName': mobiItem.mstrFromSiteName.toString(),
          'MstrCraneID': mobiItem.mstrCraneID.toString(),
          'MovementEndDate': endDate
        };

        final response = await DioClient().post(mobilizationReceivedURL, params);

        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          if (context.mounted) {
            Navigator.pop(context);
          }

          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message'], backgroundColor: Colors.green);

          currentPage = 1.obs;
          if (currentPage.value == 1) {
            mobilizationList.clear();
          }
          fetchData(searchController.text);
        } else {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message']);
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
      printData("error", e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteFinalMachineReLocationAPICall(
    int position,
  ) async {
    try {
      isLoading.value = true;
      if (await Network.isConnected()) {
        var mobiItem = mobilizationList[position];
        Map<String, dynamic> param = {
          "MobilizationID": mobiItem.mobilizationID,
          "UserID": PreferenceUtils.getLoginUserId(),
          "DeletedUser": mobiItem.userName,
          "MobilizationNo": mobiItem.mobilizationPrefix.toString() + mobiItem.mobilizationNo.toString(),
          "MstrCraneID": mobiItem.mstrCraneID.toString(),
          "MstrSiteID": mobiItem.mstrFromSiteID.toString(),
          "MstrToSiteID": mobiItem.mstrToSiteID.toString(),
        };

        printData("param", param);

        var response = await DioClient().post(mobilizationDeleteURL, param);
        printData("response", response);

        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message'], backgroundColor: Colors.green);

          final MobilizationListViewController controller = Get.put(MobilizationListViewController());
          controller.currentPage = 1.obs;
          if (controller.currentPage.value == 1) {
            controller.mobilizationList.clear();
          }

          controller.fetchVehicleNoDropdownAPICall();
          controller.fetchSiteNameToAPICall(PreferenceUtils.getLoginSiteId());

          controller.fetchData(searchController.text);
        } else {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message']);
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
      printData("error", e);
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onInit() {
    super.onInit();
    fetchVehicleNoDropdownAPICall();
    fetchSiteNameToAPICall(PreferenceUtils.getLoginSiteId());
    fetchData(searchController.text);
  }
}
