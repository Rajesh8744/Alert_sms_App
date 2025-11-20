import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class PushService {
  static final _fm = FirebaseMessaging.instance;
  static final _local = FlutterLocalNotificationsPlugin();

  static Future init() async {
    await _fm.requestPermission(alert: true, badge: true, sound: true);
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();
    const initSettings = InitializationSettings(android: androidInit, iOS: iosInit);
    await _local.initialize(initSettings);
    FirebaseMessaging.onMessage.listen((message) {
      if (message.notification != null) {
        _local.show(
          message.hashCode,
          message.notification!.title,
          message.notification!.body,
          const NotificationDetails(
            android: AndroidNotificationDetails('scaas_channel', 'SCAAS Alerts', importance: Importance.max, priority: Priority.high),
          ),
        );
      }
    });
    FirebaseMessaging.instance.subscribeToTopic('alerts');
    final token = await _fm.getToken();
    // print token for debugging
    // ignore: avoid_print
    print("FCM Token: $token");
  }
}
