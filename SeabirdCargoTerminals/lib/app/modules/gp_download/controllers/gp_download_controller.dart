import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:seabird_cargo_terminals/app/data/models/dropdown_model.dart';
import 'package:seabird_cargo_terminals/app/modules/gp_download/models/gp_download_by_invoice_model.dart';
import '../../../../utils/app_utils.dart';
import '../../../../utils/preference_utils.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/network/endpoints.dart';
import '../../../widgets/custom_snackbar.dart';
import '../../container_tracking/models/emptry_container.dart';

class GPDownloadController extends GetxController {
  var truckNumberController = TextEditingController();
  var invoiceList = <DropdownData>[].obs;
  var downloadTypesList = <DropdownData>[].obs;
  var invoiceDetailsList = <GpDownloadByInvoiceData>[].obs;
  var filteredTruckNumberList = <DropdownData>[].obs;
  var isLoading = false.obs;

  // var truckDetailsList = <TruckData>[].obs;

  var selectedDownload = 'Select Gate Pass Download'.obs;
  var selectedDownloadId = 0.obs;
  var selectedInvoiceId = 0.obs;

  @override
  void onInit() {
    super.onInit();
    fetchGatePassDownloadList();
  }

  void fetchGatePassDownloadList() async {
    try {
      isLoading(true);

      var json = await DioClient().get(gatePassDownloadPageList);
      print(json);
      var response = EmptyContainerModel.fromJson(json);
      if (response.statuscode == 200 && response.status == 'OK') {
        downloadTypesList.clear();
        downloadTypesList.addAll(response.data);
      } else if (response.statuscode == 204) {
        downloadTypesList.clear();
        CustomSnackBarHelper.showGetXCustomSnackBar(message: response.message, backgroundColor: Colors.red.shade500);
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: response.message);
        printError("emptyContainerList", response.message);
      }
    } catch (e) {
      printError("Error in fetchGatePassDownloadList", e);
    } finally {
      isLoading(false);
    }
  }

  void fetchInvoiceNumber() async {
    try {
      isLoading(true);
      Map<String, dynamic> param = {
        "login_id": PreferenceUtils.getLoginUserId(),
        "user_type": PreferenceUtils.getLoginUserType(),
        "gatepasspg_id": selectedDownloadId.value.toString(),
        "search": truckNumberController.text,
      };
      var json = await DioClient().getQueryParam(getGatePassNumberList, queryParams: param);
      print(param);
      print(json);
      var response = EmptyContainerModel.fromJson(json);
      if (response.statuscode == 200 && response.status == 'OK') {
        invoiceList.clear();
        invoiceList.addAll(response.data);
      } else if (response.statuscode == 204) {
        invoiceList.clear();
        CustomSnackBarHelper.showGetXCustomSnackBar(message: response.message, backgroundColor: Colors.red.shade500);
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: response.message);
        printError("emptyContainerList", response.message);
      }
    } catch (e) {
      printError("Error in fetchInvoiceNumber", e);
    } finally {
      isLoading(false);
    }
  }

  void fetchInvoiceDetails() async {
    try {
      isLoading(true);
      Map<String, dynamic> param = {
        "login_id": PreferenceUtils.getLoginUserId(),
        "user_type": PreferenceUtils.getLoginUserType(),
        "gatepasspg_id": selectedDownloadId.value.toString(),
        "gatepass_id": selectedInvoiceId.value.toString(),
      };

      var json = await DioClient().getQueryParam(getGatePassDetails, queryParams: param);
      var response = GatePassByInvoiceModel.fromJson(json);
      if (response.statusCode == 200 && response.status == 'OK') {
        invoiceDetailsList.clear();
        invoiceDetailsList.addAll(response.data);
      } else if (response.statusCode == 204) {
        invoiceDetailsList.clear();
        CustomSnackBarHelper.showGetXCustomSnackBar(message: response.message, backgroundColor: Colors.red.shade500);
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: response.message);
        printError("emptyContainerList", response.message);
      }
    } catch (e) {
      printError("Error in fetchInvoiceDetails", e);
    } finally {
      isLoading(false);
    }
  }

  void downloadFile(String url) async {
    try {
      var tempDir = await getTemporaryDirectory();
      String savePath = '${tempDir.path}/downloaded_file.pdf'; // Change extension accordingly
      Dio dio = Dio();
      await dio.download(url, savePath);
      OpenFilex.open(savePath);
    } catch (e) {
      CustomSnackBarHelper.showGetXCustomSnackBar(message: "Download failed");
      printDebug("Error", e);
    }
  }
}
