import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/change_password_controller.dart';

class ChangePasswordView extends GetView<ChangePasswordController> {
  const ChangePasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Change Password'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: controller.oldPasswordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Old Password'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller.newPasswordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'New Password'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller.confirmNewPasswordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Confirm New Password'),
            ),
            const SizedBox(height: 24),
            Obx(
              () => controller.message.value.isNotEmpty
                  ? Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: Text(
                        controller.message.value,
                        style: TextStyle(color: controller.message.value.contains('successfully') ? Colors.green : Colors.red),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            Obx(
              () => ElevatedButton(
                onPressed: controller.isLoading.value ? null : controller.changePassword,
                child: controller.isLoading.value ? const CircularProgressIndicator() : const Text('Change Password'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
