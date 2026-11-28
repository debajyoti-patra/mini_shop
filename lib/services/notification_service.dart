import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:mini_shop/firebase_options.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (_) {
    /* Firebase configuration is added by the app owner. */
  }
}

class NotificationService {
  static final _local = FlutterLocalNotificationsPlugin();
  static bool configured = false;

  static Future<void> initialize() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    try {
      await _local.initialize(const InitializationSettings(android: android));
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
      await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      const channel = AndroidNotificationChannel(
        'mini_shop_updates',
        'MiniShop updates',
        description: 'Order and store notifications',
        importance: Importance.high,
      );
      await _local
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(channel);
      FirebaseMessaging.onMessage.listen((message) async {
        final notification = message.notification;
        if (notification == null) return;
        await _local.show(
          notification.hashCode,
          notification.title,
          notification.body,
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'mini_shop_updates',
              'MiniShop updates',
              importance: Importance.high,
              priority: Priority.high,
            ),
          ),
        );
      });
      configured = true;
    } catch (error) {
      if (kDebugMode) debugPrint('FCM not configured yet: $error');
    }
  }
}
