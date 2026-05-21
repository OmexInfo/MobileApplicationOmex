import 'package:get/get.dart';
import '../../../data/repositories/user_repository.dart';
import '../controllers/change_password_controller.dart';
import '../controllers/login_controller.dart';

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<UserRepository>(() => UserRepository());
    Get.lazyPut<LoginController>(() => LoginController(userRepository: Get.find()));
    Get.lazyPut<ChangePasswordController>(() => ChangePasswordController(userRepository: Get.find()));
  }
}
