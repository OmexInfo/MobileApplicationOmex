import 'package:fleet_management/model/common_dropdown_model.dart';
import 'package:fleet_management/model/expense_entry_details_model.dart';
import 'package:fleet_management/model/expense_entry_model.dart';
import 'package:fleet_management/model/expense_entry_remain_balance_model.dart';
import 'package:fleet_management/model/gst_info_response_model.dart';
import 'package:fleet_management/utils/app_utils.dart';
import 'package:fleet_management/widget/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../api/dio_client.dart';
import '../../../utils/constants.dart';
import '../../../utils/network.dart';
import '../../../utils/preference_utils.dart';
import '../../../utils/url.dart';
import '../expense_entry_view_controller.dart';

class ExpenseEntryAddController extends GetxController {
  // site name
  var siteListFinal = <CommonDropdownData>[].obs;
  String? siteDropdownID;
  String siteDropdownText = '';

  // crane name
  var craneNoList = <CommonDropdownData>[].obs;
  var craneNoDropdownID = '0'.obs;
  String craneNoDropdownText = '';
  String craneRegistrationNumber = '';

  //vendor category drop down
  String vendorCategoryDropdownText = '';
  var vendorCategoryListFinal = <CommonDropdownData>[].obs;

  String vendorCategoryDropdownErrorText = '';

  //vendor name drop down
  String? vendorNameDropdownID;
  String vendorNameDropdownText = '';
  var vendorNameListFinal = <CommonDropdownData>[].obs;
  String vendorNameDropdownErrorText = '';

  String expenseEntryId = '0';
  String expenseEntryDetailsId = '';
  String expenseEntryPrefix = '';

  String vehicleDropdownErrorText = '';
  String siteDropdownErrorText = '';
  String expEntryReqDtErrorText = '';
  String remarksErrorText = '';
  String expNotesErrorText = '';
  String base64String = '';
  String? extension = '';

  var isAppliedIgst = false.obs;
  var isAppliedCgst = false.obs;
  var isAppliedSgst = false.obs;

  //expense amount expenseAmount
  String expenseAmountErrorText = '';
  final TextEditingController expenseAmountController = TextEditingController();

  //igst amount igstAmount
  String igstAmountErrorText = '';
  final TextEditingController igstAmountController = TextEditingController();
  final TextEditingController igstPercentController = TextEditingController();

  //cgst amount cgstAmount
  String cgstAmountErrorText = '';
  final TextEditingController cgstAmountController = TextEditingController();
  final TextEditingController cgstPercentController = TextEditingController();

  //sgst amount sgstAmount
  String sgstAmountErrorText = '';
  final TextEditingController sgstAmountController = TextEditingController();
  final TextEditingController sgstPercentController = TextEditingController();

  //net amount netAmount
  String netAmountErrorText = '';
  final TextEditingController netAmountController = TextEditingController();

  //head name
  String expHeadNameErrorText = '';

  var headNameListFinal = <CommonDropdownData>[].obs;

  String headNameDropdownText = '';
  String? headNameDropdownID;

  //border color
  Color borderColor = Colors.black;

  // Invoice
  final TextEditingController invoiceController = TextEditingController();
  String invoiceErrorText = '';
  String invoiceText = '';

  // GST
  final TextEditingController gstNoController = TextEditingController();
  RxString gstNoErrorText = ''.obs;

  var isEditable = false;
  var isExpenseEntryView = false;

  final TextEditingController docNameController = TextEditingController();
  final TextEditingController expEntryDtController = TextEditingController();
  final TextEditingController remarksController = TextEditingController();
  final TextEditingController expenseDetailsNotesController = TextEditingController();

  var expEntryAddList = <ExpenseEntryDetails>[].obs;
  var gstInfoList = GSTData().obs;

  var isLoading = false.obs;
  var isDisable = true;
  var isActiveAddBtn = true;
  var totalRemainNew = 0.0.obs;

  Rx<String> expenseEntryNo = Rx<String>('');
  Rx<String> totalAdvBalView = Rx<String>('');
  Rx<String> totalRemBalView = Rx<String>('');
  Rx<String> isApproved = Rx<String>('');
  Rx<String> approveRemarks = Rx<String>('');
  Rx<String> unApproveRemarks = Rx<String>('');
  Rx<String> approvedDate = Rx<String>('');
  Rx<String> remainAdvanceBal = Rx<String>('0.0');
  Rx<String> totalAdvanceBal = Rx<String>('0.0');
  bool snackBarShow = false;
  var statusCode = 0;

