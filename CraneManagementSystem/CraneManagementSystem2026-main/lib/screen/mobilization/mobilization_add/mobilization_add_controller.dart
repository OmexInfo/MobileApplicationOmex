import 'package:fleet_management/model/common_dropdown_model.dart';
import 'package:fleet_management/model/mobilization_list_model.dart';
import 'package:fleet_management/utils/app_utils.dart';
import 'package:fleet_management/widget/custom_date_format.dart';
import 'package:fleet_management/widget/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../api/dio_client.dart';
import '../../../utils/constants.dart';
import '../../../utils/network.dart';
import '../../../utils/preference_utils.dart';
import '../../../utils/url.dart';
import '../mobilization_list_view_controller.dart';

class MobilizationAddController extends GetxController {
  var isLoading = false.obs;

  var craneNoListFinal = <CommonDropdownData>[].obs;
  var isCraneList = false.obs;
  String? craneNoDropdownID;
  String? craneNoDropdownText = '';

  var siteFromListFinal = <CommonDropdownData>[].obs;
  String? siteFromDropdownID;
  String siteFromDropdownText = '';

  List<dynamic> siteToListFinal = [].obs;
  String? siteToDropdownID;
  String siteToDropdownText = '';

  final TextEditingController startDtController = TextEditingController();
  final TextEditingController startTimeController = TextEditingController();
  final TextEditingController endDtController = TextEditingController();
  final TextEditingController endTimeController = TextEditingController();
  final TextEditingController notesController = TextEditingController();

  String mobilizationId = '';
  String mobilizationNo = '';
  String mobilizationPrefix = '';
  String receiveRemarks = '';
  String isReceived = '';

  var mobilizationData = MobilizationData().obs;

  Color borderColor = Colors.black;
  String siteFromDropdownErrorText = '';
  String siteToDropdownErrorText = '';
  String startDtErrorText = '';
  String startTimeErrorText = '';
  String endDtErrorText = '';
  String endTimeErrorText = '';
  String remarksErrorText = '';

  final TextEditingController docNameController = TextEditingController();
  final TextEditingController downloadDocumentController = TextEditingController();
  String base64String = '';
  String? extension = '';
  var isEditable = false.obs;
  var isViewable = false.obs;

  MobilizationAddController(String mobiId, String operation) {
    mobilizationId = mobiId;
    if (operation == 'edit') {
      isEditable.value = true;
      isViewable.value = false;
    } else if (operation == 'view') {
      isEditable.value = false;
      isViewable.value = true;
    }
  }

  @override
  void onInit() {
    super.onInit();
    if (isViewable.value) {
      _fetchMobilizationDataById();
    } else {
      if (mobilizationId.isNotEmpty) {
        _fetchMobilizationDataById();
      }
      _fetchSiteNameFromAPICall().then((result) {
        if (result) {
          if (!isEditable.value) {
            fetchCraneNoDropdownAPICall();
          }
        }
      });
      _fetchSiteNameToAPICall();
    }
  }

  var imgPath = ''.obs;

  Future<void> _fetchMobilizationDataById() async {
    try {
      isLoading.value = true;
      if (await Network.isConnected()) {
        final Map<String, dynamic> params = {
          'MobilizationID': mobilizationId,
        };
        final json = await DioClient().getQueryParam(getMobilizationDataById, queryParams: params);
        MobilizationResponseModel response = MobilizationResponseModel.fromJson(json);
        if (response.statusCode == 200 && response.status == 'OK') {
          mobilizationData.value = response.data![0];
          if (isEditable.value) {
            var item = mobilizationData.value;
            craneNoDropdownID = item.mstrCraneID;
            siteFromDropdownID = item.mstrFromSiteID;
            siteToDropdownID = item.mstrToSiteID;
            printData("dasdasda", json);
            startDtController.text = CustomDatePicker.convertDateFormatInputOutputDate(item.movementStartDate);
            startTimeController.text = CustomDatePicker.convertDateFormatInputOutputTime(item.movementStartDate);
            if (item.movementEndDate != null) {
              endDtController.text = CustomDatePicker.convertDateFormatInputOutputDate(item.movementEndDate);
              endTimeController.text = CustomDatePicker.convertDateFormatInputOutputTime(item.movementEndDate);
            }
            mobilizationPrefix = item.mobilizationPrefix ?? '';
            mobilizationNo = item.mobilizationNo ?? '';

            notesController.text = item.remarks.toString();
            imgPath.value = item.deliveryChallanUploadImg ?? '';
            CommonDropdownData data = CommonDropdownData(text: item.craneRegistrationNumber, value: item.mstrCraneID);
            craneNoListFinal.clear();
            craneNoListFinal.add(data);
            isCraneList.value = true;
            if (imgPath.value.isNotEmpty) {
              var name = Uri.parse(imgPath.value).pathSegments.last;
              docNameController.text = name;
            }
          }
        } else {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response.message ?? '');
        }

        isLoading.value = false;
      } else {
        isLoading.value = false;
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      isLoading.value = false;
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
      printData("error", e);
    }
  }

