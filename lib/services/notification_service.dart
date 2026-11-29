// import 'package:firebase_core/firebase_core.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import 'package:mini_shop/firebase_options.dart';

// @pragma('vm:entry-point')
// Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
//   try {
//     await Firebase.initializeApp(
//       options: DefaultFirebaseOptions.currentPlatform,
//     );
//   } catch (_) {
//     /* Firebase configuration is added by the app owner. */
//   }
// }

// class NotificationService {
//   static final _local = FlutterLocalNotificationsPlugin();
//   static bool configured = false;

//   static Future<void> initialize() async {
//     const android = AndroidInitializationSettings('@mipmap/ic_launcher');
//     try {
//       await _local.initialize(const InitializationSettings(android: android));
//       await Firebase.initializeApp(
//         options: DefaultFirebaseOptions.currentPlatform,
//       );
//       FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
//       await FirebaseMessaging.instance.requestPermission(
//         alert: true,
//         badge: true,
//         sound: true,
//       );
//       const channel = AndroidNotificationChannel(
//         'mini_shop_updates',
//         'MiniShop updates',
//         description: 'Order and store notifications',
//         importance: Importance.high,
//       );
//       await _local
//           .resolvePlatformSpecificImplementation<
//             AndroidFlutterLocalNotificationsPlugin
//           >()
//           ?.createNotificationChannel(channel);
//       FirebaseMessaging.onMessage.listen((message) async {
//         final notification = message.notification;
//         if (notification == null) return;
//         await _local.show(
//           notification.hashCode,
//           notification.title,
//           notification.body,
//           const NotificationDetails(
//             android: AndroidNotificationDetails(
//               'mini_shop_updates',
//               'MiniShop updates',
//               importance: Importance.high,
//               priority: Priority.high,
//             ),
//           ),
//         );
//       });
//       configured = true;
//     } catch (error) {
//       if (kDebugMode) debugPrint('FCM not configured yet: $error');
//     }
//   }
// }

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../firebase_options.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  debugPrint('Background notification: ${message.messageId}');
}

class NotificationService {
  static final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'mini_shop_updates',
    'MiniShop updates',
    description: 'Order and store notifications',
    importance: Importance.high,
  );

  static Future<void> initialize() async {
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    await _local.initialize(
      const InitializationSettings(android: androidSettings),
    );

    final messaging = FirebaseMessaging.instance;

    // Register background handler.
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    // Request notification permission.
    final settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    debugPrint('Notification permission: ${settings.authorizationStatus}');

    // Create Android notification channel.
    await _local
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_channel);

    // Get FCM token for testing.
    final token = await messaging.getToken();

    debugPrint('FCM TOKEN: $token');
    //f1ixJyzFQL6llhDHoh5WYE:APA91bGS_hr2MKFStllGMOVK0zE78BhS-5SbDUoHrOYEZkkPAjbaYksxvuI6C0e9v6XzZR4JIHm2w3yl5ijcAvFaWOLGJy2oR9TDzHe7TOBHBOamP8S_I54

    // Foreground notification handling.
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      final notification = message.notification;

      if (notification == null) return;

      await _local.show(
        notification.hashCode,
        notification.title,
        notification.body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            _channel.id,
            _channel.name,
            channelDescription: _channel.description,
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          ),
        ),
      );
    });

    // Notification tapped while app is in background.
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      debugPrint('Notification opened: ${message.messageId}');
    });

    // Notification tapped when app was terminated.
    final initialMessage = await messaging.getInitialMessage();

    if (initialMessage != null) {
      debugPrint('App opened from notification');
    }
  }
}
