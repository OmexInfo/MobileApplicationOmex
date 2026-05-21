import 'dart:io';

import 'package:fleet_management/screen/home/home_view_new.dart';
import 'package:fleet_management/utils/preference_utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:local_auth/local_auth.dart';

class BiometricViewScreen extends StatefulWidget {
  const BiometricViewScreen({Key? key}) : super(key: key);

  @override
  State<BiometricViewScreen> createState() => _BiometricViewScreenState();
}

enum SupportState {
  unknown,
  supported,
  unSupported,
}

class _BiometricViewScreenState extends State<BiometricViewScreen> {
  final LocalAuthentication auth = LocalAuthentication();
  SupportState supportState = SupportState.unknown;
  List<BiometricType>? availableBiometrics;

  @override
  void initState() {
    super.initState();
    //SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: []);
    _checkBiometricSupport();
  }

  @override
  void dispose() {
    //SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual,
    //    overlays: SystemUiOverlay.values);
    super.dispose();
  }

  Future<void> _checkBiometricSupport() async {
    bool isSupported = await auth.isDeviceSupported();
    setState(() {
      supportState = isSupported ? SupportState.supported : SupportState.unSupported;
    });
    if (isSupported) {
      _getAvailableBiometrics();
      _authenticateWithBiometrics();
    } else {
      PreferenceUtils.setIsBiometricEnable(false);
      Get.offAll(() => const HomeViewNewScreen());
    }
  }

  Future<void> _getAvailableBiometrics() async {
    try {
      List<BiometricType> biometricTypes = await auth.getAvailableBiometrics();
      setState(() {
        availableBiometrics = biometricTypes;

        /*print(availableBiometrics);
        if (availableBiometrics == null) {
          _enableOrNotBiometric();
        }*/
      });
    } on PlatformException catch (e) {
      if (kDebugMode) {
        print(e);
      }
    }
  }

  Future<void> _authenticateWithBiometrics() async {
    try {
      final authenticated = await auth.authenticate(
        localizedReason: 'Authenticate with fingerprint or Face ID',
        biometricOnly: true,
      );

      if (!mounted) {
        return;
      }

      if (authenticated) {
        PreferenceUtils.setIsBiometricEnable(true);

        if (PreferenceUtils.getIsBiometricEnable()) {
          Get.offAll(() => const HomeViewNewScreen());
        }
      }
    } on PlatformException catch (e) {
      if (kDebugMode) {
        print(e);
      }
      return;
    }
  }

  // ignore: unused_element
  Future<void> _enableOrNotBiometric() async {
    if (supportState == SupportState.supported) {
      // If biometrics are available but not enabled, show dialog
      if (availableBiometrics!.isNotEmpty) {
        showDialog(
            context: context,

            /*builder: (context) => CustomDialog(
            title: "Enable Biometrics",
            message:
                "Biometric authentication is not enabled on your device. Would you like to enable it?, "
                    "Please go to your Phone Setting & enable first after use this functionality.",
            cancelButtonText: "Dismiss",
            logoutButtonText: "Skip",
            onPressed: () {
              Navigator.pop(context);
              PreferenceUtils.setIsBiometricEnable(false);
              Get.offAll(const HomeViewNewScreen());

              if (Platform.isAndroid || Platform.isIOS) {
                exit(0);
              }
            },
          ),*/

            builder: (context) => CupertinoAlertDialog(
                  title: const Padding(
                    padding: EdgeInsets.only(bottom: 8),
                    child: Text(
                      'Enable Biometrics',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  content: const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text(
                      "Biometric authentication is not enabled on your device. Would you like to enable it?, "
                      "Please go to your Phone Setting & enable first after use this functionality.",
                      style: TextStyle(
                        fontSize: 16,
                      ),
                    ),
                  ),
                  actions: [
                    CupertinoDialogAction(
                      onPressed: () {
                        Navigator.pop(context);
                        if (Platform.isAndroid || Platform.isIOS) {
                          exit(0);
                        }
                      },
                      child: const Text(
                        'Dismiss',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    CupertinoDialogAction(
                      onPressed: () {
                        Navigator.pop(context);
                        PreferenceUtils.setIsBiometricEnable(false);
                        Get.offAll(() => const HomeViewNewScreen());
                      },
                      // If onPressed is null, use empty function
                      isDestructiveAction: true,
                      child: const Text(
                        'Skip',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ));
      } else {
        // If biometrics are supported and enabled, authenticate
        _authenticateWithBiometrics();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        margin: const EdgeInsets.only(top: 100, left: 20, right: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Hi ,${PreferenceUtils.getLoginUserName()}",
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 10),
            const Text('Welcome Back Again App...'),
            const SizedBox(height: 50),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Image.asset(
                  'assets/images/ic_fingerprint.png',
                  width: 100,
                  height: 100,
                  fit: BoxFit.cover,
                ),
                const SizedBox(width: 20),
                const Text('OR'),
                const SizedBox(width: 20),
                Image.asset(
                  'assets/images/ic_face.png',
                  width: 100,
                  height: 100,
                  fit: BoxFit.cover,
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
