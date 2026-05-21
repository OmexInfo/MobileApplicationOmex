import 'package:get/get.dart';
import 'package:seabird_cargo_terminals/app/modules/gp_download/controllers/gp_download_controller.dart';

class GPCDownloadBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => GPDownloadController());
  }
}
