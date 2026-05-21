import 'package:fleet_management/component/color_config.dart';
import 'package:fleet_management/utils/preference_utils.dart';
import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';

class BiometricViewNew extends StatefulWidget {
  const BiometricViewNew({super.key});

  @override
  State<BiometricViewNew> createState() => _BiometricViewNewState();
}

class _BiometricViewNewState extends State<BiometricViewNew> {
  final LocalAuthentication auth = LocalAuthentication();
  String _authorized = 'Not Authorized';
  bool _isAuthenticating = false;

  Future<void> _checkBiometrics() async {
    bool canCheckBiometrics;
    try {
      canCheckBiometrics = await auth.canCheckBiometrics;
      if (!canCheckBiometrics) {
        setState(() {
          _authorized = 'Biometrics not available';
        });
      }
    } on Exception catch (e) {
      setState(() {
        _authorized = 'Error checking biometrics: ${e.toString()}';
      });
    }
  }

  Future<void> _authenticate() async {
    bool authenticated = false;
    try {
      setState(() {
        _isAuthenticating = true;
        _authorized = 'Authenticating';
      });
      authenticated = await auth.authenticate(
        localizedReason: 'Place your finger on the device to authenticate',
        biometricOnly: true,
      );
      setState(() {
        _isAuthenticating = false;
        _authorized = 'Authorized';
      });
    } on Exception catch (e) {
      setState(() {
        _isAuthenticating = false;
        _authorized = 'Error - ${e.toString()}';
      });
      return;
    }
    if (!mounted) return;

    setState(() => _authorized = authenticated ? 'Authorized' : 'Not Authorized');
  }

  @override
  void initState() {
    super.initState();
    _checkBiometrics();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConfig.lightPrimaryColor,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 40,
                backgroundColor: Colors.white,
                child: Text(
                  PreferenceUtils.getLoginFullName().isNotEmpty ? PreferenceUtils.getLoginFullName().characters.first.toUpperCase() : 'No',
                  style: const TextStyle(fontSize: 40, color: Colors.black),
                ),
              ),
              const SizedBox(height: 23),
              const Text(
                'Biometric authentication',
                style: TextStyle(
                  fontSize: 24,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 23),
              const Icon(
                Icons.fingerprint,
                size: 100,
                color: Colors.white,
              ),
              const SizedBox(height: 23),
              const Text(
                'Place your finger on the device\nin order to scan it',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 23),
              ElevatedButton(
                onPressed: _isAuthenticating || _authorized == 'Biometrics not available' ? null : _authenticate,
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.all<Color>(Colors.white),
                  shape: WidgetStateProperty.all<OutlinedBorder>(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                  ),
                ),
                child: const Text('Continue'),
              ),
              const Visibility(visible: false, child: SizedBox(height: 23)),
              Visibility(
                visible: false,
                child: ElevatedButton(
                  onPressed: () {
                    setState(() {
                      PreferenceUtils.setIsBiometricEnable(false);
                    });
                  },
                  style: ButtonStyle(
                    backgroundColor: WidgetStateProperty.all<Color>(Colors.white),
                    shape: WidgetStateProperty.all<OutlinedBorder>(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                    ),
                  ),
                  child: const Text('Skip'),
                ),
              ),
              if (_authorized == 'Biometrics not available')
                const Padding(
                  padding: EdgeInsets.only(top: 16.0),
                  child: Text(
                    'Biometric authentication is not available on this device.',
                    style: TextStyle(color: Colors.white),
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
