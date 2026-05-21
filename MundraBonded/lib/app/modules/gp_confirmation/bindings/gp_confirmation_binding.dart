import 'package:get/get.dart';
import 'package:get/get_instance/src/bindings_interface.dart';

import '../controllers/gp_confirmation_controller.dart';

class GPConfirmationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => GPConfirmationController());
  }
}
