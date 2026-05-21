import 'package:fleet_management/model/advance_request_model.dart';
import 'package:fleet_management/model/common_dropdown_model.dart';
import 'package:fleet_management/utils/app_utils.dart';
import 'package:fleet_management/widget/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../api/dio_client.dart';
import '../../../utils/constants.dart';
import '../../../utils/network.dart';
import '../../../utils/preference_utils.dart';
import '../../../utils/url.dart';
import '../advance_request_view_controller.dart';

class AdvanceRequestAddController extends GetxController {
  var isLoading = false.obs;
  var isDisable = true;
  var isEditable = false;
  var isDetailsUpdate = false;
  var isActiveAddBtn = true;

  var craneNoListFinal = <CommonDropdownData>[].obs;
  String vehicleNoDropdownText = '';
  String craneDropdownErrorText = '';
  String? craneNoDropdownID = '';

  var siteListFinal = <CommonDropdownData>[].obs;
  String siteDropdownText = '';
  String siteDropdownErrorText = '';
  var siteDropdownID = ''.obs;

  String advanceRequestId = '';
  String advanceRequestDetailsId = '';
  String advReqDtErrorText = '';

  String expAmountErrorText = '';
  String expNotesErrorText = '';
  String base64String = '';
  String? extension = '';

  //head name
  String expHeadNameErrorText = '';
  var headNameListFinal = <CommonDropdownData>[].obs;
  String headNameDropdownText = '';
  String? headNameDropdownID;

  // remark
  final TextEditingController remarkController = TextEditingController();
  String remarksErrorText = '';

  Color borderColor = Colors.black;

  final TextEditingController docNameController = TextEditingController();
  final TextEditingController docName = TextEditingController();

  final TextEditingController advReqDtController = TextEditingController();

  final TextEditingController advReqNoController = TextEditingController();

  final TextEditingController expDetailsAmountController = TextEditingController();
  final TextEditingController expenseDetailsNotesController = TextEditingController();

  var advReqAddList = <Map<String, dynamic>>[].obs;

  bool snackBarShow = false;
  var statusCode = 0;

  Rx<String> approveDate = Rx<String>('');

  Rx<String> advanceRequestNo = Rx<String>('');

  Rx<String> craneRegistrationNumber = Rx<String>('');
  Rx<String> isApproved = Rx<String>('');
  Rx<String> approveRemarks = Rx<String>('');
  Rx<String> unApproveRemarks = Rx<String>('');
  Rx<String> approvedDate = Rx<String>('');
  Rx<String> advanceRequestPrefix = Rx<String>('');

  AdvanceRequestAddController(String advReqId, String opration1) {
    advanceRequestId = advReqId;
    if (opration1 == 'edit') {
      isEditable = true;
    }
  }

  @override
  void onInit() {
    super.onInit();

    if (advanceRequestId != '0' && advanceRequestId != '') {
      getAdvanceRequestById(advanceRequestId);
      getAdvReqDetailsListAPICall(advanceRequestId);
    }
    _fetchSiteNameAPICall();
    _getExpenseHeadNameAPICall();
  }

