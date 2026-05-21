import 'package:fleet_management/model/crane_activity_list_model.dart';
import 'package:fleet_management/model/last_reading_data_by_id_model.dart';
import 'package:fleet_management/utils/app_utils.dart';
import 'package:fleet_management/widget/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../api/dio_client.dart';
import '../../../utils/constants.dart';
import '../../../utils/network.dart';
import '../../../utils/preference_utils.dart';
import '../../../utils/url.dart';
import '../../../widget/custom_date_format.dart';
import '../vehicle_activity_list_view_controller.dart';

class VehicleActivityAddController extends GetxController {
  var isLoading = false.obs;
  List<dynamic> vehicleNoListFinal = [].obs;
  String? vehicleNoDropdownID;
  String vehicleNoDropdownText = '';

  String vehicleActivityID = '';

  final TextEditingController vehicleController = TextEditingController();
  final TextEditingController dtController = TextEditingController();
  final TextEditingController timeController = TextEditingController();
  final TextEditingController remarksController = TextEditingController();

  final TextEditingController opcController = TextEditingController();
  String opcValue = '';
  ValueNotifier<String> opcValueNotifier = ValueNotifier<String>('');

  //Upper Engine Field
  final TextEditingController currentUpperHmrController = TextEditingController();
  final TextEditingController currentUpperKmrController = TextEditingController();
  final TextEditingController previousUpperHmrController = TextEditingController();
  final TextEditingController previousUpperKmrController = TextEditingController();

  String previousUpperHmrValue = '';
  String previousUpperKmrValue = '';
  var isPrimaryEngine = false.obs;
  var isSecondaryEngine = false.obs;

  ValueNotifier<String> currentUpperHmrValueNotifier = ValueNotifier<String>('');
  ValueNotifier<String> currentUpperKmrValueNotifier = ValueNotifier<String>('');

  //Auxiliary Engine Field
  final TextEditingController currentAuxiliaryHmrController = TextEditingController();
  final TextEditingController previousAuxiliaryHmrController = TextEditingController();

  String previousAuxiliaryHmrValue = '';

  ValueNotifier<String> currentAuxiliaryHmrValueNotifier = ValueNotifier<String>('');

  String strHmrValue = '';
  String strKmrValue = '';
  String strOpcValue = '';

  //Highlight Error
  Color borderColor = Colors.black;
  String vehicleNoDropdownErrorText = '';
  String dateErrorText = '';
  String timeErrorText = '';

  String currentUpperHmrErrorText = '';
  String currentUpperKmrErrorText = '';
  String previousUpperHmrErrorText = '';
  String previousUpperKmrErrorText = '';

  String currentAuxiliaryHmrErrorText = '';
  String previousAuxiliaryHmrErrorText = '';

  String opcErrorText = '';
  String remarksErrorText = '';

  VehicleActivityAddController(String vActId) {
    vehicleActivityID = vActId;
  }

  var vehicleActivityList = <CraneActivityListModel>[].obs;
  var vehicleActivityByIdList = <CraneActivityListModel>[].obs;
  var craneActivityById = CraneActivityListModel().obs;

  @override
  void onInit() {
    super.onInit();
    _fetchVehicleNoDropdownAPICall(PreferenceUtils.getLoginSiteId());
    if (vehicleActivityID.isNotEmpty) {
      _fetchCraneActivityDetailsByID();
    }
  }

