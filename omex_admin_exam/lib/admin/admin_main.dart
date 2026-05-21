import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:omex_admin_exam/admin/presentation/screens/Splash/admin_splash_screen.dart';

import '../firebase_options.dart';
import '../local_notification_service.dart';
import 'routes/admin_route.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LocalNotificationService.initialize();

  await Firebase.initializeApp(options: kIsWeb ? DefaultFirebaseOptions.currentPlatform : null);

  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    if (message.notification != null) {
      LocalNotificationService.showNotification(
        title: message.notification!.title ?? 'No Title',
        body: message.notification!.body ?? 'No Body',
      );
    }
  });

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Admin Page',
      theme: ThemeData(textTheme: GoogleFonts.poppinsTextTheme(), primarySwatch: Colors.blue),
      initialRoute: '/admin-splash-screen',
      getPages: [
        GetPage(name: '/admin-splash-screen', page: () => const AdminSplashScreen()),
        ...AdminAppRoutes.routes,
      ],
    );
  }
}
