import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:divine_savior_2507/utils/color_config.dart';
import 'package:divine_savior_2507/widget/widget/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';

import '../../../utils/preference_utils.dart';
import '../controllers/login_controller.dart';

class LoginView extends GetView<LoginController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    if (Platform.isAndroid) {
      controller.requestNotificationPermission1();
    } else if (Platform.isIOS) {
      controller.requestNotificationPermission1();
    }
    controller.printDeviceId();

    final screenSize = MediaQuery.of(context).size;
    final screenWidth = screenSize.width;
    final screenHeight = screenSize.height;
    final isTablet = screenWidth > 600;
    final isLandscape = screenWidth > screenHeight;

    return Scaffold(
      body: SingleChildScrollView(
        child: Container(
          constraints: BoxConstraints(minHeight: screenHeight),
          width: screenWidth,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [ColorConfig.startGrColor, ColorConfig.endGrColor],
            ),
          ),
          child: SafeArea(
            child: Center(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isTablet ? screenWidth * 0.2 : 24.0,
                  vertical: isLandscape ? 16.0 : 24.0,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: isTablet ? 500 : double.infinity),
                  child: Card(
                    elevation: 8,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
                    child: Padding(
                      padding: EdgeInsets.all(isTablet ? 32.0 : 24.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Title
                          Text(
                            'Log in to your account',
                            style: TextStyle(
                              fontSize: isTablet ? 22 : 18,
                              color: const Color(0xFF424242),
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center,
                          ),

                          SizedBox(height: isLandscape ? 16 : 24),

                          LayoutBuilder(
                            builder: (context, constraints) {
                              double imageHeight;
                              if (isLandscape) {
                                imageHeight = screenHeight * 0.2;
                              } else if (isTablet) {
                                imageHeight = 200;
                              } else {
                                imageHeight = screenHeight * 0.2;
                              }
                              imageHeight = imageHeight.clamp(100.0, 250.0);

                              return CachedNetworkImage(
                                imageUrl: PreferenceUtils.getLoginScreenBGImage(),
                                height: imageHeight,
                                errorWidget: (context, url, error) => SizedBox(
                                  height: imageHeight,
                                  child: Center(
                                    child: Image.asset(
                                      'assets/images/ic_logo.png',
                                      fit: BoxFit.fitWidth,
                                      height: imageHeight * 0.8,
                                    ),
                                  ),
                                ),
                                fit: BoxFit.fitWidth,
                                placeholder: (context, url) => SizedBox(
                                  height: imageHeight,
                                  child: const Center(child: CircularProgressIndicator()),
                                ),
                              );
                            },
                          ),

                          SizedBox(height: isLandscape ? 16 : 24),

                          buildInputField(
                            controller: controller.usernameController,
                            hintText: "Email or Username",
                            icon: FontAwesomeIcons.solidUser,
                            keyboardType: TextInputType.emailAddress,
                            context: context,
                            isTablet: isTablet,
                          ),

                          SizedBox(height: isTablet ? 20 : 16),

                          Obx(
                            () => buildInputField(
                              controller: controller.passwordController,
                              hintText: "Password",
                              icon: FontAwesomeIcons.lock,
                              obscureText: controller.isObscured.value,
                              suffixIcon: GestureDetector(
                                onTap: toggleObscured,
                                child: Padding(
                                  padding: EdgeInsets.all(isTablet ? 14 : 12),
                                  child: FaIcon(
                                    controller.isObscured.value
                                        ? FontAwesomeIcons.eye
                                        : FontAwesomeIcons.eyeSlash,
                                    color: ColorConfig.lightPrimaryColor,
                                    size: isTablet ? 22 : 20,
                                  ),
                                ),
                              ),
                              context: context,
                              isTablet: isTablet,
                            ),
                          ),
                          SizedBox(height: isLandscape ? 20 : 24),
                          Obx(
                            () => controller.message.value.isNotEmpty
                                ? Padding(
                                    padding: const EdgeInsets.only(bottom: 16.0),
                                    child: Text(
                                      controller.message.value,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: controller.message.value.contains('successful')
                                            ? Colors.green
                                            : Colors.red,
                                        fontSize: isTablet ? 16 : 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  )
                                : const SizedBox.shrink(),
                          ),

                          SizedBox(
                            width: double.infinity,
                            height: isTablet ? 60 : 48,
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                color: ColorConfig.lightPrimaryColor,
                              ),
                              child: Obx(
                                () => TextButton(
                                  onPressed: () async {
                                    loginFunc(context);
                                  },
                                  style: TextButton.styleFrom(
                                    padding: EdgeInsets.symmetric(vertical: isTablet ? 16 : 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: controller.isLoading.value
                                      ? SizedBox(
                                          height: isTablet ? 24 : 20,
                                          width: isTablet ? 24 : 20,
                                          child: const CircularProgressIndicator(
                                            strokeWidth: 1,
                                            color: Colors.white,
                                          ),
                                        )
                                      : Text(
                                          'Log In',
                                          style: TextStyle(
                                            fontSize: isTablet ? 20 : 18,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void loginFunc(BuildContext context) {
    if (controller.isLoading.value) {
      return;
    } else {
      if (controller.usernameController.text.isEmpty) {
        CustomSnackBarHelper.snackBarErrorMsg(context, "Please input email or username.");
        return;
      } else if (controller.passwordController.text.isEmpty ||
          controller.passwordController.text.length < 4) {
        CustomSnackBarHelper.snackBarErrorMsg(context, "Please input valid password.");
        return;
      } else {
        controller.login2();
      }
    }
  }

  Widget buildInputField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    required BuildContext context,
    required bool isTablet,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? suffixIcon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscureText,
        style: TextStyle(
          fontSize: isTablet ? 18 : 16,
          fontWeight: FontWeight.w500,
          color: Colors.grey[600],
        ),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(
            color: Colors.grey[600],
            fontSize: isTablet ? 16 : 14,
            fontWeight: FontWeight.w500,
          ),
          prefixIcon: Container(
            margin: EdgeInsets.all(isTablet ? 10 : 8),
            padding: EdgeInsets.all(isTablet ? 10 : 8),
            child: FaIcon(icon, size: isTablet ? 22 : 20, color: Theme.of(context).primaryColor),
          ),
          suffixIcon: suffixIcon,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
            borderSide: BorderSide(color: Colors.red),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
            borderSide: BorderSide(color: Theme.of(context).primaryColor, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
            borderSide: const BorderSide(color: Colors.red, width: 2),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
            borderSide: const BorderSide(color: Colors.red, width: 2),
          ),
          disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          contentPadding: EdgeInsets.symmetric(
            vertical: isTablet ? 20.0 : 16.0,
            horizontal: isTablet ? 20.0 : 16.0,
          ),
        ),
      ),
    );
  }

  void toggleObscured() {
    controller.isObscured.value = !controller.isObscured.value;
  }
}
