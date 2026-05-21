import 'package:fleet_management/component/network_controller.dart';
import 'package:get/get.dart';

class DependencyInjection {

  static void init() {
    Get.put<NetworkController>(NetworkController(),permanent:true);
  }
}