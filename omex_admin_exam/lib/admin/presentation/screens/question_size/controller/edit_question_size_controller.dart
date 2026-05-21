import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/utils/custom_snackbar.dart';
import '../../../../controller/data_mode_controller.dart';

class EditQuestionSizeController extends GetxController {
  // Dependencies
  final DataModeAdminPanelController dataModeAdminPanelController = Get.put(
    DataModeAdminPanelController(),
  );

  // Text Controllers
  final TextEditingController mcqController = TextEditingController();
  final TextEditingController trueFalseController = TextEditingController();
  final TextEditingController questionOnlyController = TextEditingController();

  // Form Key
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  // Reactive State
  final RxBool isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    _loadCurrentSizes();
  }

  @override
  void onClose() {
    mcqController.dispose();
    trueFalseController.dispose();
    questionOnlyController.dispose();
    super.onClose();
  }

  Future<void> _loadCurrentSizes() async {
    try {
      isLoading.value = true;

      final docSnapshot =
          await FirebaseFirestore.instance
              .collection(dataModeAdminPanelController.mainAdminRootName)
              .doc('questionsSize')
              .get();

      if (docSnapshot.exists) {
        final data = docSnapshot.data();
        if (data != null) {
          mcqController.text = data['mcq']?.toString() ?? '';
          trueFalseController.text = data['trueFalse']?.toString() ?? '';
          questionOnlyController.text = data['questionOnly']?.toString() ?? '';
        }
      }
    } catch (e) {
      debugPrint('Failed to load question sizes: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> saveQuestionSize() async {
    if (!formKey.currentState!.validate()) return;

    try {
      isLoading.value = true;

      final mcqSize = mcqController.text.trim();
      final trueFalseSize = trueFalseController.text.trim();
      final questionOnlySize = questionOnlyController.text.trim();

      await FirebaseFirestore.instance
          .collection(dataModeAdminPanelController.mainAdminRootName)
          .doc('questionsSize')
          .set({
            'mcq': mcqSize,
            'trueFalse': trueFalseSize,
            'questionOnly': questionOnlySize,
          }, SetOptions(merge: true));

      SnackbarUtil.show(
        title: 'Success',
        message: 'Question size update successfully..!',
        backgroundColor: Colors.green,
      );
    } catch (e) {
      SnackbarUtil.show(
        title: 'Error',
        message: 'Failed to update: $e',
        backgroundColor: Colors.redAccent,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
