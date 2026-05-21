import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:seabird_cargo_terminals/app/core/network/dio_client.dart';
import 'package:seabird_cargo_terminals/app/core/network/endpoints.dart';
import 'package:seabird_cargo_terminals/app/data/models/dropdown_model.dart';
import 'package:seabird_cargo_terminals/app/modules/container_tracking/models/container_tracking_model.dart';
import 'package:seabird_cargo_terminals/app/modules/container_tracking/models/emptry_container.dart';
import 'package:seabird_cargo_terminals/app/widgets/custom_snackbar.dart';
import 'package:seabird_cargo_terminals/utils/app_utils.dart';
import 'package:seabird_cargo_terminals/utils/preference_utils.dart';

import '../models/loaded_container_detail.dart';

class ContainerTrackingController extends GetxController {
  var containerType = "".obs;
  var cycleType = "".obs;
  var subOption = "".obs;
  var searchBy = "".obs;
  var searchController = TextEditingController();
  var selectedContainerId = 0.obs;
  var isSearchClicked = false.obs;
  var emptyContainerResults = <ContainerTrackingData>[].obs;
  var loadedContainerResults = <LoadedContainerData>[].obs;
  var loadedType = "".obs;
  var inOutContainer = "".obs;
  var isLoading = false.obs;
  var emptyContainers = <DropdownData>[].obs;

  @override
  void onInit() {
    super.onInit();
  }

  void fetchEmptyContainers(String search, bool isContOut) async {
    try {
      isLoading(true);
      Map<String, String> param = {
        "is_cont_out": isContOut.toString(),
        "search": search,
        "login_id": PreferenceUtils.getLoginUserId(),
        "user_type": PreferenceUtils.getLoginUserType(),
      };

      var json = await DioClient().getQueryParam(emptyContainerList, queryParams: param);
      var response = EmptyContainerModel.fromJson(json);
      if (response.statuscode == 200 && response.status == 'OK') {
        emptyContainers.clear();
        emptyContainers.addAll(response.data);
      } else if (response.statuscode == 204) {
        emptyContainers.clear();
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: response.message);
        printError("emptyContainerList", response.message);
      }
    } catch (e) {
      printError("Error in fetchEmptyContainers", e);
    } finally {
      isLoading(false);
    }
  }

  void fetchEmptyContainerDetails(bool isContOut) async {
    try {
      isLoading(true);
      Map<String, String> param = {
        "login_id": PreferenceUtils.getLoginUserId(),
        "user_type": PreferenceUtils.getLoginUserType(),
        "container_id": selectedContainerId.toString(),
        "is_cont_out": isContOut.toString(),
      };

      var json = await DioClient().getQueryParam(emptyContainerDetails, queryParams: param);
      var response = ContainerTrackingModel.fromJson(json);
      if (response.statusCode == 200 && response.status == 'OK') {
        emptyContainerResults.clear();
        emptyContainerResults.addAll(response.data);
      } else if (response.statusCode == 204) {
        emptyContainerResults.clear();
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: response.message);
        printError("emptyContainerList", response.message);
      }
    } catch (e) {
      printError("Error in fetchEmptyContainerDetails", e);
    } finally {
      isLoading(false);
    }
  }

  void fetchLoadedContainers(String search, bool isContOut, String api_name) async {
    try {
      isLoading(true);
      Map<String, String> param = {
        "login_id": PreferenceUtils.getLoginUserId(),
        "user_type": PreferenceUtils.getLoginUserType(),
        "cycle": cycleType.value,
        "search": search,
      };

      var json = await DioClient().getQueryParam(api_name, queryParams: param);
      printError("loadedcontainerlist param", param);
      printError("loadedcontainerlist", json);
      var response = EmptyContainerModel.fromJson(json);
      if (response.statuscode == 200 && response.status == 'OK') {
        emptyContainers.clear();
        emptyContainers.addAll(response.data);
      } else if (response.statuscode == 204) {
        emptyContainers.clear();
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: response.message);
        printError("loadedcontainerlist", response.message);
      }
    } catch (e) {
      printError("Error in fetchLoadedContainers", e);
    } finally {
      isLoading(false);
    }
  }

  void fetchLoadedContainerDetails(bool isContOut) async {
    try {
      isLoading(true);
      Map<String, dynamic> param = {
        "login_id": PreferenceUtils.getLoginUserId(),
        "user_type": PreferenceUtils.getLoginUserType(),
        "cycle": cycleType.value,
        "container_id": isContOut ? selectedContainerId.value.toString() : "0",
        "invoice_id": isContOut ? "0" : selectedContainerId.value.toString(),
      };

      printInfo("param loadedContainerDetail", param);
      var json = await DioClient().getQueryParam(loadedContainerDetail, queryParams: param);
      var response = LoadedContainerDetail.fromJson(json);
      if (response.statusCode == 200 && response.status == 'OK') {
        loadedContainerResults.clear();
        loadedContainerResults.addAll(response.data);
      } else if (response.statusCode == 204) {
        loadedContainerResults.clear();
        CustomSnackBarHelper.showGetXCustomSnackBar(message: response.message, backgroundColor: Colors.red.shade500);
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: response.message);
        printError("emptyContainerList", response.message);
      }
    } catch (e) {
      printError("Error in fetchLoadedContainerDetails", e);
    } finally {
      isLoading(false);
    }
  }
}
