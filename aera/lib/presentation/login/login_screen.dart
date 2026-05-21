import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:neubrutalism_ui/neubrutalism_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/api_service.dart';
import '../../widgets/custom_snackbar.dart';
import '../Dashboard/dashboard_screen.dart';
import '../forget_password/forget_password_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _isPasswordVisible = false;

  @override
  void initState() {
    super.initState();
    _usernameController.text = "";
    _passwordController.text = "";
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    try {
      final response = await ApiService.login(
        username: username,
        password: password,
      );

      if (response.success && response.data != null) {
        SnackbarUtil.show(
          title: "Success",
          message: response.message,
          backgroundColor: Colors.green,
        );

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', response.data!.token);
        await prefs.setInt('studentId', response.data!.studentId);
        await prefs.setString('role', response.data!.role);
        await prefs.setBool('isLoggedIn', true); // Save login state
        await prefs.setString('username', username); // Optional: save username

        Get.offAll(() => const StudentDashboard());
      } else {
        SnackbarUtil.show(
          isError: true,
          title: "Error",
          message: response.message,
          backgroundColor: Colors.redAccent,
        );
      }
    } catch (e) {
      SnackbarUtil.show(
        isError: true,
        title: "Error",
        message: "Something went wrong. Please try again.",
        backgroundColor: Colors.redAccent,
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Scaffold(
        resizeToAvoidBottomInset: true,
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
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset('assets/images/logo.png', height: 80),
                        const SizedBox(height: 24),
                        Text(
                          'Welcome to AERA',
                          style: const TextStyle(
                            fontSize: 24,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Automotive Machining Online Training',
                          style: TextStyle(fontSize: 14),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        _neuTextField(
                          title: "User Name",
                          controller: _usernameController,
                          hint: "Enter your username",
                        ),
                        const SizedBox(height: 16),
                        _neuTextField(
                          title: "Password",
                          controller: _passwordController,
                          hint: "Enter your password",
                          isPassword: true,
                        ),
                        Align(
                          alignment: Alignment.bottomRight,
                          child: TextButton(
                            onPressed: () {
                              Get.to(const ForgetScreen());
                            },
                            child: const Text(
                              'Forgot your password?',
                              style: TextStyle(
                                color: Color(0xFF1976D2),
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                        NeuTextButton(
                          borderRadius: BorderRadius.circular(12),
                          buttonColor: const Color(0xFFE53935),
                          borderColor: Colors.black,
                          borderWidth: 2,
                          shadowColor: Colors.black,
                          buttonHeight: 56,
                          buttonWidth: double.infinity,
                          enableAnimation: !_isLoading,
                          onPressed: _isLoading ? null : _handleSubmit,
                          text: _isLoading
                              ? Text(
                                  'Please wait...',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  'Submit',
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

  Widget _neuTextField({
    required String title,
    required TextEditingController controller,
    required String hint,
    bool isPassword = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 4),
          child: Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextFormField(
              controller: controller,
              obscureText: isPassword ? !_isPasswordVisible : false,
              cursorColor: Colors.black,
              textAlignVertical: TextAlignVertical.center,
              style: TextStyle(color: Colors.black, fontSize: 16),
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: hint,
                isCollapsed: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                suffixIcon: isPassword
                    ? IconButton(
                        icon: Icon(
                          _isPasswordVisible
                              ? Icons.visibility_rounded
                              : Icons.visibility_off_rounded,
                          color: Colors.black,
                        ),
                        onPressed: () {
                          setState(() {
                            _isPasswordVisible = !_isPasswordVisible;
                          });
                        },
                      )
                    : null,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
