import 'package:fleet_management/widget/custom_snackbar.dart';
import 'package:get/get.dart';

import '../../../api/dio_client.dart';
import '../../../utils/constants.dart';
import '../../../utils/network.dart';
import '../../../utils/url.dart';

class VehicleTicketViewController extends GetxController {
  //var isLoading = false.obs;
  Rx<bool> isLoading = false.obs;

  //var lstAddCheckList = <Map<String, dynamic>>[].obs;

  Rx<String> vehicleNo = Rx<String>('');
  Rx<String> date = Rx<String>('');
  Rx<String> user = Rx<String>('');
  Rx<String> siteName = Rx<String>('');
  Rx<String> vehicleName = Rx<String>('');
  Rx<String> ticketType = Rx<String>('');
  Rx<String> ticketHeader = Rx<String>('');
  Rx<String> ticketDec = Rx<String>('');
  Rx<String> assignTo = Rx<String>('');
  Rx<String> priority = Rx<String>('');

  RxList<Map<String, dynamic>> headerList = RxList<Map<String, dynamic>>();
  RxList<Map<String, dynamic>> lstAddCheckList = RxList<Map<String, dynamic>>();

  @override
  void onInit() {
    super.onInit();
    fetchData(Get.arguments['VehicleTicketID']);
    fetchDataCheckList(Get.arguments['VehicleTicketID']);
  }

  Future<void> fetchData(String vehicleId) async {
    try {
      isLoading.value = true;

      if (await Network.isConnected()) {
        Map<String, dynamic> param = {
          'CraneTicketID': vehicleId,
        };

        var response = await DioClient().getQueryParam(vehicleTicketViewDetailsURL, queryParams: param);

        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          final data = response['data'];
          if (data != null && data is List) {
            vehicleNo.value = (data[0]['CraneTicketPrefix'] + data[0]['CraneTicketNo']) ?? '';
            date.value = data[0]['CreatedDate'] ?? '';
            user.value = data[0]['Username'] ?? '';
            siteName.value = data[0]['MstrSiteName'] ?? '';
            vehicleName.value = data[0]['CraneRegistrationNumber'] ?? '';
            ticketType.value = data[0]['Ticket_Type'] ?? '';
            ticketHeader.value = data[0]['TicketHeader'] ?? '';
            ticketDec.value = data[0]['Description'] ?? '';
            priority.value = data[0]['Priority'] ?? '';
            assignTo.value = data[0]['AssigneesName'] ?? '';

            headerList.addAll(data.cast<Map<String, dynamic>>());
          }
        } else {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message']);
        }
      } else {
        // No network connectivity

        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      CustomSnackBarHelper.showGetXCustomSnackBarCatch(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchDataCheckList(String vehicleId) async {
    try {
      if (await Network.isConnected()) {
        isLoading.value = true;
        lstAddCheckList.clear();

        Map<String, dynamic> param = {
          'CraneTicketID': vehicleId,
        };

        var response = await DioClient().getQueryParam(vehicleTicketCheckListURL, queryParams: param);

        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          final data = response['data'];
          if (data != null && data is List) {
            lstAddCheckList.addAll(data.cast<Map<String, dynamic>>());
          }
        } else {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message']);
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      CustomSnackBarHelper.showGetXCustomSnackBarCatch(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }
}
