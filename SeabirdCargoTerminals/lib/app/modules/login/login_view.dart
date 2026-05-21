import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:seabird_cargo_terminals/app/config/color_config.dart';
import 'package:seabird_cargo_terminals/app/modules/login/login_controller.dart';
import 'package:seabird_cargo_terminals/app/widgets/custom_button.dart';

class LoginViewScreen extends StatelessWidget {
  const LoginViewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final LoginController controller = Get.find<LoginController>();

    return SafeArea(
      child: Scaffold(
        body: Center(
          child: Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: ColorConfig.cardBackGround2,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(1),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Image.asset(
                    'assets/images/logo.webp',
                    width: double.infinity,
                    fit: BoxFit.contain,
                  ).paddingAll(25),
                  const SizedBox(height: 10),
                  Obx(() => TextFormField(
                        controller: controller.usernameController,
                        textInputAction: TextInputAction.next,
                        onChanged: (v) {
                          controller.usernameErrorText.value = v.isNotEmpty ? '' : 'Please enter username';
                        },
                        decoration: InputDecoration(
                          labelText: "Username",
                          prefixIcon: const Icon(Icons.person),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                          errorText: controller.usernameErrorText.value.isNotEmpty ? controller.usernameErrorText.value : null,
                        ),
                      )),
                  const SizedBox(height: 20),
                  Obx(() => TextFormField(
                        controller: controller.passwordController,
                        textInputAction: TextInputAction.done,
                        obscureText: controller.isObscured.value,
                        onChanged: (v) {
                          controller.passwordErrorText.value = v.isNotEmpty ? '' : 'Please enter password';
                        },
                        decoration: InputDecoration(
                          labelText: "Password",
                          prefixIcon: const Icon(Icons.lock),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                          errorText: controller.passwordErrorText.value.isNotEmpty ? controller.passwordErrorText.value : null,
                          suffixIcon: IconButton(
                            icon: Icon(controller.isObscured.value ? Icons.visibility_off : Icons.visibility),
                            onPressed: controller.toggleObscured,
                          ),
                        ),
                      )),
                  const SizedBox(height: 20),
                  Obx(() => CustomButton(
                        buttonText: "Login",
                        onPressed: controller.login,
                        isLoading: controller.isLoading.value,
                        isDisable: controller.isDisable.value,
                      )),
                  const SizedBox(height: 5),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
