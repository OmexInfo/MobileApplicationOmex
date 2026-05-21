import 'dart:io';
import 'dart:math';

import 'package:app_settings/app_settings.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:suri_agro_fresh/routes/app_routes.dart';

import '../utils/preference_utils.dart';

class NotificationServices {
  FirebaseMessaging messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  void requestNotificationPermission() async {
    NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      announcement: true,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );
    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      if (kDebugMode) {
        print('User granted permission');
      }
    } else {
      if (kDebugMode) {
        print('User declined permission');
      }
      AppSettings.openAppSettings();
    }
  }

  void initLocalNotifications(RemoteMessage message) async {
    var androidInitializationSettings = const AndroidInitializationSettings('@mipmap/ic_launcher');
    var iosInitializationSettings = const DarwinInitializationSettings();
    var initializationSettings = InitializationSettings(android: androidInitializationSettings, iOS: iosInitializationSettings);

    await flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (payload) {
        handelMsg(message);
      },
    );
  }

  void firebaseInit() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (message.notification != null && Platform.isAndroid) {
        initLocalNotifications(message);
        showNotification(message);
      } else if (Platform.isIOS) {
        showNotification(message);
      }
    });
  }

  Future<void> showNotification1(RemoteMessage message) async {
    if (message.notification != null) {
      AndroidNotificationChannel channel = const AndroidNotificationChannel(
        'high_importance_channel', // ID
        'High Importance Notification', // Name
        description: 'your channel description',
        // Description
        importance: Importance.max,
        playSound: true,
        enableLights: true,
        enableVibration: true,
        showBadge: true,
      );

      await flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.createNotificationChannel(
        channel,
      );

      AndroidNotificationDetails androidNotificationDetails = AndroidNotificationDetails(
        channel.id,
        channel.name,
        channelDescription: channel.description,
        importance: Importance.high,
        priority: Priority.high,
        playSound: true,
        enableLights: true,
        enableVibration: true,
        showWhen: true,
        icon: '@mipmap/ic_launcher',
        //icon: '@drawable/ic_launcher',
      );

      DarwinNotificationDetails iosNotificationDetails = const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      NotificationDetails notificationDetails = NotificationDetails(android: androidNotificationDetails, iOS: iosNotificationDetails);

      await flutterLocalNotificationsPlugin.show(
        0,
        message.notification!.title ?? 'No title',
        message.notification!.body ?? 'No body',
        notificationDetails,
      );
    }
  }

  Future<void> showNotification(RemoteMessage message) async {
    if (message.notification != null) {
      AndroidNotificationChannel channel = AndroidNotificationChannel(
        Random.secure().nextInt(100000).toString(),
        'High Importance Notification',
        importance: Importance.max,
      );

      await flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.createNotificationChannel(
        channel,
      );

      AndroidNotificationDetails androidNotificationDetails = AndroidNotificationDetails(
        channel.id.toString(),
        channel.name.toString(),
        channelDescription: 'your channel description',
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
        ticker: 'ticker',
      );

      DarwinNotificationDetails darwinNotificationDetails = const DarwinNotificationDetails(presentAlert: true, presentBadge: true, presentSound: true);

      NotificationDetails notificationDetails = NotificationDetails(android: androidNotificationDetails, iOS: darwinNotificationDetails);

      flutterLocalNotificationsPlugin.show(0, message.notification!.title ?? 'No title', message.notification!.body ?? 'No body', notificationDetails);
    }
  }

  Future<String> getToken() async {
    if (Platform.isIOS) {
      await messaging.requestPermission();
    }
    String? deviceToken;
    deviceToken = await messaging.getToken();

    await PreferenceUtils.setFcmToken(deviceToken ?? "****");
    return deviceToken ?? '';
  }

  void isTokenRefresh() {
    messaging.onTokenRefresh.listen((String event) {
      if (kDebugMode) {
        print('Token refreshed: $event');
      }
    });
  }

  void handelMsg(RemoteMessage message) {
    if (message.data['type'].toString().toLowerCase() == '') {
      Get.offAll(AppRoutes.home);
    } else {
      // Get.to(() => const NotificationViewScreen());
      Get.to(AppRoutes.home);
    }
  }

  Future<void> setUpInterMsg() async {
    RemoteMessage? initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      handelMsg(initialMessage);
    }

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      handelMsg(message);
    });
  }
}
