import 'dart:io';
import 'dart:ui';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:pcfitment/component/language.dart';
import 'package:pcfitment/component/theme_provider.dart';
import 'package:pcfitment/database/database_helper.dart';
import 'package:pcfitment/screen/Dashboard.dart';
import 'package:pcfitment/screen/login.dart';
import 'package:pcfitment/utils/preference_utils.dart';
import 'package:provider/provider.dart';
import 'package:upgrader/upgrader.dart';
import 'firebase_options.dart';
import 'l10n/app_localizations.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await DatabaseHelperNew.instance.database;
  await PreferenceUtils.init();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  FirebaseMessaging.onBackgroundMessage(_firebaseMessBackgroundHandle);

  FlutterError.onError = (errorDetails) {
    FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };

  await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
      alert: true, badge: true, sound: true);

  String? strCountryCode =
      WidgetsBinding.instance.platformDispatcher.locale.countryCode;
  if (strCountryCode != null) {
    PreferenceUtils.setSystemCountryCode(strCountryCode);
  }

  String? strLanguageCode =
      WidgetsBinding.instance.platformDispatcher.locale.languageCode;
  if (PreferenceUtils.getSystemLangCode().isEmpty) {
    PreferenceUtils.setSystemLangCode(strLanguageCode);
  }

  LanguageChange languageChange = LanguageChange();
  await languageChange.initLanguage();

  EasyLoading.instance.textStyle =
      GoogleFonts.poppins(fontSize: 14, color: Colors.white);

  runApp(
    ChangeNotifierProvider(
        create: (_) => ThemeProvider(), child: const MyApp()),
  );
}

@pragma('vm:entry-point')
Future<void> _firebaseMessBackgroundHandle(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
}

Future<void> getFCMTokenForAndroid() async {
  String? deviceToken = await FirebaseMessaging.instance.getToken();
  if (deviceToken != null) {
    PreferenceUtils.setFCMId(deviceToken);
  }
}

Future<void> getFCMTokenForIos() async {
  FirebaseMessaging.instance.requestPermission();

  String? deviceToken = await FirebaseMessaging.instance.getToken();
  PreferenceUtils.setFCMId(deviceToken!);
}

Future<void> getDeviceDetails() async {
  DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();

  if (Platform.isAndroid) {
    AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
    if (kDebugMode) {
      print(androidInfo.id);
    }
    PreferenceUtils.setDeviceId(androidInfo.id);
  } else if (Platform.isIOS) {
    IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
    if (kDebugMode) {
      print(iosInfo.identifierForVendor);
    }
    PreferenceUtils.setDeviceId(iosInfo.identifierForVendor!);
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => LanguageChange())],
      child: Consumer2<LanguageChange, ThemeProvider>(
          builder: (context, languageProvider, themeProvider, child) {
        return MaterialApp(
            navigatorKey: navigatorKey,
            builder: EasyLoading.init(),
            locale: Locale(PreferenceUtils.getSystemLangCode()),
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate
            ],
            theme: themeProvider.selectedTheme,
            debugShowCheckedModeBanner: false,
            home: UpgradeAlert(
              shouldPopScope: () => true,
              dialogStyle: Platform.isIOS
                  ? UpgradeDialogStyle.cupertino
                  : UpgradeDialogStyle.material,
              upgrader:
                  Upgrader(durationUntilAlertAgain: const Duration(days: 1)),
              child: PreferenceUtils.getIsLogin() == 'true'
                  ? const DashboardPage()
                  : const LoginPage(),
            ));
      }),
    );
  }
}
