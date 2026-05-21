import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/utils/custom_snackbar.dart';
import '../../../../controller/data_mode_controller.dart';

class EditInterviewTimerController extends GetxController {
  final DataModeAdminPanelController dataModeAdminPanelController = Get.put(
    DataModeAdminPanelController(),
  );

  final TextEditingController minutesController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final RxBool isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    _loadCurrentTimer();
  }

  @override
  void onClose() {
    minutesController.dispose();
    super.onClose();
  }

  Future<void> _loadCurrentTimer() async {
    try {
      isLoading.value = true;

      final doc = await FirebaseFirestore.instance
          .collection(dataModeAdminPanelController.mainAdminRootName)
          .doc('examTimer')
          .get();

      if (doc.exists && doc.data() != null) {
        // Stored as "HH:MM:SS" or plain minutes string — handle both
        final raw = doc.data()!['time']?.toString() ?? '';
        if (raw.contains(':')) {
          // Parse HH:MM:SS → total minutes
          final parts = raw.split(':');
          final hours = int.tryParse(parts[0]) ?? 0;
          final minutes = int.tryParse(parts[1]) ?? 0;
          minutesController.text = (hours * 60 + minutes).toString();
        } else {
          minutesController.text = raw;
        }
      }
    } catch (e) {
      debugPrint('Failed to load exam timer: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> saveTimer() async {
    if (!formKey.currentState!.validate()) return;

    try {
      isLoading.value = true;

      final minutes = minutesController.text.trim();

      await FirebaseFirestore.instance
          .collection(dataModeAdminPanelController.mainAdminRootName)
          .doc('examTimer')
          .set({'time': minutes}, SetOptions(merge: true));

      SnackbarUtil.show(
        title: 'Success',
        message: 'Exam timer updated successfully!',
        backgroundColor: Colors.green,
      );
    } catch (e) {
      SnackbarUtil.show(
        title: 'Error',
        message: 'Failed to update timer: $e',
        backgroundColor: Colors.redAccent,
      );
    } finally {
      isLoading.value = false;
    }
  }
}