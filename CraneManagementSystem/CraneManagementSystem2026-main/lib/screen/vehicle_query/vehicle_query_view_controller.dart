import 'package:fleet_management/api/dio_client.dart';
import 'package:fleet_management/model/common_dropdown_model.dart';
import 'package:fleet_management/model/view_crane_query_model.dart';
import 'package:fleet_management/utils/app_utils.dart';
import 'package:fleet_management/utils/network.dart';
import 'package:fleet_management/utils/preference_utils.dart';
import 'package:fleet_management/utils/url.dart';
import 'package:fleet_management/widget/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../utils/constants.dart';

class VehicleQueryViewController extends GetxController {
  var isLoading = false.obs;
  var statusCodeResp = 0.obs;

  var vehicleQueryList = <Map<String, dynamic>>[].obs;

  var vehicleNoListFinal = <CommonDropdownData>[].obs;
  String? vehicleNoDropdownID;
  String vehicleNoDropdownText = '';
  var craneQueryData = CraneQueryData().obs;

  late TabController tabController;
  List<Tab> tabList = [
    const Tab(
      text: 'Site Info',
    ),
    Tab(
      text: '${PreferenceUtils.getTitleName()} Info',
    ),
    const Tab(
      text: 'Primary Engine',
    ),
    const Tab(text: 'Secondary Engine'),
    const Tab(
      text: 'Extra Crane Details',
    ),
    const Tab(text: 'Status'),
  ];
  bool isVehicleInfoSuccess = false;
  bool isVehicleDetailsLoading = false;
  bool snackbarShow = false;
  int currentPageIndicator = 0;

  List<String> imageUrls = [];

  @override
  void onInit() {
    super.onInit();
    fetchVehicleNoDropdownAPICall();
  }

  Future<void> fetchVehicleNoDropdownAPICall() async {
    isLoading.value = true;
    try {
      if (await Network.isConnected()) {
        final Map<String, dynamic> params = {
          'MstrSiteID': PreferenceUtils.getLoginSiteId(),
          'UserID': PreferenceUtils.getLoginUserId(),
          'TransactionID': '',
          'TransactionType': '',
        };

        final resp = await DioClient().getQueryParam(getCraneNoURL, queryParams: params);

        CommonListResponseModel model = CommonListResponseModel.fromJson(resp);

        if (model.statusCode == 200 && model.status == 'OK') {
          if (model.data != null && model.data!.isNotEmpty) {
            statusCodeResp.value = 200;

            vehicleNoListFinal.value = model.data!;
            fetchData(vehicleNoListFinal.first.value.toString());
          } else if (model.data!.isEmpty) {
            statusCodeResp.value = 204;
          }
        } else {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: model.message.toString());
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
      isLoading.value = false;
    } catch (e) {
      isLoading.value = false;
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    }
  }

  Future<void> fetchData(String vehicleId) async {
    isLoading.value = true;
    try {
      if (await Network.isConnected()) {
        Map<String, dynamic> param = {
          'MstrCraneID': vehicleId,
          'MstrSiteID': PreferenceUtils.getLoginSiteId(),
        };
        var response = await DioClient().getQueryParam(vehicleQueryURL, queryParams: param);
        printData("param", param);
        printData("response", response);

        statusCodeResp.value = response['StatusCode'];
        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          final data = response['data'];
          if (data != null && data is List) {
            craneQueryData.value = CraneQueryData.fromJson(data[0]);
          }
        } else {
          snackbarShow = true;
          statusCodeResp.value = response['StatusCode'];
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message']);
        }
      } else {
        snackbarShow = true;
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
      isLoading.value = false;
    } catch (e) {
      snackbarShow = true;
      isLoading.value = false;
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    }
  }

  Future<void> fetchDataByMachineId(String vehicleId) async {
    isLoading.value = true;
    try {
      if (await Network.isConnected()) {
        Map<String, dynamic> param = {
          'MstrCraneID': vehicleId,
        };

        var response = await DioClient().getQueryParam(vehicleQueryGetDataURL, queryParams: param);

        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          statusCodeResp.value = response['StatusCode'];
        } else {
          statusCodeResp.value = response['StatusCode'];
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message']);
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
      isLoading.value = false;
    } catch (e) {
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
      isLoading.value = false;
    }
  }
}
