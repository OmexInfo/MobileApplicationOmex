import 'package:fleet_management/api/dio_client.dart';
import 'package:fleet_management/utils/constants.dart';
import 'package:fleet_management/utils/network.dart';
import 'package:fleet_management/utils/preference_utils.dart';
import 'package:fleet_management/utils/url.dart';
import 'package:fleet_management/widget/custom_snackbar.dart';
import 'package:get/get.dart';

class NotificationViewController extends GetxController {
  var notificationList = <Map<String, dynamic>>[].obs;
  var isLoading = false.obs;
  var statusCode = 0;

  bool snackBarShow = false;

  Future<void> fetchData() async {
    try {
      if (await Network.isConnected()) {
        isLoading.value = true;

        Map<String, dynamic> param = {
          'UserID': PreferenceUtils.getLoginUserId(),
        };

        var response = await DioClient()
            .getQueryParam(notificationListURL, queryParams: param);

        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          final data = response['data'];
          notificationList.clear();
          if (data != null && data is List) {
            notificationList.addAll(data.cast<Map<String, dynamic>>());
          }
        } else {
          statusCode = response['StatusCode'];
          snackBarShow = true;
          // Handle error

          if (response['StatusCode'] == 204) {
          } else {
            CustomSnackBarHelper.showGetXCustomSnackBar(
                message: response['Message']);
          }
        }
      } else {
        snackBarShow = true;
        // No network connectivity

        CustomSnackBarHelper.showGetXCustomSnackBar(
            message: Constants.networkMsg);
      }
    } catch (e) {
      snackBarShow = true;

      // Handle error

      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteNotificationAPICall(
    String historyId,
  ) async {
    try {
      if (await Network.isConnected()) {
        Map<String, dynamic> param = {
          "UserID": PreferenceUtils.getLoginUserId(),
          "NotificationHistoryID": historyId,
        };

        var response = await DioClient().post(deleteNotificationURL, param);

        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          snackBarShow = true;

          //CustomSnackBarHelper.showGetXCustomSnackBar(
          //    message: response['Message'], backgroundColor: Colors.green);
        } else {
          snackBarShow = true;

          // Handle error

          CustomSnackBarHelper.showGetXCustomSnackBar(
              message: response['Message']);
        }
      } else {
        snackBarShow = true;

        // No network connectivity

        CustomSnackBarHelper.showGetXCustomSnackBar(
            message: Constants.networkMsg);
      }
    } catch (e) {
      snackBarShow = true;

      // Handle error

      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    }
  }

  Future<void> readNotificationAPICall(
    String notificationHistoryId,
  ) async {
    try {
      if (await Network.isConnected()) {
        Map<String, dynamic> param = {
          "UserID": PreferenceUtils.getLoginUserId(),
          "NotificationHistoryID": notificationHistoryId,
        };

        var response = await DioClient().post(readnotification, param);

        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          snackBarShow = true;
        } else {
          snackBarShow = true;
          CustomSnackBarHelper.showGetXCustomSnackBar(
              message: response['Message']);
        }
      } else {
        snackBarShow = true;
        CustomSnackBarHelper.showGetXCustomSnackBar(
            message: Constants.networkMsg);
      }
    } catch (e) {
      snackBarShow = true;
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    }
  }

  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    fetchData();
  }
}
