import 'dart:io';
import 'dart:math';

import 'package:app_settings/app_settings.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:pcfitment/screen/notification.dart';
import 'package:pcfitment/widgets/navigation.dart';

import '../utils/preference_utils.dart';

class NotificationServices {
  FirebaseMessaging messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  void requestNotificationPermission() async {
    NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      announcement: true,
      badge: true,
      carPlay: false,
      // CarPlay is not supported on Flutter Local Notifications
      criticalAlert: false,
      // iOS only
      provisional: false,
      // iOS only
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

  void initLocalNotifications(
      BuildContext context, RemoteMessage message) async {
    var androidInitializationSettings =
        const AndroidInitializationSettings('@mipmap/ic_launcher');
    var iosInitializationSettings = const DarwinInitializationSettings();
    var initializationSettings = InitializationSettings(
        android: androidInitializationSettings, iOS: iosInitializationSettings);

    await flutterLocalNotificationsPlugin.initialize(initializationSettings,
        onDidReceiveNotificationResponse: (payload) {
      handelMsg(context, message);
    });
  }

  void firebaseInit(BuildContext context) {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (message.notification != null && Platform.isAndroid) {
        initLocalNotifications(context, message);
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

      await flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(channel);

      AndroidNotificationDetails androidNotificationDetails =
          AndroidNotificationDetails(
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
      );

      NotificationDetails notificationDetails =
          NotificationDetails(android: androidNotificationDetails);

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

      await flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(channel);

      AndroidNotificationDetails androidNotificationDetails =
          AndroidNotificationDetails(
              channel.id.toString(), channel.name.toString(),
              channelDescription: 'your channel description',
              importance: Importance.high,
              priority: Priority.high,
              icon: '@mipmap/ic_launcher',
              //largeIcon: DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
              ticker: 'ticker');

      DarwinNotificationDetails darwinNotificationDetails =
          const DarwinNotificationDetails(
              presentAlert: true, presentBadge: true, presentSound: true);

      NotificationDetails notificationDetails = NotificationDetails(
          android: androidNotificationDetails, iOS: darwinNotificationDetails);

      flutterLocalNotificationsPlugin.show(
          0,
          message.notification!.title ?? 'No title',
          message.notification!.body ?? 'No body',
          notificationDetails);
    }
  }

  Future<String> getDeviceToken() async {
    String? token = await messaging.getToken();
    return token ?? '';
  }

  Future<String> getToken() async {
    if (Platform.isIOS) {
      await messaging.requestPermission();
    }
    String? deviceToken = await messaging.getToken();
    return deviceToken ?? '';
  }

  Future<String> getToken1() async {
    if (Platform.isIOS) {
      await messaging.requestPermission();
    }

    String? deviceToken = await messaging.getToken();
    if (deviceToken != null) {
      await PreferenceUtils.setFCMId(deviceToken);
    }
    return deviceToken ?? '';
  }

  void isTokenRefresh() {
    messaging.onTokenRefresh.listen((String event) {
      if (kDebugMode) {
        print('Token refreshed: $event');
      }
      // Optionally handle token refresh event
    });
  }

  void handelMsg(BuildContext context, RemoteMessage message) {
    // Replace with your logic to handle different message types
    Navigation.push(context, const NotificationPage());
  }

  Future<void> setUpInterMsg(BuildContext context) async {
    // Handle initial notification when app is terminated
    RemoteMessage? initialMessage =
        await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      if (context.mounted) {
        handelMsg(context, initialMessage);
      }
    }

    // Handle notification opened while app is in background
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      handelMsg(context, message);
    });
  }
}