  Future<void> getAdvanceRequestById(String advReqId) async {
    try {
      if (await Network.isConnected()) {
        isLoading.value = true;

        Map<String, dynamic> param = {'AdvanceRequestID': advReqId};
        var json = await DioClient().getQueryParam(getadvancerequestbyid, queryParams: param);
        AdvanceRequestResponse response = AdvanceRequestResponse.fromJson(json);

        if (response.statusCode == 200 && response.status == 'OK') {
          snackBarShow = true;

          statusCode = response.statusCode;
          var data = response.data[0];
          approveDate.value = data.approvedDate ?? '';
          advanceRequestPrefix.value = data.advanceRequestPrefix ?? '';
          advanceRequestNo.value = data.advanceRequestNo ?? '';
          craneNoDropdownID = data.craneID;

          advReqDtController.text = data.advanceRequestDate ?? '';
          remarkController.text = data.remarks ?? '';

          docNameController.text = data.uploadDocument ?? '';
          if (data.uploadDocument!.isNotEmpty) {
            docName.text = Uri.parse(data.uploadDocument ?? '').pathSegments.last;
          }
          siteDropdownText = data.siteName ?? '';
          siteDropdownID.value = data.siteID ?? '';
          if (isEditable) {
            var craneNoListFinal1 = <CommonDropdownData>[];
            craneNoListFinal1.add(CommonDropdownData(text: data.craneRegistrationNumber, value: data.craneID));
            craneNoListFinal.value = craneNoListFinal1;
          }
          craneRegistrationNumber.value = data.craneRegistrationNumber ?? '';
          isApproved.value = data.isApproved ?? '';
          approveRemarks.value = data.approveRemarks ?? '';
          unApproveRemarks.value = data.unApproveRemarks ?? '';
          approvedDate.value = data.approvedDate ?? '';
          if (response.statusCode == 204) {
            CustomSnackBarHelper.showGetXCustomSnackBar(message: response.message, backgroundColor: Colors.red);
          }
        }
      } else {
        snackBarShow = true;
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      printData("error", e);
      snackBarShow = true;
      CustomSnackBarHelper.showGetXCustomSnackBarCatch(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchCraneNoDropdownAPICall(String siteId) async {
    try {
      if (await Network.isConnected()) {
        final Map<String, dynamic> params = {
          'MstrSiteID': siteId,
          'UserID': PreferenceUtils.getLoginUserId(),
          'TransactionID': '',
          'TransactionType': '',
        };
        final json = await DioClient().getQueryParam(getCraneNoURL, queryParams: params);
        CommonListResponseModel response = CommonListResponseModel.fromJson(json);
        if (response.statusCode == 200 && response.status == 'OK') {
          craneDropdownErrorText = '';
          craneNoListFinal.value = response.data!;
        } else {
          if (response.statusCode == 204) {
            craneNoListFinal.clear();
          }
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response.message.toString());
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
      printData("error", e);
    }
  }

  Future<void> _fetchSiteNameAPICall() async {
    try {
      if (await Network.isConnected()) {
        final Map<String, dynamic> params = {
          'UserID': PreferenceUtils.getLoginUserId(),
          'SiteID': PreferenceUtils.getLoginSiteId(),
        };
        final json = await DioClient().getQueryParam(getSiteNameByUser, queryParams: params);
        CommonListResponseModel response = CommonListResponseModel.fromJson(json);

        if (response.statusCode == 200 && response.status == 'OK' && response.data != null) {
          siteListFinal.value = response.data!;

          if (siteListFinal.length == 1 && !isEditable) {
            fetchCraneNoDropdownAPICall(siteListFinal.first.value.toString());
          }
        } else {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response.message ?? '');
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      printData("error", e);
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    }
  }

  Future<void> _getExpenseHeadNameAPICall() async {
    try {
      if (await Network.isConnected()) {
        final json = await DioClient().getQueryParam(getExpenseHeadName);
        CommonListResponseModel responseModel = CommonListResponseModel.fromJson(json);
        if (responseModel.statusCode == 200 && responseModel.status == 'OK') {
          headNameListFinal.value = responseModel.data!;
        } else {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: responseModel.message ?? '');
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      printData("error", e);
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    }
  }

  Future<void> deleteExpenseListAPICall(String advanceRequestDetailsID, String advanceRequestID, String expenseHeadID,
      String expenseHeadName, String amount, String notes) async {
    try {
      isLoading.value = true;
      if (await Network.isConnected()) {
        Map<String, dynamic> param = {
          "AdvanceRequestDetailsID": advanceRequestDetailsID,
          "AdvanceRequestID": advanceRequestID,
          "ExpenseHeadID": expenseHeadID,
          "ExpenseHeadName": expenseHeadName,
          "Amount": amount,
          "Notes": notes,
          "UserID": PreferenceUtils.getLoginUserId()
        };
        var response = await DioClient().post(deleteAdvanceRequestDetails, param);
        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message'], backgroundColor: Colors.green);
          getAdvReqDetailsListAPICall(advanceRequestID);
        } else {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message']);
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      printData("error", e);
      CustomSnackBarHelper.showGetXCustomSnackBarCatch(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> insertFinalAdvanceRequestAPICall(
    String advReqId,
    String advReqPrefix,
    String advReqCode,
    String siteId,
    String craneId,
    String advReqDate,
    String remark,
    String document,
    String docExt,
    String userName,
    String createBy,
    String financialYear,
  ) async {
    try {
      isLoading.value = true;
      if (await Network.isConnected()) {
        Map<String, dynamic> param = {
          "AdvanceRequestID": advReqId == '0' ? "0" : advReqId,
          "AdvanceRequestPrefix": advReqPrefix,
          "AdvanceRequestNo": advReqCode,
          "SiteID": siteId,
          "CraneID": craneId,
          "AdvanceRequestDate": advReqDate,
          "Remarks": remark,
          "DocumentExt": docExt,
          "UserName": userName,
          "CreatedBy": createBy,
          "FinancialYear": financialYear,
          "UserID": PreferenceUtils.getLoginUserId(),
          "YearID": PreferenceUtils.getLoginFinancialYearID(),
          "UploadDocument": document,
        };

        var response = await DioClient().post(advanceRequestSaveOrEdit, param);

        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message'], backgroundColor: Colors.green);

          final AdvanceRequestViewController controller = Get.put(AdvanceRequestViewController());
          controller.currentPage = 1.obs;

          advanceRequestId = response['insertedAdvanceRequestID'];
        } else {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message']);
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      printData("error", e);
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> advanceRequestDetailsSaveOrEditAPI(BuildContext context, String advReqDetailsId, String advReqId,
      String headId, String headName, String amount, String notes) async {
    try {
      isLoading.value = true;
      if (await Network.isConnected()) {
        Map<String, dynamic> param = {
          "AdvanceRequestDetailsID": advReqDetailsId == '' ? "0" : advReqDetailsId,
          "AdvanceRequestID": advReqId,
          "ExpenseHeadID": headId,
          "ExpenseHeadName": headName,
          "Amount": amount,
          "Notes": notes,
          "UserID": PreferenceUtils.getLoginUserId(),
        };
        var response = await DioClient().post(advanceRequestDetailsSaveOrEdit, param);
        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message'], backgroundColor: Colors.green);
          getAdvReqDetailsListAPICall(advReqId);
          // advanceRequestDetailsId = response['insertedAdvanceRequestDetailsID'];
        } else {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message']);
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      printData("error", e);
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getAdvReqDetailsListAPICall(String advanceRequestID) async {
    try {
      if (await Network.isConnected()) {
        isLoading.value = true;
        advReqAddList.clear();

        Map<String, dynamic> param = {
          'AdvanceRequestID': advanceRequestId,
        };

        var response = await DioClient().getQueryParam(getAdvanceRequestDetailsById, queryParams: param);

        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          final data = response['data'];
          if (data != null && data is List) {
            advReqAddList.addAll(data.cast<Map<String, dynamic>>());
          }
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      printData("error", e);
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }
}