  Future<void> fetchCraneNoDropdownAPICall() async {
    try {
      if (await Network.isConnected()) {
        final Map<String, dynamic> params = {
          'MstrSiteID': siteFromDropdownID,
          'UserID': PreferenceUtils.getLoginUserId(),
          'TransactionID': mobilizationId,
          'TransactionType': 'mobilization',
        };
        printData("-------------------", params);

        final json = await DioClient().getQueryParam(getCraneNoURL, queryParams: params);

        CommonListResponseModel model = CommonListResponseModel.fromJson(json);

        if (model.statusCode == 200 && model.status == 'OK' && model.data != null && model.data!.isNotEmpty) {
          craneNoListFinal.value = model.data!;
          isCraneList.value = true;
        } else {
          isCraneList.value = false;
          craneNoListFinal.clear();
          if (model.data == null || model.data!.isEmpty) {
            CustomSnackBarHelper.showGetXCustomSnackBar(
                message: "This Side No Have Any Crane Please Select Another Crane !!");
          } else {
            CustomSnackBarHelper.showGetXCustomSnackBar(message: model.message ?? '');
          }
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    }
  }

  Future<bool> _fetchSiteNameFromAPICall() async {
    try {
      if (await Network.isConnected()) {
        final Map<String, dynamic> params = {
          'UserID': PreferenceUtils.getLoginUserId(),
          'SiteID': PreferenceUtils.getLoginSiteId(),
        };

        final json = await DioClient().getQueryParam(getSiteNameByUser, queryParams: params);
        CommonListResponseModel response = CommonListResponseModel.fromJson(json);
        if (response.statusCode == 200 && response.status == 'OK') {
          siteFromListFinal.value = response.data!;
          siteFromDropdownID = response.data![0].value;
          return true;
        } else {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response.message.toString());
          return true;
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
        return false;
      }
    } catch (e) {
      printData("error", e.toString());
      return false;
    }
  }

  Future<void> _fetchSiteNameToAPICall() async {
    try {
      if (await Network.isConnected()) {
        final Map<String, dynamic> params = {
          'UserID': PreferenceUtils.getLoginUserId(),
          'LoginSiteID': PreferenceUtils.getLoginSiteId(),
        };

        final response = await DioClient().getQueryParam(mobilizationToSiteURL, queryParams: params);

        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          siteToListFinal.assignAll(response['data']);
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

  Future<void> insertFinalMobilizationAPICall(BuildContext context, String endDtTime) async {
    try {
      isLoading.value = true;

      if (await Network.isConnected()) {
        Map<String, dynamic> param = {
          "MobilizationID": mobilizationId,
          "MstrCraneID": craneNoDropdownID ?? '',
          "CraneRegistrationNumber": craneNoDropdownText ?? '',
          "MstrFromSiteID": siteFromDropdownID ?? '',
          "MstrFromSiteName": siteFromDropdownText,
          "MstrToSiteID": siteToDropdownID ?? '',
          "MstrToSiteName": siteToDropdownText,
          "MovementStartDate": '${startDtController.text} ${startTimeController.text}',
          "MovementEndDate": endDtTime.trim(),
          /*"MovementEndDate": endDtController.text.isNotEmpty && endTimeController.text.isNotEmpty
              ? '${endDtController.text} ${endTimeController.text}'
              : '',*/
          "Remarks": notesController.text,
          "Createdby": PreferenceUtils.getLoginUserId(),
          "CreatedDate": CustomDatePicker.currentDate(),
          "Flagdeleted": '0',
          "FinancialYear": PreferenceUtils.getLoginFinancialYear(),
          "MobilizationNo": mobilizationNo,
          "MobilizationPrefix": mobilizationPrefix,
          "ReceiveRemarks": receiveRemarks,
          "IsReceived": isReceived,
          "UserName": PreferenceUtils.getLoginUserName(),
          "DeliveryChallanUpload": base64String,
          "ImageExt": extension ?? '',
          "FinancialYearID": PreferenceUtils.getLoginFinancialYearID(),
        };
        var response = await DioClient().post(mobilizationInsertURL, param);

        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message'], backgroundColor: Colors.green);

          if (context.mounted) {
            Navigator.pop(context);
          }

          final MobilizationListViewController controller = Get.put(MobilizationListViewController());
          controller.currentPage = 1.obs;
          if (controller.currentPage.value == 1) {
            controller.mobilizationList.clear();
          }

          controller.fetchVehicleNoDropdownAPICall();
          controller.fetchSiteNameToAPICall(PreferenceUtils.getLoginSiteId());

          controller.fetchData(controller.searchController.text);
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
}
