import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:seabird_cargo_terminals/app/core/network/endpoints.dart';
import 'package:seabird_cargo_terminals/app/data/models/dropdown_model.dart';
import 'package:seabird_cargo_terminals/app/modules/gp_confirmation/models/gp_confirmation_truck_model.dart';
import 'package:seabird_cargo_terminals/utils/app_utils.dart';
import 'package:seabird_cargo_terminals/utils/preference_utils.dart';

import '../../../core/network/dio_client.dart';
import '../../../widgets/custom_snackbar.dart';
import '../../container_tracking/models/emptry_container.dart';
import '../../container_tracking/models/gate_pass_confirmation_model.dart';

class GPConfirmationController extends GetxController {
  var confirmationTypesList = <DropdownData>[].obs;

  var truckNumberController = TextEditingController();
  var remarksController = TextEditingController();
  var truckDetailsList = <TruckData>[].obs;
  var hideFieldList = <String>[].obs;
  var containerDetailsList = <ContainerData>[].obs;
  var isLoading = false.obs;
  var truckNumberList = <DropdownData>[].obs;
  var filteredTruckNumberList = <DropdownData>[].obs;

  var selectedConfirmationText = 'Select Gate Pass List'.obs;
  var selectedConfirmationId = 0.obs;
  var selectedTruckId = 0.obs;

  @override
  void onInit() {
    super.onInit();
    fetchGatePassConfirmationList();
  }

  void fetchGatePassConfirmationList() async {
    try {
      isLoading(true);

      var json = await DioClient().get(gatePassConfirmationList);
      var response = EmptyContainerModel.fromJson(json);
      if (response.statuscode == 200 && response.status == 'OK') {
        confirmationTypesList.clear();
        confirmationTypesList.addAll(response.data);
      } else if (response.statuscode == 204) {
        confirmationTypesList.clear();
        CustomSnackBarHelper.showGetXCustomSnackBar(message: response.message, backgroundColor: Colors.red.shade500);
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: response.message);
        printError("emptyContainerList", response.message);
      }
    } catch (e) {
      printError("Error in main ", e.toString());
    } finally {
      isLoading(false);
    }
  }

  void fetchTruckNumber() async {
    try {
      isLoading(true);
      Map<String, dynamic> param = {
        "login_id": PreferenceUtils.getLoginUserId(),
        "user_type": PreferenceUtils.getLoginUserType(),
        "gatepasspg_id": selectedConfirmationId.value.toString(),
        // "search": truckNumberController.text,
        "search": PreferenceUtils.getLoginIsSearchFromWeb() ? truckNumberController.text : "",//changes donne 1
      };
      print(param);
      var json = await DioClient().getQueryParam(getTruckList, queryParams: param);
      print(json);

      var response = EmptyContainerModel.fromJson(json);
      if (response.statuscode == 200 && response.status == 'OK') {
        truckNumberList.clear();
        truckNumberList.addAll(response.data);
        // filteredTruckNumberList.assignAll(truckNumberList);
      } else if (response.statuscode == 204) {
        truckNumberList.clear();
        CustomSnackBarHelper.showGetXCustomSnackBar(message: response.message, backgroundColor: Colors.red.shade500);
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: response.message);
        printError("emptyContainerList", response.message);
      }
    } catch (e) {
      printError("Error in fetchTruckNumber", e);
    } finally {
      isLoading(false);
    }
  }

  void fetchTruckDetails() async {
    try {
      Map<String, dynamic> param = {
        "login_id": PreferenceUtils.getLoginUserId(),
        "user_type": PreferenceUtils.getLoginUserType(),
        "gatepasspg_id": selectedConfirmationId.value.toString(),
        "truck_id": selectedTruckId.value.toString(),
      };
      var json = await DioClient().getQueryParam(getTruckDetails, queryParams: param);
      print(param);
      print(json);
      var response = GPConfirmationTruckDetails.fromJson(json);
      if (response.statusCode == 200 && response.status == 'OK') {
        truckDetailsList.clear();
        containerDetailsList.clear();
        hideFieldList.clear();
        var data = response.data;

        List<String> values = data.columnHide.split(',').map((e) => e.trim()).toList();

        hideFieldList.addAll(values);
        truckDetailsList.addAll(response.data.truckData);
        containerDetailsList.addAll(response.data.contData);
      } else if (response.statusCode == 204) {
        truckNumberList.clear();
        CustomSnackBarHelper.showGetXCustomSnackBar(message: response.message, backgroundColor: Colors.red.shade500);
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: response.message);
        printError("emptyContainerList", response.message);
      }
    } catch (e) {
      printError("Error in fetchTruckDetails", e);
    } finally {
      isLoading(false);
    }
  }

  void updateGetPassConfirmation() async {
    isLoading.value = true;
    try {
      Map<String, String> param = {
        "login_id": PreferenceUtils.getLoginUserId(),
        "user_type": PreferenceUtils.getLoginUserType(),
        "gatepasspg_id": selectedConfirmationId.value.toString(),
        "truck_id": selectedTruckId.value.toString(),
        "remarks": remarksController.text.toString()
      };

      var json = await DioClient().postWithQueryParams(gatePassConfirmation, param);
      var response = GPConfirmationModel.fromJson(json);
      if (response.statusCode == 200 && response.status == 'OK') {
        truckDetailsList.clear();
        remarksController.text = "";
        truckNumberController.clear();
        CustomSnackBarHelper.showGetXCustomSnackBar(message: response.message, backgroundColor: Colors.green);
      } else if (response.statusCode == 204) {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: response.message, backgroundColor: Colors.red.shade500);
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: response.message);
        printError("emptyContainerList", response.message);
      }
    } catch (e) {
      printError("Error in updateGetPassConfirmation", e);
    } finally {
      isLoading(false);
    }
  }
}
