import 'package:fleet_management/model/common_dropdown_model.dart';
import 'package:fleet_management/model/expense_entry_model.dart';
import 'package:fleet_management/utils/app_utils.dart';
import 'package:fleet_management/utils/constants.dart';
import 'package:fleet_management/utils/network.dart';
import 'package:fleet_management/utils/preference_utils.dart';
import 'package:fleet_management/utils/url.dart';
import 'package:fleet_management/widget/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../api/dio_client.dart';

class ExpenseEntryViewController extends GetxController {
  var expenseEntryList = <ExpenseEntryData>[].obs;

  var isLoading = false.obs;
  var currentPage = 1.obs;
  var totalPages = 1.obs;
  final TextEditingController searchController = TextEditingController();
  var statusCode = 0;

  bool snackBarShow = false;
  var siteListFinal = <CommonDropdownData>[].obs;
  String? siteDropdownID;

  @override
  void onInit() {
    super.onInit();
    getExpenseEntryListAPI(searchController.text, false);
  }

  Future<bool> fetchSiteNameAPICall() async {
    try {
      isLoading.value = true;
      if (await Network.isConnected()) {
        final Map<String, dynamic> params = {
          'UserID': PreferenceUtils.getLoginUserId(),
          'MstrSiteID': PreferenceUtils.getLoginSiteId(),
        };

        final res = await DioClient().getQueryParam(getSiteNameFromView, queryParams: params);

        CommonListResponseModel model = CommonListResponseModel.fromJson(res);

        if (model.statusCode == 200 && model.status == 'OK' && model.data != null && model.data!.isNotEmpty) {
          siteListFinal.value = model.data!;
          siteDropdownID = siteListFinal.first.value;
          return true;
        } else {
          if (model.statusCode == 204) {
            siteListFinal.clear();
          } else {
            CustomSnackBarHelper.showGetXCustomSnackBar(message: model.message ?? '');
          }
          return false;
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
        return false;
      }
    } catch (e) {
      printData("message", e);
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getExpenseEntryListAPI(String strSearch, bool isFromDeleteOrRefresh) async {
    try {
      if (await Network.isConnected()) {
        isLoading.value = true;

        Map<String, dynamic> param = {
          'UserID': PreferenceUtils.getLoginUserId(),
          'pageNumber': isFromDeleteOrRefresh ? "1" : currentPage.toString(),
          'Search': strSearch,
          'MstrSiteID': PreferenceUtils.getLoginSiteId(),
        };
        printData("param", param);

        var json = await DioClient().getQueryParam(getExpenseEntryList, queryParams: param);

        ExpenseEntryResponseModel response = ExpenseEntryResponseModel.fromJson(json, "data");
        if (response.statusCode == 200 && response.status == 'OK') {
          final data = response.data;
          if (data != null && data.isNotEmpty) {
            expenseEntryList.clear();
            expenseEntryList.value = data;
            currentPage.value++;
            totalPages.value = response.totalPages;
          }
        } else {
          snackBarShow = true;
          statusCode = response.statusCode;
          if (response.statusCode == 204) {
            expenseEntryList.clear();
          } else {
            CustomSnackBarHelper.showGetXCustomSnackBar(message: response.message);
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

  Future<bool> deleteExpenseEntryApi(String expEntryID, String expEntryPrefix, String expEntryNo, String userName) async {
    try {
      if (await Network.isConnected()) {
        isLoading.value = true;

        Map<String, dynamic> param = {
          'ExpenseEntryID': expEntryID,
          'ExpenseEntryPrefix': expEntryPrefix,
          'ExpenseEntryNo': expEntryNo,
          'UserID': PreferenceUtils.getLoginUserId(),
          'UserName': userName
        };

        var response = await DioClient().post(deleteExpenseEntry, param);
        printData("Delete Data", response);
        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message'], backgroundColor: Colors.green);
          return true;
        } else {
          snackBarShow = true;
          statusCode = response['StatusCode'];
          if (response['StatusCode'] == 204) {
          } else {
            CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message']);
          }
          return false;
        }
      } else {
        snackBarShow = true;
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
        return false;
      }
    } catch (e) {
      snackBarShow = true;
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> expEntryConfirmation(
      String expEntryId, String expEntryPrefix, String expEntryNo, String userName, String status, String remarks, int pos) async {
    try {
      if (await Network.isConnected()) {
        isLoading.value = true;
        Map<String, dynamic> param = {
          'ExpenseEntryID': expEntryId,
          'ExpenseEntryPrefix': expEntryPrefix,
          'ExpenseEntryNo': expEntryNo,
          'UserID': PreferenceUtils.getLoginUserId(),
          'UserName': userName,
          'Status': status,
          'Remarks': remarks,
        };

        var response = await DioClient().post(expenseEntryConfirmation, param);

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
}
