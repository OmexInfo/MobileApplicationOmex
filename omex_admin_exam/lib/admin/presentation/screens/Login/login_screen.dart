import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:omex_admin_exam/common/device_type_utils.dart';
import 'package:omex_admin_exam/core/constants/color.dart';

import '../../../../core/constants/strings.dart';
import 'controller/login_controller.dart';
import 'widget/login_textfield_widget.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  LoginController loginController = Get.put(LoginController());
  bool obscurePassword = true;

  @override
  void initState() {
    super.initState();
    loginController.checkLoginStatus();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isTablet = size.width > 600 && size.width < 1200;
    final isDesktop = size.width >= 1200;
    final isMobile = size.width <= 600;

    final horizontalPadding = DeviceUtils.getHorizontalPadding(context);
    final cardMaxWidth = DeviceUtils.getCardMaxWidth(size.width);

    return SafeArea(
      top: false,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                    vertical: isMobile ? 20 : 40,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - (isMobile ? 40 : 80),
                      maxWidth: cardMaxWidth,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Image.asset(
                          appImageIcon,
                          height: isMobile ? 150 : (isTablet ? 300 : 120),
                          fit: BoxFit.contain,
                        ),
                        SizedBox(height: 30),
                        Text(
                          'Sign in to your admin account',
                          style: TextStyle(
                            fontSize: 20,
                            color: Colors.grey[600],
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 30),

                        Container(
                          width: double.infinity,
                          constraints: BoxConstraints(
                            maxWidth: isDesktop ? 450 : double.infinity,
                          ),
                          padding: EdgeInsets.all(
                            isMobile
                                ? 20
                                : isTablet
                                ? 28
                                : 32,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(
                              isMobile
                                  ? 12
                                  : isTablet
                                  ? 16
                                  : 20,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.08),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              LoginTextFieldWidget(
                                controller: loginController.emailController,
                                labelText: 'Email',
                                hintText: 'Enter your email',
                                prefixIcon: Icons.email_outlined,
                                keyboardType: TextInputType.emailAddress,
                                isMobile: isMobile,
                              ),
                              SizedBox(height: isMobile ? 16 : 20),

                              LoginTextFieldWidget(
                                controller: loginController.passwordController,
                                labelText: 'Password',
                                hintText: 'Enter your password',
                                prefixIcon: Icons.lock_outline,
                                obscureText: obscurePassword,
                                isMobile: isMobile,
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    obscurePassword
                                        ? Icons.visibility_off
                                        : Icons.visibility,
                                    color: Colors.grey[600],
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      obscurePassword = !obscurePassword;
                                    });
                                  },
                                ),
                              ),
                              SizedBox(height: isMobile ? 20 : 24),

                              Obx(
                                () => SizedBox(
                                  width: double.infinity,
                                  height:
                                      isMobile
                                          ? 48
                                          : isTablet
                                          ? 52
                                          : 56,
                                  child: ElevatedButton(
                                    onPressed:
                                        loginController.isLoading.value
                                            ? null
                                            : () => loginController.onLogin(),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: appBarColor,
                                      foregroundColor: appBarTextColor,
                                      elevation: 3,
                                      shadowColor: appBarColor.withValues(
                                        alpha: 0.3,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          isMobile ? 10 : 12,
                                        ),
                                      ),
                                    ),
                                    child:
                                        loginController.isLoading.value
                                            ? SizedBox(
                                              width: 20,
                                              height: 20,
                                              child: CircularProgressIndicator(
                                                color: appBarTextColor,
                                                strokeWidth: 2,
                                              ),
                                            )
                                            : Text(
                                              'Sign In',
                                              style: TextStyle(
                                                fontSize: isMobile ? 14 : 16,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        if (isMobile) const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
