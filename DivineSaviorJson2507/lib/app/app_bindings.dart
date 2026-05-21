import 'package:divine_savior_2507/data/providers/dio_client.dart';
import 'package:get/get.dart';


class AppBindings extends Bindings {
  @override
  void dependencies() {
    Get.put<DioClient>(DioClient());
  }
}
