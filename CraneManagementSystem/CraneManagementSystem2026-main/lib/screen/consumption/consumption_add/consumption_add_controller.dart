import 'package:fleet_management/model/common_dropdown_model.dart';
import 'package:fleet_management/model/consumption_list_model.dart';
import 'package:fleet_management/model/last_reading_data_by_id_model.dart';
import 'package:fleet_management/utils/app_utils.dart';
import 'package:fleet_management/widget/custom_date_format.dart';
import 'package:fleet_management/widget/custom_snackbar.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../api/dio_client.dart';
import '../../../utils/constants.dart';
import '../../../utils/network.dart';
import '../../../utils/preference_utils.dart';
import '../../../utils/url.dart';
import '../consumption_list_view_controller.dart';

class ConsumptionAddController extends GetxController {
  var isLoading = false.obs;
  var isEditable = false.obs;
  var isOnlyView = false.obs;

  var craneNoListFinal = <CommonDropdownData>[].obs;

  var craneNoDropdownID = ''.obs;
  String? craneNoDropdownText = '';

  late ValueNotifier<String> radioBtnNotifier;
  String consumptionPrefix = '';
  String consumptionNo = '';
  String consumptionId = '0';

  var consumptionDataById = ConsumptionData().obs;

  final TextEditingController dtController = TextEditingController();
  final TextEditingController timeController = TextEditingController();
  final TextEditingController remarksController = TextEditingController();

  //Primary Engine Field
  final TextEditingController previousPrimaryHmrController = TextEditingController();
  final TextEditingController previousPrimaryKmrController = TextEditingController();
  final TextEditingController currentPrimaryHmrController = TextEditingController();
  final TextEditingController currentPrimaryKmrController = TextEditingController();

  var primarySelectedUOMValue = Rx<CommonDropdownData?>(null);
  var primaryUOMItemList = <CommonDropdownData>[].obs;
  final TextEditingController primaryQtyController = TextEditingController();
  final TextEditingController primaryRateController = TextEditingController();
  final TextEditingController primaryAmountController = TextEditingController();

  String previousPrimaryHmrValue = '';
  String previousPrimaryKmrValue = '';

  ValueNotifier<String> currentPrimaryHmrValueNotifier = ValueNotifier<String>('');
  ValueNotifier<String> currentPrimaryKmrValueNotifier = ValueNotifier<String>('');

  //Secondary Engine Field
  var secondarySelectedUOMValue = Rx<CommonDropdownData?>(null);
  var secondaryUOMItemList = <CommonDropdownData>[].obs;
  String secondaryUOMErrorText = '';

  final TextEditingController previousSecondaryHmrController = TextEditingController();
  final TextEditingController currentSecondaryHmrController = TextEditingController();
  final TextEditingController secondaryQtyController = TextEditingController();
  final TextEditingController secondaryRateController = TextEditingController();
  final TextEditingController secondaryAmountController = TextEditingController();

  String previousSecondaryHmrValue = '';

  ValueNotifier<String> secondaryRateValueNotifier = ValueNotifier<String>('');
  ValueNotifier<String> currentSecondaryHmrValueNotifier = ValueNotifier<String>('');

  Rx<Color> borderColor = Colors.black.obs;
  var craneNoDropdownErrorText = ''.obs;

  var currentPrimaryHmrErrorText = '';
  String currentPrimaryKmrErrorText = '';
  var primaryUOMErrorText = ''.obs;
  var primaryQtyErrorText = '';
  var primaryRateErrorText = '';

  var currentSecondaryHmrErrorText = '';
  var secondaryQtyErrorText = ''.obs;
  var secondaryRateErrorText = ''.obs;

  String remarksErrorText = '';

  ConsumptionAddController(String consId, String operation) {
    consumptionId = consId;
    if (operation == 'edit') {
      isEditable.value = true;
    } else if (operation == 'view') {
      isOnlyView.value = true;
    }
  }

  var consumptionItem = CommonDropdownData().obs;
  var isPrimaryEngine = false.obs;
  var isSecondaryEngine = false.obs;

  var dropdownConsumptionTypeItems = <CommonDropdownData>[].obs;
  var selectedConsumptionTypeValue = Rx<CommonDropdownData?>(null);

  @override
  void onInit() {
    super.onInit();
    if (isOnlyView.value) {
      fetchConsumptionDetail();
    } else {
      if (consumptionId.isNotEmpty) {
        fetchConsumptionDetail();
      }
      if (consumptionId.isEmpty) {
        _fetchVehicleNoDropdownAPICall();
      }
      _fetchConsumptionTypeList();
    }
  }

