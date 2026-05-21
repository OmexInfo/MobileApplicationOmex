import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:neubrutalism_ui/neubrutalism_ui.dart';
import '../../services/api_service.dart';
import '../../widgets/custom_snackbar.dart';

class ForgetScreen extends StatefulWidget {
  const ForgetScreen({super.key});

  @override
  State<ForgetScreen> createState() => _ForgetScreenState();
}

class _ForgetScreenState extends State<ForgetScreen> {
  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  bool isLoading = false;

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  void _handleSubmit() async {
    if (!formKey.currentState!.validate()) return;

    final email = emailController.text.trim();

    if (email.isEmpty) {
      SnackbarUtil.show(
        isError: true,
        title: "Email required",
        message: "Please enter your email address",
        backgroundColor: Colors.redAccent,
      );
      return;
    }

    try {
      Get.dialog(
        const Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );

      final response = await ApiService.forgotPassword(email: email);

      // Close loader
      Get.back();

      if (response.success) {
        SnackbarUtil.show(
          title: "Success",
          message: response.message,
          backgroundColor: Colors.green,
        );

        // Go back to previous screen (optional)
        Get.back();
      } else {
        SnackbarUtil.show(
          isError: true,
          title: "Error",
          message: response.message,
          backgroundColor: Colors.redAccent,
        );
      }
    } catch (e) {
      // Ensure loader is closed
      if (Get.isDialogOpen ?? false) {
        Get.back();
      }

      SnackbarUtil.show(
        isError: true,
        title: "Error",
        message: "Something went wrong. Please try again.",
        backgroundColor: Colors.redAccent,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Scaffold(
        extendBodyBehindAppBar: true,
        resizeToAvoidBottomInset: true,
        appBar: AppBar(elevation: 0, backgroundColor: Colors.transparent),
        body: DecoratedBox(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage("assets/images/log-bg.jpg"),
              fit: BoxFit.cover,
            ),
          ),
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: NeuContainer(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                borderWidth: 2,
                borderColor: Colors.black,
                shadowColor: Colors.black,
                offset: const Offset(3, 3),
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset('assets/images/logo.png', height: 80),
                        const SizedBox(height: 24),
                        Text(
                          'Welcome to AERA',
                          style: GoogleFonts.anton(
                            textStyle: const TextStyle(
                              fontSize: 24,
                              color: Colors.black,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Automotive Machining Online Training',
                          style: TextStyle(fontSize: 14),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),

                        /// EMAIL FIELD
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(left: 4, bottom: 8),
                              child: Text(
                                'Email',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            NeuContainer(
                              color: Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(12),
                              borderWidth: 2,
                              borderColor: Colors.black,
                              shadowColor: Colors.black,
                              offset: const Offset(3, 3),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                child: TextFormField(
                                  controller: emailController,
                                  cursorColor: Colors.black,
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 16,
                                  ),
                                  decoration: const InputDecoration(
                                    border: InputBorder.none,
                                    hintText: 'Enter your email',
                                  ),
                                  // validator: (value) {
                                  //   if (value == null || value.isEmpty) {
                                  //     return 'Please enter your email';
                                  //   }
                                  //   return null;
                                  // },
                                ),
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 40),
                        NeuTextButton(
                          borderRadius: BorderRadius.circular(12),
                          buttonColor: const Color(0xFFE53935),
                          borderColor: Colors.black,
                          borderWidth: 3,
                          shadowColor: Colors.black,
                          buttonHeight: 56,
                          buttonWidth: double.infinity,
                          enableAnimation: true,
                          onPressed: isLoading ? null : _handleSubmit,
                          text: isLoading
                              ? Text(
                                  'Please wait...',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  'Send password',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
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
    );
  }
}
