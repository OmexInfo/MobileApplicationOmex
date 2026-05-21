import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:fleet_management/component/theme_controller.dart';
import 'package:fleet_management/screen/splash/splash.dart';
import 'package:fleet_management/utils/app_utils.dart';
import 'package:fleet_management/utils/preference_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  //DependencyInjection.init();
  await PreferenceUtils.init();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  FirebaseMessaging.onBackgroundMessage(_firebaseMessBackgroundHandle);

  FlutterError.onError = (errorDetails) {
    FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
    printError('FlutterError:', errorDetails.exception);
    printError('StackTrace:', errorDetails.stack.toString());
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };

  //isBiometricAvailable();

  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeController(),
      child: const MyApp(),
    ),
  );
}

@pragma('vm:entry-point')
Future<void> _firebaseMessBackgroundHandle(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
        debugShowCheckedModeBanner: false,
        theme: Provider.of<ThemeController>(context).currentTheme,
        //home: PreferenceUtils.getIsLogin()
        //    ? PreferenceUtils.getIsBiometricEnable()
        //        ? const BiometricViewScreen()
        //        : const HomeViewNewScreen()
        //    : const LoginViewNewScreen(),
        //home : PreferenceUtils.getIsLogin()
        //    ? const HomeViewNewScreen()
        //    : const LoginViewNewScreen()

        home: const SplashViewScreen());
  }
}