  ExpenseEntryAddController(String expEntId, String operation) {
    expenseEntryId = expEntId;
    if (operation == "view") {
      isExpenseEntryView = true;
    } else if (operation == "edit") {
      isEditable = true;
    }
  }

  @override
  void onInit() {
    super.onInit();
    if (isExpenseEntryView) {
      fetchExpenseEntryById();
    } else {
      callAllOther();
    }
  }

  Future<void> callAllOther() async {
    if (!isEditable) {
      _fetchSiteNameAPICall().then((result) {
        if (result) {
          fetchCraneNoAPICall(siteDropdownID ?? '0');
        }
      });
    }
    if (isEditable && expenseEntryId != '0' && expenseEntryId != '') {
      fetchExpenseEntryById();
    }

    _getExpenseHeadNameAPICall().then((result) {
      if (result) {
        _getVendorCategoryData();
        getVendorNameAPICall();
      }
    });
  }

  Future<double> getRemainBalance() async {
    if (await Network.isConnected()) {
      isLoading.value = true;
      Map<String, dynamic> param = {
        'SiteID': PreferenceUtils.getLoginSiteId(),
        'CraneID': craneNoDropdownID.value,
        'ExpenseEntryID': expenseEntryId
      };
      printData("getRemainBalance param", param);
      var json = await DioClient().getQueryParam(getExpenseEntryRemainingBalance, queryParams: param);
      printData("getRemainBalance json", json);
      ExpenseEntryRemainBalanceModel response = ExpenseEntryRemainBalanceModel.fromJson(json);
      if (response.statusCode == 200 && response.status == 'OK') {
        return response.remainingAdvanceBalance;
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: response.message);
        return 0;
      }
    } else {
      snackBarShow = true;
      isLoading.value = false;
      CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      return 0;
    }
  }

  Future<void> getGstNumberByVendorID(String vendorId) async {
    try {
      if (await Network.isConnected()) {
        isLoading.value = true;

        Map<String, dynamic> param = {
          'VendorID': vendorId,
          'ExpenseHeadID': headNameDropdownID,
          'CompanyID': PreferenceUtils.getCompanyID()
        };
        var json = await DioClient().getQueryParam(getGstInfo, queryParams: param);
        GstInfoResponseModel response = GstInfoResponseModel.fromJson(json);
        if (response.statusCode == 200 && response.status == 'OK') {
          var data = response.data[0];
          gstInfoList.value = data;

          isAppliedIgst.value = data.isIGSTApplied;
          isAppliedSgst.value = data.isSGSTApplied;
          isAppliedCgst.value = data.isCGSTApplied;

          gstNoController.text = data.vendorGSTIN;

          igstPercentController.text = data.igst;
          cgstPercentController.text = data.cgst;
          sgstPercentController.text = data.sgst;
        } else if (response.statusCode == 204) {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response.message, backgroundColor: Colors.red);
        }
      } else {
        snackBarShow = true;
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      snackBarShow = true;
      printData("message", e);
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchExpenseEntryById() async {
    try {
      if (await Network.isConnected()) {
        isLoading.value = true;

        Map<String, dynamic> param = {'ExpenseEntryID': expenseEntryId};

        var json = await DioClient().getQueryParam(getexpenseentrybyid, queryParams: param);

        ExpenseEntryResponseModel response = ExpenseEntryResponseModel.fromJson(json, "data");
        statusCode = response.statusCode;
        if (response.statusCode == 200 && response.status == 'OK') {
          snackBarShow = true;

          totalAdvanceBal.value = response.totalAdvanceBalance;
          remainAdvanceBal.value = response.remainingAdvanceBalance;

          var list = response.data;
          if (list != null && list.isNotEmpty) {
            var data = list[0];
            expenseEntryPrefix = data.expenseEntryPrefix;
            expenseEntryNo.value = data.expenseEntryNo;
            craneNoDropdownID.value = data.craneID;
            craneNoDropdownText = data.craneRegistrationNumber;
            expEntryDtController.text = data.expenseEntryDate;
            remarksController.text = data.remarks;
            siteDropdownText = data.siteName;
            siteDropdownID = data.siteID;

            craneRegistrationNumber = data.craneRegistrationNumber;
            isApproved.value = data.isApproved;
            approveRemarks.value = data.approveRemarks;
            unApproveRemarks.value = data.unApproveRemarks;
            approvedDate.value = data.approvedDate ?? '';

            CommonDropdownData newCrane = CommonDropdownData(text: data.craneRegistrationNumber, value: data.craneID);
            craneNoList.clear();
            craneNoList.add(newCrane);

            newCrane = CommonDropdownData(text: data.siteName, value: data.siteID);
            siteListFinal.clear();
            siteListFinal.add(newCrane);


            getExpEntryDetailsListAPICall(expenseEntryId);
          }
        } else if (response.statusCode == 204) {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response.message, backgroundColor: Colors.red);
        }
      } else {
        snackBarShow = true;
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      snackBarShow = true;
      printData("message", e);
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    }
  }

  Future<void> fetchCraneNoAPICall(String siteId) async {
    try {
      if (await Network.isConnected()) {
        final Map<String, dynamic> params = {
          'MstrSiteID': siteId,
          'UserID': PreferenceUtils.getLoginUserId(),
          'TransactionID': '',
          'TransactionType': '',
        };
        final res = await DioClient().getQueryParam(getCraneNumberFromView, queryParams: params);
        printData("resese", res);
        CommonListResponseModel model = CommonListResponseModel.fromJson(res);
        if (model.statusCode == 200 && model.status == 'OK') {
          craneNoList.value = model.data!;
        } else {
          CustomSnackBarHelper.showGetXCustomSnackBar(
              message: 'There is no crane available at this site. Please contact the administrator.');
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      printData("message", e);
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    }
  }

  Future<bool> _fetchSiteNameAPICall() async {
    try {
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
          CustomSnackBarHelper.showGetXCustomSnackBar(
              message: 'There is no site & crane available for expense entry. Please contact the administrator.');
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
    }
  }

  Future<bool> _getExpenseHeadNameAPICall() async {
    try {
      if (await Network.isConnected()) {
        final json = await DioClient().getQueryParam(getExpenseHeadName);
        CommonListResponseModel response = CommonListResponseModel.fromJson(json);
        if (response.statusCode == 200 && response.status == 'OK') {
          headNameListFinal.value = response.data!;
          return true;
        } else {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response.message.toString());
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
    }
  }

  Future<void> _getVendorCategoryData() async {
    try {
      vendorCategoryListFinal.add(CommonDropdownData(text: "Goods", value: "Goods"));
      vendorCategoryListFinal.add(CommonDropdownData(text: "Services", value: "Services"));
    } catch (e) {
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    }
  }

  Future<void> getVendorNameAPICall() async {
    try {
      if (await Network.isConnected()) {
        final json = await DioClient().getQueryParam(getVendor);
        CommonListResponseModel response = CommonListResponseModel.fromJson(json);
        if (response.statusCode == 200 && response.status == 'OK') {
          if (response.data != null) {
            vendorNameListFinal.value = response.data!;
          }
        } else {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response.message ?? '');
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      printData("message", e);
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    }
  }

  Future<void> insertFinalExpenseEntryAPICall() async {
    try {
      isLoading.value = true;
      if (await Network.isConnected()) {
        Map<String, dynamic> param = {
          "ExpenseEntryID": expenseEntryId == '0' ? "0" : expenseEntryId,
          "ExpenseEntryPrefix": expenseEntryPrefix,
          "ExpenseEntryNo": expenseEntryNo.value,
          "SiteID": siteDropdownID,
          "CraneID": craneNoDropdownID.value,
          "ExpenseEntryDate": expEntryDtController.text,
          "Remarks": remarksController.text,
          "UserID": PreferenceUtils.getLoginUserId(),
          "UserName": PreferenceUtils.getLoginUserName(),
          "FinancialYear": PreferenceUtils.getLoginFinancialYear(),
          "YearID": PreferenceUtils.getLoginFinancialYearID(),
        };
        var response = await DioClient().post(expenseEntrySaveOrEdit, param);
        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message'], backgroundColor: Colors.green);

          final ExpenseEntryViewController controller = Get.put(ExpenseEntryViewController());
          controller.currentPage = 1.obs;
          expenseEntryId = response['insertedExpenseEntryID'];
          /*getRemainBalance().then((value) {
            remainAdvanceBal.value = value.toString();
          });*/
        } else {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message']);
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      printData("message", e);
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteExpenseListAPICall(int index) async {
    var item = expEntryAddList[index];
    try {
      isLoading.value = true;
      if (await Network.isConnected()) {
        Map<String, dynamic> param = {
          "ExpenseEntryDetailsID": item.expenseEntryDetailsID,
          "ExpenseEntryID": item.expenseEntryID,
          "ExpenseHeadID": item.expenseHeadID,
          "ExpenseHeadName": item.expenseHeadName,
          "ExpenseAmount": item.expenseAmount,
          "IGSTAmount": item.igstAmount,
          "CGSTAmount": item.cgstAmount,
          "SGSTAmount": item.sgstAmount,
          "NetAmount": item.netAmount,
          "Notes": item.notes,
          "UserID": PreferenceUtils.getLoginUserId(),
          "GSTNO": item.gstNo,
          "InvoiceNo": item.invoiceNo,
          "BillOfCopy": item.billOfCopy,
          "BillOfCopyExt": item.billOfCopyExt,
          "VendorID": item.vendorID,
          "VendorName": item.vendorName,
          "VendorCategory": item.vendorCategory,
        };
        var response = await DioClient().post(deleteExpenseEntryDetails, param);
        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message'], backgroundColor: Colors.green);
          remainAdvanceBal.value = (double.parse(remainAdvanceBal.value) + double.parse(item.netAmount)).toString();
          getExpEntryDetailsListAPICall(item.expenseEntryID);
        } else {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message']);
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      printData("message", e);
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  String handleEmpty(String value) => value.isEmpty ? "0.00" : value;

  Future<bool> expenseEntryDetailsSaveOrEditAPI() async {
    try {
      isLoading.value = true;
      if (await Network.isConnected()) {
        Map<String, dynamic> param = {
          "ExpenseEntryDetailsID": expenseEntryDetailsId == '' ? "0" : expenseEntryDetailsId,
          "ExpenseEntryID": expenseEntryId,
          "ExpenseHeadID": headNameDropdownID ?? '',
          "ExpenseAmount": handleEmpty(expenseAmountController.text),
          "IGSTAmount": handleEmpty(igstAmountController.text),
          "CGSTAmount": handleEmpty(cgstAmountController.text),
          "SGSTAmount": handleEmpty(sgstAmountController.text),
          "NetAmount": handleEmpty(netAmountController.text),
          "Notes": expenseDetailsNotesController.text,
          "InvoiceNo": invoiceController.text,
          "VendorID": vendorNameDropdownID ?? '',
          "VendorCategory": vendorCategoryDropdownText,
          "GSTNO": gstNoController.text,
          "UserID": PreferenceUtils.getLoginUserId(),
          "BillOfCopy": base64String,
          "BillOfCopyExt": extension ?? '',
        };
        var response = await DioClient().post(expenseEntryDetailsSaveOrEdit, param);
        printData("response", response);
        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message'], backgroundColor: Colors.green);
          expenseEntryDetailsId = '0';
          remainAdvanceBal.value = response['data']['RemainingAdvanceBalance'] ?? '0';
          getExpEntryDetailsListAPICall(headNameDropdownID ?? '');
        } else {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message']);
        }
        isLoading.value = false;
        return true;
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
        isLoading.value = false;
        return false;
      }
    } catch (e) {
      isLoading.value = false;
      printData("message", e);
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
      return false;
    }
  }

  Future<void> getExpEntryDetailsListAPICall(String expenseEntryID) async {
    try {
      if (await Network.isConnected()) {
        isLoading.value = true;

        Map<String, dynamic> param = {
          'ExpenseEntryID': expenseEntryId,
        };

        var resp = await DioClient().getQueryParam(getExpenseEntryDetailsById, queryParams: param);
        ExpenseEntryDetailsResponseModel model = ExpenseEntryDetailsResponseModel.fromJson(resp);
        expEntryAddList.clear();

        if (model.statusCode == 200 && model.status == 'OK' && model.data.isNotEmpty) {
          expEntryAddList.value = model.data;

          for (var tot in expEntryAddList) {
            totalRemainNew.value = totalRemainNew.value + double.parse(tot.netAmount);
          }

          /* for (var tot in expEntryAddList.skip(1)) {
            totalRemainNew.value = totalRemainNew.value + double.parse(tot.netAmount);
          }
          if (!isExpenseEntryView) {
            remainAdvanceBal.value = (double.parse(remainAdvanceBal.value) - totalRemainNew.value).toString();
          }*/
        } else {
          printData("ExpenseEntryDetails resp", resp);
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      printData("message", e);
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }
}
