import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/repositories/user_repository.dart';

class ChangePasswordController extends GetxController {
  final UserRepository userRepository;

  ChangePasswordController({required this.userRepository});

  final TextEditingController oldPasswordController = TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmNewPasswordController = TextEditingController();
  var isLoading = false.obs;
  var message = ''.obs;

  void changePassword() async {
    isLoading.value = true;
    message.value = '';

    if (newPasswordController.text != confirmNewPasswordController.text) {
      message.value = 'New passwords do not match.';
      isLoading.value = false;
      return;
    }

    final success = await userRepository.changePassword(oldPasswordController.text, newPasswordController.text);

    if (success) {
      message.value = 'Password changed successfully!';
    } else {
      message.value = 'Failed to change password. Please try again.';
    }
    isLoading.value = false;
  }

  @override
  void onClose() {
    oldPasswordController.dispose();
    newPasswordController.dispose();
    confirmNewPasswordController.dispose();
    super.onClose();
  }
}
