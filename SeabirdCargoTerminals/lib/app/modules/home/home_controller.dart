import 'dart:ffi';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:seabird_cargo_terminals/app/modules/home/models/page_access_model.dart';
import 'package:seabird_cargo_terminals/app/widgets/custom_snackbar.dart';

import '../../../utils/preference_utils.dart';
import '../../core/network/dio_client.dart';
import '../../core/network/endpoints.dart';
import '../../routes/app_routes.dart';
import '../container_tracking/views/container_tracking_view.dart';
import '../gp_confirmation/views/gp_confirmation_view.dart';
import '../gp_download/views/gp_download_view.dart';

class HomeController extends GetxController {
  RxList<String> appBarTitles = <String>[].obs;
  RxList<Widget> pages = <Widget>[].obs;
  RxList<Icon> iconList = <Icon>[].obs;
  RxList<bool> visibilityFlags = <bool>[].obs;
  List<BottomNavigationBarItem> navItems = <BottomNavigationBarItem>[].obs;

  RxInt selectedIndex = 0.obs;

  @override
  void onInit() {
    super.onInit();
    fetchPageAccess();
  }

  void handleLogout() {
    PreferenceUtils.setIsLogin(false);
    PreferenceUtils.clearAllPreferences();
    CustomSnackBarHelper.showGetXCustomSnackBar(message: "Logout successfully");
    Get.offAllNamed(AppRoutes.login);
  }

  Future<bool> fetchPageAccess() async {
    try {
      Map<String, String> param = {
        "login_id": PreferenceUtils.getLoginUserId(),
        "user_type": PreferenceUtils.getLoginUserType(),
      };
      print(param);
      var json = await DioClient().getQueryParam(getPageAccess, queryParams: param);
      print(json);
      PageMenuResponse response = PageMenuResponse.fromJson(json);
      if (response.statusCode == 200 && response.status.toLowerCase() == "ok") {
        var data = response.data;
        appBarTitles.clear();
        pages.clear();
        iconList.clear();
        visibilityFlags.clear();
        navItems.clear();
        for (int i = 0; i < data.length; i++) {
          if (data[i].mobilePageMenuId == 1 && data[i].flagView == true) {
            visibilityFlags.add(data[i].flagView);
            pages.add(ContainerTrackingView());
            appBarTitles.add(data[i].menuName);
            iconList.add(Icon(Icons.track_changes));
          } else if (data[i].mobilePageMenuId == 2 && data[i].flagView == true) {
            visibilityFlags.add(data[i].flagView);

            pages.add(GPConfirmationView());
            appBarTitles.add(data[i].menuName);
            iconList.add(Icon(Icons.check_circle));
          } else if (data[i].mobilePageMenuId == 3 && data[i].flagView == true) {
            visibilityFlags.add(data[i].flagView);
            pages.add(GpDownloadView());
            appBarTitles.add(data[i].menuName);
            iconList.add(Icon(Icons.download));
          }
        }
        for (int i = 0; i < visibilityFlags.length; i++) {
          if (visibilityFlags[i]) {
            navItems.add(BottomNavigationBarItem(
              icon: Icon(iconList[i].icon),
              label: appBarTitles.length > i ? appBarTitles[i] : 'Menu $i', // fallback to avoid index out of range
            ));
          }
        }
        return true;
      }
      return false;
    } catch (e) {
      print(e);
      return false;
    }
  }
}
