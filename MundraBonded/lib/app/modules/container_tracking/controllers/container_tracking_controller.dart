import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../utils/app_utils.dart';
import '../../../../utils/preference_utils.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/network/endpoints.dart';
import '../../../widgets/custom_snackbar.dart';
import '../models/container_tracking_model.dart';
import '../models/loaded_container_detail.dart';
import '../models/loaded_container_list_respo.dart';

class ContainerTrackingController extends GetxController {
  var containerType = "".obs;

  // var cycleType = "".obs;
  var subOption = "".obs;
  var searchBy = "".obs;
  var searchController = TextEditingController();
  var selectedContainerId = 0.obs;
  var selectedContainerType = "".obs;
  var isSearchClicked = false.obs;
  var emptyContainerResults = <ContainerTrackingData>[].obs;
  var loadedContainerResults = <LoadedContainerData>[].obs;
  var loadedType = "".obs;
  var inOutContainer = "".obs;
  var isLoading = false.obs;
  // var emptyContainers = <DropdownData>[].obs;
  var loadedContainers = <DataItem>[].obs;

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
      var response = LoadedContainerListRespo.fromJson(json);
      if (response.statuscode == 200 && response.status == 'OK') {
        loadedContainers.clear();
        loadedContainers.addAll(response.data);
      } else if (response.statuscode == 204) {
        loadedContainers.clear();
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: response.message);
        printError1("emptyContainerList", response.message);
      }
    } catch (e) {
      printError1("Error in fetchEmptyContainers", e);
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
        printError1("emptyContainerList", response.message);
      }
    } catch (e) {
      printError1("Error in fetchEmptyContainerDetails", e);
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
        "type": selectedContainerType.value.toString(),
        "search": search,
      };

      var json = await DioClient().getQueryParam(api_name, queryParams: param);
      printError1("loadedcontainerlist param", param);
      printError1("loadedcontainerlist", json);
      var response = LoadedContainerListRespo.fromJson(json);
      if (response.statuscode == 200 && response.status == 'OK') {
        loadedContainers.clear();
        loadedContainers.addAll(response.data);
      } else if (response.statuscode == 204) {
        loadedContainers.clear();
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: response.message);
        printError1("loadedcontainerlist", response.message);
      }
    } catch (e) {
      printError1("Error in fetchLoadedContainers", e);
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
        "type": selectedContainerType.value.toString(),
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
        printError1("emptyContainerList", response.message);
      }
    } catch (e) {
      printError1("Error in fetchLoadedContainerDetails", e);
    } finally {
      isLoading(false);
    }
  }
}
