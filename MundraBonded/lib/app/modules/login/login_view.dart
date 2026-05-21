import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/color_config.dart';
import '../../core/network/api_constants.dart';
import '../../widgets/custom_button.dart';
import 'login_controller.dart';

class LoginViewScreen extends StatelessWidget {
  const LoginViewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final LoginController controller = Get.find<LoginController>();
    final screenHeight = MediaQuery.of(context).size.height;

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
                    height: screenHeight * 0.15,
                    'assets/images/logo.webp',
                    width: double.infinity,
                    fit: BoxFit.contain,
                  ).paddingAll(20),
                  Center(
                    child: Text(
                      "Bonded Warehouse - ${ApiConstants.appFlavor.name}",
                      style: TextStyle(
                        fontSize: 20,
                        color: ColorConfig.darkColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Obx(
                    () => TextFormField(
                      controller: controller.usernameController,
                      textInputAction: TextInputAction.next,
                      onChanged: (v) {
                        controller.usernameErrorText.value =
                            v.isNotEmpty ? '' : 'Please enter username';
                      },
                      decoration: InputDecoration(
                        labelText: "Username",
                        prefixIcon: const Icon(Icons.person),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
                        errorText:
                            controller.usernameErrorText.value.isNotEmpty
                                ? controller.usernameErrorText.value
                                : null,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Obx(
                    () => TextFormField(
                      controller: controller.passwordController,
                      textInputAction: TextInputAction.next,
                      obscureText: controller.isObscured.value,
                      onChanged: (v) {
                        controller.passwordErrorText.value =
                            v.isNotEmpty ? '' : 'Please enter password';
                      },
                      decoration: InputDecoration(
                        labelText: "Password",
                        prefixIcon: const Icon(Icons.lock),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
                        errorText:
                            controller.passwordErrorText.value.isNotEmpty
                                ? controller.passwordErrorText.value
                                : null,
                        suffixIcon: IconButton(
                          icon: Icon(
                            controller.isObscured.value ? Icons.visibility_off : Icons.visibility,
                          ),
                          onPressed: controller.toggleObscured,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 50,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: Colors.grey.shade400),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Obx(
                                  () => Center(
                                    child: Text(
                                      controller.captchaText.value,
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.blue.shade800,
                                        letterSpacing: 2,
                                        decoration: TextDecoration.lineThrough,
                                        decorationColor: Colors.grey.withOpacity(0.3),
                                        shadows: [
                                          Shadow(
                                            color: Colors.grey.withOpacity(0.5),
                                            offset: const Offset(1, 1),
                                            blurRadius: 1,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                Row(
                                  children: [
                                    Container(height: 30, width: 1, color: Colors.grey.shade300),
                                    const SizedBox(width: 10),
                                    IconButton(
                                      onPressed: controller.generateCaptcha,
                                      icon: const Icon(Icons.refresh, color: Colors.blue),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),
                        Obx(
                          () => TextFormField(
                            controller: controller.captchaController,
                            textInputAction: TextInputAction.done,
                            onChanged: (v) {
                              controller.captchaErrorText.value =
                                  v.isNotEmpty ? '' : 'Please enter captcha';
                            },
                            decoration: InputDecoration(
                              labelText: "Enter CAPTCHA",
                              prefixIcon: const Icon(Icons.security),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              errorText:
                                  controller.captchaErrorText.value.isNotEmpty
                                      ? controller.captchaErrorText.value
                                      : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Obx(
                    () => CustomButton(
                      buttonText: "Login",
                      onPressed: controller.login,
                      isLoading: controller.isLoading.value,
                      isDisable: controller.isDisable.value,
                    ),
                  ),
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
