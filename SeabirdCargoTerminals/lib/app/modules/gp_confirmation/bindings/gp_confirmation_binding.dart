import 'package:get/get.dart';
import 'package:get/get_instance/src/bindings_interface.dart';
import 'package:seabird_cargo_terminals/app/modules/gp_confirmation/controllers/gp_confirmation_controller.dart';

class GPConfirmationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => GPConfirmationController());
  }
}
