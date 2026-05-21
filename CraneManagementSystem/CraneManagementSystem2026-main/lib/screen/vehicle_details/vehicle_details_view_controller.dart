import 'package:fleet_management/api/dio_client.dart';
import 'package:fleet_management/utils/constants.dart';
import 'package:fleet_management/utils/network.dart';
import 'package:fleet_management/utils/preference_utils.dart';
import 'package:fleet_management/utils/url.dart';
import 'package:fleet_management/widget/custom_snackbar.dart';
import 'package:get/get.dart';

class VehicleDetailsViewController extends GetxController {
  var isLoading = true.obs;
  var statusCode = 0;
  var vehicleNumberList = <Map<String, dynamic>>[].obs;

  Future<void> _fetchDashboardData(String siteID, String vehicleStatusId, String type) async {
    try {
      isLoading.value = true;

      if (await Network.isConnected()) {
        Map<String, dynamic> param = {
          'MstrSiteID': siteID,
          'Crane_StatusID': vehicleStatusId,
          'DashboardType': type,
        };

        var response = await DioClient().getQueryParam(dashboardVehicleListURL, queryParams: param);

        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          final data = response['data'];
          if (data != null && data is Map<String, dynamic>) {
            final numberArray = data['LSTCraneData'];
            if (numberArray != null && numberArray is List) {
              vehicleNumberList.addAll(numberArray.cast<Map<String, dynamic>>());
            }
          }
        } else {
          statusCode = response['StatusCode'];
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

  @override
  void onInit() {
    super.onInit();
    _fetchDashboardData(PreferenceUtils.getLoginSiteId(), Get.arguments['Machine_StatusID'], Get.arguments['DashboardType']);
  }
}
