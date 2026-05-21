import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:suri_agro_fresh/controller/login_controller.dart';
import 'package:suri_agro_fresh/utils/custom_snackbar.dart';
import 'package:suri_agro_fresh/utils/preference_utils.dart';
import 'package:suri_agro_fresh/utils/utils.dart';

import '../model/unit_list_response.dart';
import '../utils/app_color.dart';
import '../utils/background_wrapper.dart';

class LoginScreen extends StatelessWidget {
  LoginScreen({super.key});

  final LoginController loginController = Get.put(LoginController());
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return BackgroundWrapper(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          right: false,
          left: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(12.0),
            child: Obx(() => Column(children: [const SizedBox(height: 20), _buildLogo(), const SizedBox(height: 30), _buildLoginForm()])),
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Column(
      children: [
        Image.asset('assets/images/splash_logo.png', height: 100, fit: BoxFit.contain),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset('assets/images/wow.png', width: 75, fit: BoxFit.contain),
              const SizedBox(width: 8),
              Image.asset('assets/images/enjoy.png', width: 75, fit: BoxFit.contain),
              const SizedBox(width: 8),
              Image.asset('assets/images/joy.png', width: 75, fit: BoxFit.contain),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLoginForm() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: getColorWithOpacity(Colors.black, 0.1), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 10),
            _buildTextField(
              controller: _usernameController,
              label: 'User Name',
              icon: Icons.person_outline,
              enabled: !loginController.isLoading.value,
              action: TextInputAction.next,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your username';
                }
                if (value.length < 3) {
                  return 'Username must be at least 3 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _passwordController,
              label: 'Password',
              icon: Icons.lock_outline,
              obscureText: loginController.obscurePassword.value,
              enabled: !loginController.isLoading.value,
              action: TextInputAction.done,
              suffixIcon: IconButton(
                icon: Icon(loginController.obscurePassword.value ? Icons.visibility : Icons.visibility_off),
                onPressed: () => loginController.obscurePassword.toggle(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your password';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildDropdown(
                    value: loginController.selectedUnitCode.value,
                    items: loginController.unitList,
                    label: 'Unit',
                    onChanged: (val) {
                      UnitData? unit = loginController.unitList.firstWhereOrNull((unit) => unit.unitCode == val);
                      if (unit != null) {
                        loginController.selectUnit(unit);
                        loginController.selectedUnitCode.value = val!;
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Obx(
                  () => Checkbox(
                    value: loginController.acceptedPrivacyPolicy.value,
                    onChanged: loginController.isLoading.value ? null : (value) => loginController.acceptedPrivacyPolicy.value = value!,
                    activeColor: AppColors.primaryColor,
                  ),
                ),
                const Text('I accept the'),
                TextButton(
                  onPressed: () {
                    Get.dialog(
                      AlertDialog(
                        title: const Text('Privacy Policy'),
                        content: const Text('Your data is handled responsibly and in accordance with our policies.'),
                        actions: [TextButton(onPressed: () => Get.back(), child: const Text('Close'))],
                      ),
                    );
                  },
                  child: const Text('Privacy Policy', style: TextStyle(decoration: TextDecoration.underline)),
                ),
              ],
            ),
            Row(
              children: [
                Obx(
                  () => Checkbox(
                    value: loginController.acceptedTermsConditions.value,
                    onChanged: loginController.isLoading.value ? null : (value) => loginController.acceptedTermsConditions.value = value!,
                    activeColor: AppColors.primaryColor,
                  ),
                ),
                const Text('I accept the'),
                TextButton(
                  onPressed: () {
                    Get.dialog(
                      AlertDialog(
                        title: const Text('Terms & Conditions'),
                        content: const Text('Your data is handled responsibly and in accordance with our policies.'),
                        actions: [TextButton(onPressed: () => Get.back(), child: const Text('Close'))],
                      ),
                    );
                  },
                  child: const Text('Terms & Conditions', style: TextStyle(decoration: TextDecoration.underline)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Obx(
              () => ElevatedButton(
                onPressed: loginController.isLoading.value ? null : _handleSignIn,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: loginController.isLoading.value
                    ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: AppColors.primaryColor)),
                          SizedBox(width: 12),
                          Text('Signing in...', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        ],
                      )
                    : const Text('Sign In', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: loginController.isLoading.value
                  ? null
                  : () {
                      _showForgotPasswordDialog();
                    },
              child: const Text('Forgot Password?', style: TextStyle(color: AppColors.primaryColor, letterSpacing: 1, fontSize: 14)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscureText = false,
    bool enabled = true,
    Widget? suffixIcon,
    String? Function(String?)? validator,
    required TextInputAction action,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      enabled: enabled,
      validator: validator,
      textInputAction: action,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: enabled ? AppColors.primaryColor : Colors.grey),
        suffixIcon: suffixIcon,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primaryColor, width: 2),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        filled: true,
        fillColor: enabled ? Colors.grey[50] : Colors.grey[100],
      ),
    );
  }

  Widget _buildDropdown({required String value, required List<UnitData> items, required void Function(String?)? onChanged, required String label}) {
    return DropdownButtonFormField<String>(
      value: value,
      isExpanded: true,
      items: items.map((item) => DropdownMenuItem(value: item.unitCode, child: Text(item.unitName))).toList(),
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primaryColor, width: 2),
        ),
        filled: true,
        fillColor: onChanged != null ? Colors.grey[50] : Colors.grey[100],
      ),
    );
  }

  void _handleSignIn() async {
    log(loginController.selectedUnitName.toString());
    loginController.clearError();
    if (!loginController.acceptedPrivacyPolicy.value) {
      Get.snackbar('Error', 'Please accept the Privacy Policy to proceed.', backgroundColor: Colors.redAccent, colorText: Colors.white);
      return;
    }
    if (!loginController.acceptedTermsConditions.value) {
      Get.snackbar('Error', 'Please accept the Terms & Conditions to proceed.', backgroundColor: Colors.redAccent, colorText: Colors.white);
      return;
    }
    if (_formKey.currentState!.validate()) {
      final success = await loginController.login(
        username: _usernameController.text.trim(),
        password: _passwordController.text,
        isTermsAndConditionAccept1: loginController.acceptedTermsConditions.value.toString(),
        isPrivacyPolicyAccept1: loginController.acceptedPrivacyPolicy.value.toString(),
        isWeb1: 'false',
        fcmToken: PreferenceUtils.getFcmToken(),
        deviceId: PreferenceUtils.getDeviceId(),
      );

      if (success) {
        Get.offAllNamed('/home');
        CustomSnackBarHelper.showGetXCustomSnackBar(message: 'Welcome, ${PreferenceUtils.getLoginUserName()}!', backgroundColor: AppColors.primaryColor);
      }
    }
  }

  void _showForgotPasswordDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('Forgot Password'),
        content: const Text('Please contact your administrator to reset your password.'),
        actions: [TextButton(onPressed: () => Get.back(), child: const Text('OK'))],
      ),
    );
  }

  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
  }
}
