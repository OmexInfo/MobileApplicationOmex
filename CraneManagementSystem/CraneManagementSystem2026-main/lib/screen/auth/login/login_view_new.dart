import 'package:fleet_management/component/color_config.dart';
import 'package:fleet_management/model/dropdown_model.dart';
import 'package:fleet_management/screen/auth/login/login_controller.dart';
import 'package:fleet_management/utils/app_utils.dart';
import 'package:fleet_management/utils/preference_utils.dart';
import 'package:fleet_management/widget/custom_button.dart';
import 'package:fleet_management/widget/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class LoginViewNewScreen extends StatefulWidget {
  const LoginViewNewScreen({super.key});

  @override
  State<LoginViewNewScreen> createState() => _LoginViewNewScreenState();
}

class _LoginViewNewScreenState extends State<LoginViewNewScreen>
    with SingleTickerProviderStateMixin {
  final LoginController _controller = Get.put(LoginController());

  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isObscured = true;
  bool _isLoading = false;
  bool _isDisable = false;

  late Animation<double> animation;
  late AnimationController animationController;

  String _identifier = 'Unknown';

  Color borderColor = Colors.black;
  String usernameErrorText = '';
  String passwordErrorText = '';
  String financialYearErrorText = '';

  @override
  void initState() {
    initUniqueIdentifierState();
    _controller.notificationServices.getDeviceToken().then((value) => {
          PreferenceUtils.setFCMId(value),
        });
    //_loginController.getDeviceDetails();
    _controller.fetchFinancialYearData('');

    animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );
    animation = Tween<double>(begin: 300, end: 0).animate(CurvedAnimation(
      parent: animationController,
      curve: Curves.easeInOut,
    ))
      ..addListener(() {
        setState(() {});
      });

    animationController.forward();

    super.initState();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    animationController.dispose();
    super.dispose();
  }

  Future<void> initUniqueIdentifierState() async {
    String? identifier;
    try {
      identifier = await getDeviceId();
    } on PlatformException {
      identifier = 'Failed to get Unique Identifier';
    }

    if (!mounted) return;

    setState(() {
      _identifier = identifier!;
      PreferenceUtils.setDeviceId(_identifier);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConfig.lightPrimaryColor,
      body: Column(
        children: [
          /*Expanded(
            flex: 2,
            child: Stack(
              children: [
                Align(
                  alignment: const Alignment(0, 0.7),
                  child: Transform.translate(
                    offset: Offset(0, animation.value),
                    child: Container(
                      height: 250,
                      width: 250,
                      decoration: const BoxDecoration(
                        image: DecorationImage(
                          image:
                              AssetImage('assets/images/ic_app_login_logo.png'),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),*/

          Expanded(
            flex: 2,
            child: Hero(
              tag: 'logo',
              child: Image.asset(
                'assets/images/ic_app_login_logo.png',
                height: 250,
                width: 250,
                fit: BoxFit.contain,
              ),

              //child : SvgPicture.asset(
              //  'assets/images/ic_fms_login_logo.svg',
              //  fit: BoxFit.contain,
              //)
            ),
          ),
          Expanded(
            flex: 3,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(70),
                  topRight: Radius.circular(70),
                ),
              ),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(height: 37),
                      const Text(
                        'Welcome Back',
                        style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 25),
                      ),
                      const Text(
                        'Login to your account',
                        style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.normal,
                            fontSize: 14),
                      ),
                      const SizedBox(height: 42),
                      TextFormField(
                        controller: _usernameController,
                        onChanged: (val) {
                          _handleUsername();
                        },
                        textInputAction: TextInputAction.next,
                        inputFormatters: [
                          LengthLimitingTextInputFormatter(255),
                        ],
                        decoration: InputDecoration(
                            labelText: "Username",
                            prefixIcon: const Icon(Icons.person),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8.0),
                                borderSide: BorderSide(color: borderColor)),
                            contentPadding: const EdgeInsets.symmetric(
                                vertical: 12.0, horizontal: 16.0),
                            errorMaxLines: 2,
                            errorText: usernameErrorText.isNotEmpty
                                ? usernameErrorText
                                : null),
                      ),
                      const SizedBox(height: 23),
                      TextFormField(
                        controller: _passwordController,
                        onChanged: (val) {
                          _handlePassword();
                        },
                        textInputAction: TextInputAction.done,
                        inputFormatters: [
                          LengthLimitingTextInputFormatter(255),
                        ],
                        decoration: InputDecoration(
                          labelText: "Password",
                          prefixIcon: const Icon(Icons.lock),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.0),
                              borderSide: BorderSide(color: borderColor)),
                          errorMaxLines: 2,
                          errorText: passwordErrorText.isNotEmpty
                              ? passwordErrorText
                              : null,
                          contentPadding: const EdgeInsets.symmetric(
                              vertical: 12.0, horizontal: 16.0),
                          suffixIcon: Padding(
                            padding: const EdgeInsets.fromLTRB(0, 0, 4, 0),
                            child: GestureDetector(
                              onTap: _toggleObscured,
                              child: Icon(
                                _isObscured
                                    ? Icons.visibility_off_rounded
                                    : Icons.visibility_rounded,
                                size: 24,
                              ),
                            ),
                          ),
                        ),
                        obscureText: _isObscured,
                      ),
                      const SizedBox(height: 23),
                      Obx(() {
                        return DropdownButtonFormField<DropdownModel>(
                          decoration: InputDecoration(
                              isDense: false,
                              prefixIcon: const Icon(Icons.code),
                              labelText: "Selected Financial Year",
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8.0),
                                borderSide: BorderSide(color: borderColor),
                              ),
                              //focusedBorder: OutlineInputBorder(
                              //  borderRadius: BorderRadius.circular(8.0),
                              //  borderSide: const BorderSide(color: Colors.black),
                              //),
                              contentPadding: const EdgeInsets.symmetric(
                                  vertical: 12.0, horizontal: 16.0),
                              errorMaxLines: 2,
                              errorText: financialYearErrorText.isNotEmpty
                                  ? financialYearErrorText
                                  : null),
                          //style: const TextStyle(color: Colors.black),
                          hint: const Text('Financial Year',
                              style: TextStyle(
                                  fontSize: 13, fontStyle: FontStyle.normal)),
                          value: _controller.selectedYearDropdownValue,
                          onChanged: (newValue) {
                            _controller.selectedYearStatus.value = newValue!;
                            _handleFinancialYear();
                            PreferenceUtils.setLoginFinancialYear(
                              _controller.selectedYearStatus.value.text,
                            );
                            PreferenceUtils.setLoginFinancialYearID(_controller.selectedYearStatus.value.value);
                          },
                          items: _controller.yearList.map((status) {
                            return DropdownMenuItem<DropdownModel>(
                              value: status,
                              child: Text(status.text,
                                  style: const TextStyle(
                                      fontSize: 13,
                                      fontStyle: FontStyle.normal)),
                            );
                          }).toList(),
                        );
                      }),
                      const SizedBox(height: 23),
                      //CustomButton(
                      //  buttonText: "Login",
                      //  onPressed: () {
                      //    _validation();
                      //  },
                      //  isLoading: _isLoading,
                      //)

                      CustomButton(
                        buttonText: "Login",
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
          ),
        ],
      ),
    );
  }

  void _toggleObscured() {
    setState(() {
      _isObscured = !_isObscured;
    });
  }

  void _validation() async {
    if (_usernameController.text.isEmpty) {
      CustomSnackBarHelper.showGetXCustomSnackBar(
          message: 'Please enter username.');
    } else if (_passwordController.text.isEmpty) {
      CustomSnackBarHelper.showGetXCustomSnackBar(
          message: 'Please enter password.');
    } else {
      setState(() {
        _isLoading = true;
        _isDisable = true;
      });

      try {
        await _controller.login(
          _usernameController.text.trim(),
          _passwordController.text.trim(),
          PreferenceUtils.getFCMId(),
          PreferenceUtils.getDeviceId(),
          'true',
          'true',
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
        CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _handleUsername() {
    if (_usernameController.text.isEmpty) {
      setState(() {
        usernameErrorText = 'Please enter username';
        borderColor = Colors.red;
      });
    } else {
      setState(() {
        usernameErrorText = '';
        borderColor = Colors.black;
      });
    }
  }

  void _handlePassword() {
    if (_passwordController.text.isEmpty) {
      setState(() {
        passwordErrorText = 'Please enter password';
        borderColor = Colors.red;
      });
    } else {
      setState(() {
        passwordErrorText = '';
        borderColor = Colors.black;
      });
    }
  }

  void _handleFinancialYear() {
    if (_controller.selectedYearStatus.value.toString().isEmpty) {
      setState(() {
        financialYearErrorText = 'Please select financial year';
        borderColor = Colors.red;
      });
    } else {
      setState(() {
        financialYearErrorText = '';
        borderColor = Colors.black;
      });
    }
  }

  void _validationClub() async {
    if (_usernameController.text.isEmpty) {
      setState(() {
        usernameErrorText = 'Please enter username';
        borderColor = Colors.red;
      });
    } else if (_passwordController.text.isEmpty) {
      setState(() {
        passwordErrorText = 'Please enter password';
        borderColor = Colors.red;
      });
    } else if (_controller.selectedYearStatus.value.toString().isEmpty) {
      setState(() {
        financialYearErrorText = 'Please select financial year';
        borderColor = Colors.red;
      });
    } else {
      setState(() {
        _isLoading = true;
        _isDisable = true;
      });

      try {
        await _controller.login(
          _usernameController.text.trim(),
          _passwordController.text.trim(),
          PreferenceUtils.getFCMId(),
          PreferenceUtils.getDeviceId(),
          'true',
          'true',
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
        CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}