  Future<void> _fetchCraneActivityDetailsByID() async {
    try {
      isLoading.value = true;

      if (await Network.isConnected()) {
        Map<String, dynamic> param = {
          'CraneActivityID': vehicleActivityID,
        };

        var response = await DioClient().getQueryParam(vehicleActivityViewURL, queryParams: param);

        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          vehicleActivityByIdList.clear();
          final data = response['data'];
          if (data != null && data is List) {
            var item1 = CraneActivityListModel.fromJson(data[0]);

            craneActivityById.value = item1;
            dtController.text = CustomDatePicker.convertDateFormatInputOutputDate(item1.activityDate);
            timeController.text = CustomDatePicker.convertDateFormatInputOutputTime(item1.activityDate);
            currentUpperHmrValueNotifier.value = item1.primaryEngineCurrentHMR ?? '';
            currentUpperKmrValueNotifier.value = item1.primaryEngineCurrentKMR ?? '';
            previousUpperHmrController.text = item1.primaryEngineCurrentHMR ?? '';
            previousUpperKmrController.text = item1.primaryEngineCurrentKMR ?? '';

            currentUpperHmrController.text = item1.primaryEngineCurrentHMR ?? '';
            currentUpperKmrController.text = item1.primaryEngineCurrentKMR ?? '';
            currentAuxiliaryHmrController.text = item1.secondaryEngineCurrentHMR ?? '';

            currentAuxiliaryHmrValueNotifier.value = item1.secondaryEngineCurrentHMR ?? '';
            previousAuxiliaryHmrController.text = item1.secondaryEngineCurrentHMR ?? '';
            remarksController.text = item1.remarks ?? '';
            isPrimaryEngine.value = item1.caIsPrimaryEngine == "1";
            isSecondaryEngine.value = item1.caIsSecondaryEngine == "1";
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

  Future<void> _fetchVehicleNoDropdownAPICall(String siteId) async {
    try {
      if (await Network.isConnected()) {
        final Map<String, dynamic> params = {
          'MstrSiteID': siteId,
          'UserID': PreferenceUtils.getLoginUserId(),
          'TransactionID': Get.arguments?['MachineActivityID'] ?? '',
          'TransactionType': 'craneactivity',
        };

        final response = await DioClient().getQueryParam(getCraneNoURL, queryParams: params);

        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          vehicleNoListFinal.assignAll(response['data']);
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

  Future<void> insertFinalMachineActivityAPICall(BuildContext context, String vehicleId, String remark, String upperHMR, String upperKMR,
      String auxiliaryHMR, String vehicleActivityNo, String vehicleActivityPrefix) async {
    try {
      isLoading.value = true;

      if (await Network.isConnected()) {
        Map<String, dynamic> param = {
          "CraneActivityID": vehicleActivityID,
          "CraneActivityNo": vehicleActivityNo,
          "CraneActivityPrefix": vehicleActivityPrefix,
          "MstrCraneID": vehicleId,
          "MstrSiteID": PreferenceUtils.getLoginSiteId(),
          "Remarks": remark,
          "PrimaryEngineCurrentHMR": upperHMR,
          "PrimaryEngineCurrentKMR": upperKMR,
          "SecondaryEngineCurrentHMR": auxiliaryHMR == '' ? '0' : auxiliaryHMR,
          "ActivityDate": '${dtController.text} ${timeController.text}',
          "UserID": PreferenceUtils.getLoginUserId(),
          "FinancialYear": PreferenceUtils.getLoginFinancialYear(),
          "YearID": PreferenceUtils.getLoginFinancialYearID(),
          "UserName": PreferenceUtils.getLoginUserName(),
        };
        printData("param", param);
        var response = await DioClient().post(vehicleActivityInsertURL, param);
        printData("response", response);

        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message'], backgroundColor: Colors.green);

          if (context.mounted) {
            Navigator.pop(context);
          }

          final VehicleActivityListViewController controller = Get.put(VehicleActivityListViewController());
          controller.currentPage = 1.obs;
          if (controller.currentPage.value == 1) {
            controller.craneActivityList.clear();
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

  Future<void> fetchDataByMachineId(String vehicleId) async {
    try {
      if (await Network.isConnected()) {
        Map<String, dynamic> param = {
          'MstrCraneID': vehicleId,
        };

        var response = await DioClient().getQueryParam(getLastReadingDataByCraneId, queryParams: param);
        LastReadingDataByCraneIdResponse result = LastReadingDataByCraneIdResponse.fromJson(response);
        if (result.statusCode == 200 && result.status == 'OK') {
          var item = result.data[0];

          previousUpperHmrValue = item.usedPeHMR;
          previousAuxiliaryHmrValue = item.usedSeHMR;
          previousUpperKmrValue = item.usedPeKMR;
          isPrimaryEngine.value = item.isPrimaryEngine.toLowerCase() == 'true';
          isSecondaryEngine.value = item.isSecondaryEngine.toLowerCase() == 'true';

          if (vehicleActivityID.toString() == '0') {
            previousUpperHmrController.text = previousUpperHmrValue;
            previousUpperKmrController.text = previousUpperKmrValue;

            previousAuxiliaryHmrController.text = previousAuxiliaryHmrValue;

            currentUpperHmrValueNotifier.value = previousUpperHmrValue;
            currentUpperKmrValueNotifier.value = previousUpperKmrValue;

            currentAuxiliaryHmrValueNotifier.value = previousAuxiliaryHmrValue;
            opcValueNotifier.value = opcValue;
          }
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
}
