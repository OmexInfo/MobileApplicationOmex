import 'package:divine_savior_2507/app/app_pages.dart';
import 'package:divine_savior_2507/data/providers/dio_client.dart';
import 'package:divine_savior_2507/firebase_options.dart';
import 'package:divine_savior_2507/model/get_app_label_response.dart';
import 'package:divine_savior_2507/utils/constants.dart';
import 'package:divine_savior_2507/utils/internet_connection_manager.dart';
import 'package:divine_savior_2507/utils/network.dart';
import 'package:divine_savior_2507/utils/preference_utils.dart';
import 'package:divine_savior_2507/utils/theme_class.dart';
import 'package:divine_savior_2507/utils/url.dart';
import 'package:divine_savior_2507/widget/widget/custom_snackbar.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app/app_routes.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await PreferenceUtils.init();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  Get.put(InternetConnectionManager());
  FirebaseMessaging.onBackgroundMessage(_firebaseMessBackgroundHandle);
  bool weWantFatalErrorRecording = true;

  FlutterError.onError = (errorDetails) {
    if (weWantFatalErrorRecording) {
      FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
    }
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };

  runApp(const MyApp());
}

@pragma('vm:entry-point')
Future<void> _firebaseMessBackgroundHandle(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  NotificationSettings settings = await FirebaseMessaging.instance.getNotificationSettings();
  if (settings.authorizationStatus == AuthorizationStatus.authorized) {
    if (kDebugMode) {
      print("Processing background notification");
    }
  } else {
    if (kDebugMode) {
      print("Notifications disabled by user");
    }
  }
}

@override
State<StatefulWidget> createState() => _MyAppState();

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: GetMaterialApp(
        theme: ThemeClass.lightTheme,
        debugShowCheckedModeBanner: false,
        initialRoute: AppRoutes.splash,
        getPages: AppPages.routes,
        // initialBinding: AppBindings(),
      ),
    );
  }

  RxList<AppLabel> labelList = RxList<AppLabel>();

  void _getAllLabel() async {
    try {
      if (await Network.isConnected()) {
        var json = await DioClient().get(getapplabels);

        GetAppLabelResponse response = GetAppLabelResponse.fromJson(json);

        if (response.statusCode == 200 && response.status == 'OK') {
          final data = response.data;
          if (data.isNotEmpty) {
            labelList.clear();

            labelList.addAll(data);
            for (var i = 0; i < labelList.length; i++) {
              var text1 = labelList[i].text.toString();
              var value = labelList[i].value.toString();

              if (text1 == "addUser") {
                PreferenceUtils.setAddUserLabel(value);
              } else if (text1 == "productNameLabel") {
                PreferenceUtils.setProductNameLabel(value);
              } else if (text1 == "productTitleLabel") {
                PreferenceUtils.setProductTitleLabel(value);
              } else if (text1 == "productCategoryTitleLabel") {
                PreferenceUtils.setProductCategoryTitleLabel(value);
              } else if (text1 == "updateUser") {
                PreferenceUtils.setUpdateUserLabel(value);
              } else if (text1 == "loginScreenBGImage") {
                PreferenceUtils.setLoginScreenBGImage(value);
              }
            }
          }
        } else {
          if (response.statusCode != 204) {
            CustomSnackBarHelper.showGetXCustomSnackBar(message: response.message);
          }
        }
      }
    } catch (e) {
      CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
    } finally {}
  }

  @override
  void initState() {
    super.initState();
    _getAllLabel();
  }
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}
