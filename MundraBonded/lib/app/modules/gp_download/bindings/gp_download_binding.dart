import 'package:get/get.dart';

import '../controllers/gp_download_controller.dart';

class GPCDownloadBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => GPDownloadController());
  }
}
