import 'package:get/get.dart';
import 'package:suri_agro_fresh/utils/preference_utils.dart';
import '../helper/cart_database.dart';
import '../model/unit_list_response.dart';
import '../services/api_service.dart';
import '../utils/custom_snackbar.dart';

class HomeController extends GetxController {
  final fcmToken = ''.obs;
  final userName = ''.obs;
  final unitName = ''.obs;

  final crossAxisCount = 2.obs;
  final childAspectRatio = 1.0.obs;
  final selectedUnitName = 'R-Rai'.obs;
  final selectedUnitCode = 'R'.obs;
  final unitList = <UnitData>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadInitialData();
  }

  Future<void> selectUnit(UnitData unit) async {
    PreferenceUtils.setUnitCode(unit.unitCode);
    PreferenceUtils.setUnitName(unit.unitName);
    PreferenceUtils.setUnitId(unit.unitId);
    selectedUnitName.value = unit.unitName;
    await CartDatabase.instance.clearCart();
  }

  void _loadInitialData() {
    fcmToken.value = PreferenceUtils.getFcmToken();
    userName.value = PreferenceUtils.getLoginUserName();
    unitName.value = PreferenceUtils.getUnitName();
    fetchUnitNames();
  }

  Future<void> fetchUnitNames() async {
    try {
      final response = await ApiService.getUnitName2({'userId':PreferenceUtils.getLoginUserId(),'isAdmin':PreferenceUtils.getIsAdmin()});
      if (response != null && response.data.isNotEmpty) {
        unitList.assignAll(response.data as List<UnitData>);
        selectedUnitName.value = PreferenceUtils.getUnitName();
        selectedUnitCode.value = PreferenceUtils.getUnitCode();
      }
    } catch (e) {
      printError(info: "Error in fetchUnitNames: $e");
    }
  }

  void updateGridConfig(double screenWidth) {
    if (screenWidth < 600) {
      childAspectRatio.value = 1.0;
      crossAxisCount.value = 2;
    } else if (screenWidth < 800) {
      childAspectRatio.value = 1.1;
      crossAxisCount.value = 3;
    } else {
      childAspectRatio.value = 1.15;
      crossAxisCount.value = 4;
    }
  }

  Future<void> handleLogout() async {
    PreferenceUtils.clearAllPreferences();
    await CartDatabase.instance.clearCart();

    Get.offAllNamed("/login"); // Or use AppRoutes.login
    CustomSnackBarHelper.showGetXCustomSnackBar(message: "You have been logged out", backgroundColor: Get.theme.colorScheme.error);
  }
}
