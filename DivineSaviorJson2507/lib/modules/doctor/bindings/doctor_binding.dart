import 'package:get/get.dart';
import '../controllers/edit_doctor_controller.dart';

class DoctorBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<EditDoctorController>(() => EditDoctorController());
  }
}
