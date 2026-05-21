import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:omex_admin_exam/core/constants/color.dart';
import 'package:omex_admin_exam/firebase_options.dart';
import 'package:omex_admin_exam/interviewer/screen/verification_screen.dart';

import '../local_notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  LocalNotificationService.initialize();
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
      theme: ThemeData(textTheme: GoogleFonts.poppinsTextTheme(), primaryColor: primaryColor),
      debugShowCheckedModeBanner: false,
      home: VerificationScreen(),
    );
    // return GetMaterialApp(
    //   theme: ThemeData(primaryColor: primaryColor),
    //   debugShowCheckedModeBanner: false,
    //   home: InterviewSplashScreen(),
    // );
  }
}
