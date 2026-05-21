import 'package:divine_savior_2507/modules/dashboard/controllers/dashboard_controller.dart';
import 'package:divine_savior_2507/modules/product/controllers/home_view_controller.dart';
import 'package:get/get.dart';

class DashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DashboardController>(() => DashboardController());
    Get.lazyPut<HomeViewController>(() => HomeViewController());
  }
}
