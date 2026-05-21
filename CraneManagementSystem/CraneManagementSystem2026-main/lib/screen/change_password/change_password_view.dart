import 'package:fleet_management/screen/change_password/change_password_controller.dart';
import 'package:fleet_management/screen/home/home_controller.dart';
import 'package:fleet_management/utils/preference_utils.dart';
import 'package:fleet_management/widget/custom_app_bar.dart';
import 'package:fleet_management/widget/custom_button.dart';
import 'package:fleet_management/widget/custom_snackbar.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class ChangePasswordViewScreen extends StatefulWidget {
  const ChangePasswordViewScreen({super.key});

  @override
  State<ChangePasswordViewScreen> createState() =>
      _ChangePasswordViewScreenState();
}

class _ChangePasswordViewScreenState extends State<ChangePasswordViewScreen> {
  final ChangePasswordController _controller =
      Get.put(ChangePasswordController());

  bool _isLoading = false;
  bool _isDisable = false;

  @override
  void dispose() {
    _controller.oldPasswordController.dispose();
    _controller.newPasswordController.dispose();
    _controller.confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvoked: (didPop) async {
        HomeController controller = Get.put(HomeController());
        try {
          await Future.wait([
            controller.fetchMenuData(),
            controller.fetchSiteNameAPICall(),
            controller.fetchDashboardData(
              PreferenceUtils.getLoginSiteId(),
            ),
          ]);

          if (kDebugMode) {
            print("Dash controller All API calls completed");
          }
        } catch (error) {
          //if (kDebugMode) {
          //print("Error occurred: $error");
          await Future.wait([
            controller.fetchMenuData(),
            controller.fetchSiteNameAPICall(),
            controller.fetchDashboardData(PreferenceUtils.getLoginSiteId()),
          ]);
          //}
        }
      },
      child: Scaffold(
        appBar: const CustomAppBar(
          title: 'Change Password',
        ),
        body: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 23),
            child: Column(
              children: [
                TextFormField(
                  onChanged: (value) {
                    _handleOldPassword();
                  },
                  controller: _controller.oldPasswordController,
                  textInputAction: TextInputAction.next,
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(255),
                  ],
                  decoration: InputDecoration(
                    labelText: "Old Password",
                    prefixIcon: const Icon(Icons.lock),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.0),
                      borderSide: BorderSide(color: _controller.borderColor),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 12.0,
                      horizontal: 16.0,
                    ),
                    suffixIcon: Padding(
                      padding: const EdgeInsets.fromLTRB(0, 0, 4, 0),
                      child: GestureDetector(
                        onTap: _oldToggleObscured,
                        child: Icon(
                          _controller.isOldObscured
                              ? Icons.visibility_off_rounded
                              : Icons.visibility_rounded,
                          size: 24,
                        ),
                      ),
                    ),
                    errorMaxLines: 2,
                    errorText: _controller.oldPasswordErrorText.isNotEmpty
                        ? _controller.oldPasswordErrorText
                        : null,
                  ),
                  obscureText: _controller.isOldObscured,
                ),
                Visibility(
                  visible: false,
                  child: TextFormField(
                    controller: _controller.oldPasswordController,
                    textInputAction: TextInputAction.next,
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(255),
                    ],
                    decoration: InputDecoration(
                      labelText: "Old Password",
                      prefixIcon: const Icon(Icons.lock),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          vertical: 12.0, horizontal: 16.0),
                      suffixIcon: Padding(
                        padding: const EdgeInsets.fromLTRB(0, 0, 4, 0),
                        child: GestureDetector(
                          onTap: _oldToggleObscured,
                          child: Icon(
                            _controller.isOldObscured
                                ? Icons.visibility_off_rounded
                                : Icons.visibility_rounded,
                            size: 24,
                          ),
                        ),
                      ),
                    ),
                    obscureText: _controller.isOldObscured,
                  ),
                ),
                const SizedBox(
                  height: 23,
                ),
                TextFormField(
                  onChanged: (value) {
                    _handleNewPassword();
                  },
                  controller: _controller.newPasswordController,
                  textInputAction: TextInputAction.next,
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(255),
                  ],
                  decoration: InputDecoration(
                    labelText: "New Password",
                    prefixIcon: const Icon(Icons.lock),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.0),
                      borderSide: BorderSide(color: _controller.borderColor),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 12.0,
                      horizontal: 16.0,
                    ),
                    suffixIcon: Padding(
                      padding: const EdgeInsets.fromLTRB(0, 0, 4, 0),
                      child: GestureDetector(
                        onTap: _newToggleObscured,
                        child: Icon(
                          _controller.isNewObscured
                              ? Icons.visibility_off_rounded
                              : Icons.visibility_rounded,
                          size: 24,
                        ),
                      ),
                    ),
                    errorMaxLines: 2,
                    errorText: _controller.newPasswordErrorText.isNotEmpty
                        ? _controller.newPasswordErrorText
                        : null,
                  ),
                  obscureText: _controller.isNewObscured,
                ),
                Visibility(
                  visible: false,
                  child: TextFormField(
                    controller: _controller.newPasswordController,
                    textInputAction: TextInputAction.next,
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(255),
                    ],
                    decoration: InputDecoration(
                      labelText: "New Password",
                      prefixIcon: const Icon(Icons.lock),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          vertical: 12.0, horizontal: 16.0),
                      suffixIcon: Padding(
                        padding: const EdgeInsets.fromLTRB(0, 0, 4, 0),
                        child: GestureDetector(
                          onTap: _newToggleObscured,
                          child: Icon(
                            _controller.isNewObscured
                                ? Icons.visibility_off_rounded
                                : Icons.visibility_rounded,
                            size: 24,
                          ),
                        ),
                      ),
                    ),
                    obscureText: _controller.isNewObscured,
                  ),
                ),
                const SizedBox(
                  height: 23,
                ),
                TextFormField(
                  onChanged: (value) {
                    _handleConfirmPassword();
                  },
                  controller: _controller.confirmPasswordController,
                  textInputAction: TextInputAction.done,
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(255),
                  ],
                  decoration: InputDecoration(
                      labelText: "Confirm Password",
                      prefixIcon: const Icon(Icons.lock),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                        borderSide: BorderSide(color: _controller.borderColor),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          vertical: 12.0, horizontal: 16.0),
                      suffixIcon: Padding(
                        padding: const EdgeInsets.fromLTRB(0, 0, 4, 0),
                        child: GestureDetector(
                          onTap: _confirmToggleObscured,
                          child: Icon(
                            _controller.isConfirmObscured
                                ? Icons.visibility_off_rounded
                                : Icons.visibility_rounded,
                            size: 24,
                          ),
                        ),
                      ),
                      errorMaxLines: 2,
                      errorText: _controller.confirmPasswordErrorText.isNotEmpty
                          ? _controller.confirmPasswordErrorText
                          : null),
                  obscureText: _controller.isConfirmObscured,
                ),
                Visibility(
                  visible: false,
                  child: TextFormField(
                    controller: _controller.confirmPasswordController,
                    textInputAction: TextInputAction.done,
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(255),
                    ],
                    decoration: InputDecoration(
                      labelText: "Confirm Password",
                      prefixIcon: const Icon(Icons.lock),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          vertical: 12.0, horizontal: 16.0),
                      suffixIcon: Padding(
                        padding: const EdgeInsets.fromLTRB(0, 0, 4, 0),
                        child: GestureDetector(
                          onTap: _confirmToggleObscured,
                          child: Icon(
                            _controller.isConfirmObscured
                                ? Icons.visibility_off_rounded
                                : Icons.visibility_rounded,
                            size: 24,
                          ),
                        ),
                      ),
                    ),
                    obscureText: _controller.isConfirmObscured,
                  ),
                ),
                const SizedBox(
                  height: 23,
                ),
                CustomButton(
                  buttonText: "Submit",
                  onPressed: () {
                    //_validation();
                    _validationClub();
                  },
                  isLoading: _isLoading,
                  isDisable: _isDisable,
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _handleOldPassword() {
    if (_controller.oldPasswordController.text.isEmpty) {
      setState(() {
        _controller.oldPasswordErrorText = 'Please enter old password';
        _controller.borderColor = Colors.red;
      });
    } else {
      setState(() {
        _controller.oldPasswordErrorText = '';
        _controller.borderColor = Colors.black;
      });
    }
  }

  void _handleNewPassword() {
    if (_controller.newPasswordController.text.isEmpty) {
      setState(() {
        _controller.newPasswordErrorText = 'Please enter new password';
        _controller.borderColor = Colors.red;
      });
    } else {
      setState(() {
        _controller.newPasswordErrorText = '';
        _controller.borderColor = Colors.black;
      });
    }
  }

  void _handleConfirmPassword() {
    if (_controller.confirmPasswordController.text.isEmpty) {
      setState(() {
        _controller.confirmPasswordErrorText = 'Please enter confirm password';
        _controller.borderColor = Colors.red;
      });
    } else if (_controller.confirmPasswordController.text !=
        _controller.newPasswordController.text) {
      setState(() {
        _controller.confirmPasswordErrorText =
            'Confirm password & new password does not match';
        _controller.borderColor = Colors.red;
      });
    } else {
      setState(() {
        _controller.confirmPasswordErrorText = '';
        _controller.borderColor = Colors.black;
      });
    }
  }

  void _validationClub() async {
    if (_controller.oldPasswordController.text.isEmpty) {
      setState(() {
        _controller.oldPasswordErrorText = 'Please enter old password';
        _controller.borderColor = Colors.red;
      });
    } else if (_controller.newPasswordController.text.isEmpty) {
      setState(() {
        _controller.newPasswordErrorText = 'Please enter new password';
        _controller.borderColor = Colors.red;
      });
    } else if (_controller.confirmPasswordController.text.isEmpty) {
      setState(() {
        _controller.confirmPasswordErrorText = 'Please enter confirm password';
        _controller.borderColor = Colors.red;
      });
    } else if (_controller.confirmPasswordController.text !=
        _controller.newPasswordController.text) {
      setState(() {
        _controller.confirmPasswordErrorText =
            'Confirm password & new password does not match';
        _controller.borderColor = Colors.red;
      });
    } else {
      setState(() {
        _isLoading = true;
        _isDisable = true;
      });

      try {
        await _controller.changePassword(
          _controller.oldPasswordController.text,
          _controller.newPasswordController.text,
          _controller.confirmPasswordController.text,
        );

        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) {
            // Check if the widget is still mounted before calling setState
            setState(() {
              _isDisable = false;
            });
          }
        });
      } catch (e) {
        //Get.snackbar('Error', e.toString(),
        //    backgroundColor: Colors.red,
        //    snackPosition: SnackPosition.BOTTOM,
        //    margin: const EdgeInsets.all(16.0));

        CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _oldToggleObscured() {
    setState(() {
      _controller.isOldObscured = !_controller.isOldObscured;
    });
  }

  void _newToggleObscured() {
    setState(() {
      _controller.isNewObscured = !_controller.isNewObscured;
    });
  }

  void _confirmToggleObscured() {
    setState(() {
      _controller.isConfirmObscured = !_controller.isConfirmObscured;
    });
  }
}
