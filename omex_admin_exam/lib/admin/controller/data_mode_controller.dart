import 'package:get/get.dart';

class DataModeAdminPanelController extends GetxController {
  final RxBool _isAdminMode = true.obs;
  bool get isAdminMode => _isAdminMode.value;

  final RxBool _isUserMode = true.obs;
  bool get isUserMode => _isUserMode.value;

  String get mainAdminRootName => _isAdminMode.value ? 'admin_data_test' : 'admin_data';
  String get mainUserRootName => _isUserMode.value ? 'user_data_test' : 'user_data';

  void toggleAdminMode() {
    _isAdminMode.toggle();
  }

  void toggleUserMode() {
    _isUserMode.toggle();
  }
}

class DataModeInterviewPanelController extends GetxController {
  final RxBool _isAdminMode = true.obs;
  bool get isAdminMode => _isAdminMode.value;

  final RxBool _isUserMode = true.obs;
  bool get isUserMode => _isUserMode.value;

  String get mainAdminRootName => _isAdminMode.value ? 'admin_data_test' : 'admin_data';
  String get mainUserRootName => _isUserMode.value ? 'user_data_test' : 'user_data';

  void toggleAdminMode() {
    _isAdminMode.toggle();
  }

  void toggleUserMode() {
    _isUserMode.toggle();
  }
}
