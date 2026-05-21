import 'package:fleet_management/component/color_config.dart';
import 'package:fleet_management/model/dropdown_model.dart';
import 'package:fleet_management/screen/auth/login/login_controller.dart';
import 'package:fleet_management/utils/app_utils.dart';
import 'package:fleet_management/utils/preference_utils.dart';
import 'package:fleet_management/widget/custom_button.dart';
import 'package:fleet_management/widget/custom_snackbar.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class LoginViewScreen extends StatefulWidget {
  const LoginViewScreen({super.key});

  @override
  State<LoginViewScreen> createState() => _LoginViewScreenState();
}

class _LoginViewScreenState extends State<LoginViewScreen>
    with SingleTickerProviderStateMixin {
  final LoginController _loginController = Get.put(LoginController());

  //final NotificationServices _notificationServices = NotificationServices();

  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isObscured = true;
  bool _isLoading = false;
  bool _isDisable = false;

  @override
  void initState() {
    super.initState();
    //SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: []);

    _loginController.notificationServices.getDeviceToken().then((value) => {
          PreferenceUtils.setFCMId(value),
          // ignore: avoid_print
          if (kDebugMode) {printData("Device Token", value)}
        });
    //_loginController.getDeviceDetails();
    _loginController.fetchFinancialYearData('');
  }

  @override
  void dispose() {
    //SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual,
    //    overlays: SystemUiOverlay.values);
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    //SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    //  statusBarColor: Colors.white, // Change this to your desired color
    //  statusBarIconBrightness: Brightness.light, // Optional
    //));

    return Scaffold(
      body: Container(
        clipBehavior: Clip.antiAlias,
        decoration: const BoxDecoration(
            gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          stops: [
            0.10,
            0.20,
            0.57,
            0.0,
          ],
          colors: [
            ColorConfig.lightPrimaryColor,
            ColorConfig.lightPrimaryColor,
            ColorConfig.lightPrimaryColor,
            ColorConfig.lightPrimaryColor,
          ],
          //colors: [Colors.blue.shade300, Colors.blue.shade700],
        )),
        child: Center(
          child: Card(
            color: Colors.white,
            // Set the background color of the card to white
            margin: const EdgeInsets.symmetric(horizontal: 20),
            //elevation: 5,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Image.asset(
                      'assets/images/ic_app_login_logo.png',
                      height: 100, // Set your desired height
                      width: double.infinity,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _usernameController,
                      textInputAction: TextInputAction.next,
                      inputFormatters: [
                        LengthLimitingTextInputFormatter(255),
                      ],
                      decoration: const InputDecoration(
                        labelText: "Username",
                        prefixIcon: Icon(Icons.email),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _passwordController,
                      textInputAction: TextInputAction.done,
                      inputFormatters: [
                        LengthLimitingTextInputFormatter(255),
                      ],
                      decoration: InputDecoration(
                        labelText: "Password",
                        prefixIcon: const Icon(Icons.lock),
                        border: const OutlineInputBorder(),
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
                    const SizedBox(height: 20),
                    Obx(() {
                      return DropdownButtonFormField<DropdownModel>(
                        decoration: const InputDecoration(
                          isDense: false,
                          //contentPadding:
                          //EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                          prefixIcon: Icon(Icons.code),
                          labelText: "Selected Financial Year",
                          border: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Colors.black), // Default border color
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color:
                                    Colors.black), // Border color when focused
                          ),
                        ),
                        style: const TextStyle(color: Colors.black),
                        hint: const Text('Financial Year'),
                        value: _loginController.selectedYearDropdownValue,
                        onChanged: (newValue) {
                          _loginController.selectedYearStatus.value = newValue!;
                          PreferenceUtils.setLoginFinancialYear(
                              _loginController.selectedYearStatus.value.text);
                        },
                        items: _loginController.yearList.map((status) {
                          return DropdownMenuItem<DropdownModel>(
                            value: status,
                            child: Text(status.text),
                          );
                        }).toList(),
                      );
                    }),
                    const SizedBox(height: 20),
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
                        _validation();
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
      //Get.snackbar('Error', 'Please enter username.',
      //    backgroundColor: Colors.red,
      //    snackPosition: SnackPosition.BOTTOM,
      //    margin: const EdgeInsets.all(16.0));

      CustomSnackBarHelper.showGetXCustomSnackBar(
          message: 'Please enter username.');
    } else if (_passwordController.text.isEmpty) {
      //Get.snackbar('Error', 'Please enter password.',
      //    backgroundColor: Colors.red,
      //    snackPosition: SnackPosition.BOTTOM,
      //    margin: const EdgeInsets.all(16.0));

      CustomSnackBarHelper.showGetXCustomSnackBar(
          message: 'Please enter password.');
    } else {
      setState(() {
        _isLoading = true;
        _isDisable = true;
      });

      try {
        await _loginController.login(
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
}
