import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import 'admin/controller/data_mode_controller.dart';
import 'admin/presentation/screens/Splash/admin_splash_screen.dart';
import 'admin/routes/admin_route.dart';
import 'firebase_options.dart';
import 'local_notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(options: kIsWeb ? DefaultFirebaseOptions.currentPlatform : null);
  }
  LocalNotificationService.initialize();
  Get.put(DataModeAdminPanelController());
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (message.notification != null) {
        LocalNotificationService.showNotification(
          title: message.notification!.title ?? 'No Title',
          body: message.notification!.body ?? 'No Body',
        );
      }
    });

    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Admin Page',
      initialRoute: '/admin-splash-screen',
      getPages: [
        GetPage(name: '/admin-splash-screen', page: () => const AdminSplashScreen()),
        ...AdminAppRoutes.routes,
      ],
    );
  }
}