  Future<void> _fetchConsumptionTypeList() async {
    isLoading.value = true;
    try {
      Map<String, dynamic> param = {
        'Search': '',
      };

      final response = await DioClient().getQueryParam(getConsumptionTypeList, queryParams: param);

      if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
        final List<dynamic> dataList = response['data'];
        dropdownConsumptionTypeItems.value = dataList.map((e) => CommonDropdownData.fromJson(e)).toList();
        if (dropdownConsumptionTypeItems.isNotEmpty) {
          selectedConsumptionTypeValue.value = dropdownConsumptionTypeItems.first;
        }
      } else {
        printData("_fetchConsumptionTypeList", 'Error: ${response['Message']}');
      }
    } catch (e) {
      printData("_fetchConsumptionTypeList", 'An error occurred while fetching data: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchConsumptionDetail() async {
    try {
      isLoading.value = true;

      if (await Network.isConnected()) {
        Map<String, dynamic> param = {
          'ConsumptionID': consumptionId,
        };

        var response = await DioClient().getQueryParam(consumptionViewURL, queryParams: param);
        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          if (kDebugMode) {
            print(response);
          }
          fetchVehicleUOMDropdownAPICall();

          final data = response['data'];
          if (data != null && data is List) {
            var item1 = ConsumptionData.fromJson(data[0]);
            consumptionDataById.value = item1;

            craneNoDropdownID.value = item1.mstrCraneID ?? '';
            craneNoDropdownText = item1.craneRegistrationNumber;
            craneNoListFinal.clear();
            craneNoListFinal.add(CommonDropdownData(text: item1.craneRegistrationNumber, value: item1.mstrCraneID));

            consumptionItem.value.value = item1.consumptionTypeID;
            consumptionItem.value.text = item1.consumptionName;
            selectedConsumptionTypeValue.value = consumptionItem.value;

            dtController.text = CustomDatePicker.convertDateFormatInputOutputDate(item1.dateOfConsumption);
            timeController.text = CustomDatePicker.convertDateFormatInputOutputTime(item1.dateOfConsumption);
            radioBtnNotifier.value = item1.feedInType.toString();
            isPrimaryEngine.value = item1.isPrimaryEngine == '1';
            if (isPrimaryEngine.value) {
              previousPrimaryHmrController.text = item1.primaryEngineCurrentHMR.toString();
              previousPrimaryKmrController.text = item1.primaryEngineCurrentKMR.toString();

              currentPrimaryHmrController.text = item1.primaryEngineCurrentHMR.toString();
              currentPrimaryKmrController.text = item1.primaryEngineCurrentKMR.toString();

              currentPrimaryHmrValueNotifier.value = item1.primaryEngineCurrentHMR.toString();
              currentPrimaryKmrValueNotifier.value = item1.primaryEngineCurrentKMR.toString();

              primaryQtyController.text = item1.primaryEngineQty.toString();
              primaryRateController.text = item1.primaryEngineRate.toString();
              primaryAmountController.text = item1.primaryEngineAmount.toString();

              CommonDropdownData uom = CommonDropdownData(text: item1.primaryEngineUOMName, value: item1.primaryEngineUOMID);

              primarySelectedUOMValue.value = uom;
            }

            isSecondaryEngine.value = item1.isSecondaryEngine == '1';
            if (isSecondaryEngine.value) {
              previousSecondaryHmrController.text = item1.secondaryEngineCurrentHMR.toString();

              currentSecondaryHmrValueNotifier.value = item1.secondaryEngineCurrentHMR.toString();
              currentSecondaryHmrController.text = item1.secondaryEngineCurrentHMR.toString();
              secondaryQtyController.text = item1.secondaryEngineQty.toString();
              secondaryRateController.text = item1.secondaryEngineRate.toString();
              secondaryAmountController.text = item1.secondaryEngineAmount.toString();

              CommonDropdownData uom = CommonDropdownData(text: item1.secondaryEngineUOMName, value: item1.secondaryEngineUOMID);
              secondarySelectedUOMValue.value = uom;
            }
            remarksController.text = item1.remarks.toString();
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

  Future<void> _fetchVehicleNoDropdownAPICall() async {
    try {
      isLoading.value = true;
      if (await Network.isConnected()) {
        final Map<String, dynamic> params = {
          'MstrSiteID': PreferenceUtils.getLoginSiteId(),
          'UserID': PreferenceUtils.getLoginUserId(),
          'TransactionID': Get.arguments?['FuelFeedInID'] ?? '',
          'TransactionType': '',
        };

        final json = await DioClient().getQueryParam(getCraneNoURL, queryParams: params);

        CommonListResponseModel model = CommonListResponseModel.fromJson(json);

        if (model.statusCode == 200 && model.status == 'OK' && model.data!.isNotEmpty) {
          craneNoListFinal.value = (model.data)!;
        } else {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: model.message.toString());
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

  Future<void> insertFinalFlueFeedingAPICall(
    BuildContext context,
  ) async {
    try {
      isLoading.value = true;
      if (await Network.isConnected()) {
        Map<String, dynamic> param = {
          "ConsumptionID": consumptionId,
          "ConsumptionPrefix": consumptionPrefix,
          "ConsumptionNo": consumptionNo,
          "MstrSiteID": PreferenceUtils.getLoginSiteId(),
          "MstrCraneID": craneNoDropdownID.value,
          "FeedInType": radioBtnNotifier.value,
          "ConsumptionTypeID": selectedConsumptionTypeValue.value?.value,
          "DateOfConsumption": '${dtController.text} ${timeController.text}',
          "PrimaryEngineCurrentHMR": currentPrimaryHmrController.text,
          "PrimaryEngineCurrentKMR": currentPrimaryKmrController.text,
          "PrimaryEngineUOMID": primarySelectedUOMValue.value?.value.toString(),
          "PrimaryEngineQty": primaryQtyController.text,
          "PrimaryEngineRate": primaryRateController.text,
          "PrimaryEngineAmount": primaryAmountController.text == '' ? '0' : primaryAmountController.text,
          "SecondaryEngineCurrentHMR": currentSecondaryHmrController.text == '' ? "0" : currentSecondaryHmrController.text,
          "SecondaryEngineUOMID": secondarySelectedUOMValue.value?.value ?? "0",
          "SecondaryEngineQty": secondaryQtyController.text == '' ? '0' : secondaryQtyController.text,
          "SecondaryEngineRate": secondaryRateController.text == '' ? "0" : secondaryRateController.text,
          "SecondaryEngineAmount": secondaryAmountController.text == '' ? '0' : secondaryAmountController.text,
          "Remarks": remarksController.text,
          "UserID": PreferenceUtils.getLoginUserId(),
          "FinancialYear": PreferenceUtils.getLoginFinancialYear(),
          "YearID": PreferenceUtils.getLoginFinancialYearID(),
          "UserName": PreferenceUtils.getLoginUserName()
        };
        printData("param", param);
        var response = await DioClient().post(consumptionInsertURL, param);
        printData("response", response);

        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message'], backgroundColor: Colors.green);

          if (context.mounted) {
            Navigator.pop(context);
          }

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
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchDataByMachineId() async {
    try {
      if (await Network.isConnected()) {
        Map<String, dynamic> param = {
          'MstrCraneID': craneNoDropdownID.value,
        };

        var json = await DioClient().getQueryParam(getLastReadingDataByCraneId, queryParams: param);
        LastReadingDataByCraneIdResponse response = LastReadingDataByCraneIdResponse.fromJson(json);

        if (response.statusCode == 200 && response.status == 'OK') {
          var item = response.data[0];

          previousPrimaryHmrValue = item.usedPeHMR;
          previousSecondaryHmrValue = item.usedSeHMR;
          previousPrimaryKmrValue = item.usedPeKMR;

          isPrimaryEngine.value = item.isPrimaryEngine.toLowerCase() == 'true';
          isSecondaryEngine.value = item.isSecondaryEngine.toLowerCase() == 'true';

          if (consumptionId.toString() == '0') {
            previousPrimaryHmrController.text = previousPrimaryHmrValue;
            previousPrimaryKmrController.text = previousPrimaryKmrValue;

            previousSecondaryHmrController.text = previousSecondaryHmrValue;

            currentPrimaryHmrValueNotifier.value = previousPrimaryHmrValue;
            currentPrimaryKmrValueNotifier.value = previousPrimaryKmrValue;
            if (isEditable.value) {
              primaryRateController.text = item.primaryEngineRate.toString();
              secondaryRateValueNotifier.value = item.secondaryEngineRate;
              secondaryRateController.text = secondaryRateValueNotifier.value.toString();
            }

            currentSecondaryHmrValueNotifier.value = previousSecondaryHmrValue;
          }
          fetchVehicleUOMDropdownAPICall();
        } else {
          printData("Error", json);
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response.message);
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      printData("Error", e);
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    } finally {
      // isLoading.value = false;
    }
  }

  Future<void> fetchVehicleUOMDropdownAPICall() async {
    isLoading.value = true;
    try {
      if (await Network.isConnected()) {
        final Map<String, dynamic> params = {
          'Search': '',
        };

        final response = await DioClient().getQueryParam(getUOM, queryParams: params);

        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          CommonListResponseModel dropdownModel = CommonListResponseModel.fromJson(response);
          primaryUOMItemList.clear();
          if (dropdownModel.data != null) {
            if (isPrimaryEngine.value) {
              primaryUOMItemList.value = dropdownModel.data!;
              if (primaryUOMItemList.isNotEmpty) {
                // primarySelectedUOMValue.value = primaryUOMItemList.first;
              }
            }
            if (isSecondaryEngine.value) {
              secondaryUOMItemList.value = dropdownModel.data!;
              if (secondaryUOMItemList.isNotEmpty) {
                // secondarySelectedUOMValue.value = secondaryUOMItemList.first;
              }
            }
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

  void updatePrimarySelectedValue(CommonDropdownData? value) {
    primarySelectedUOMValue.value = value;
  }

  void updateSecondarySelectedValue(CommonDropdownData? value) {
    secondarySelectedUOMValue.value = value;
  }
}
