import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:suri_agro_fresh/helper/cart_database.dart';
import 'package:suri_agro_fresh/routes/app_routes.dart';
import 'package:suri_agro_fresh/services/notification_services.dart';
import 'package:suri_agro_fresh/utils/custom_app_theme.dart';
import 'package:suri_agro_fresh/utils/preference_utils.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  NotificationServices notificationServices = NotificationServices();

  notificationServices.requestNotificationPermission();
  notificationServices.firebaseInit();
  notificationServices.setUpInterMsg();

  NotificationSettings settings = await FirebaseMessaging.instance.requestPermission();
  PreferenceUtils.init();

  if (settings.authorizationStatus == AuthorizationStatus.authorized) {
    String? fcmToken = await FirebaseMessaging.instance.getToken();
    if (kDebugMode) {
      PreferenceUtils.setFcmToken(fcmToken!);
    }
  } else {
    if (kDebugMode) {
      print('User declined or has not accepted permission');
    }
  }
  await CartDatabase.instance.database;
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'SURI AgroFresh',
      debugShowCheckedModeBanner: false,
      theme: CustomAppTheme.light,
      darkTheme: CustomAppTheme.light,
      initialRoute: AppRoutes.initial,
      // builder: (context, child) {
      //   return BackgroundWrapper(child: child ?? const SizedBox.shrink());
      // },
      onGenerateRoute: AppRoutes.generateRoute,
    );
  }
}
