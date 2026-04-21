import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

class FirebaseApi {
  final _firebaseMessaging = FirebaseMessaging.instance;

  Null get context => null;

  Future<void> initNotification() async {
    // iOS permission
    await _firebaseMessaging.requestPermission();

    // FCM token olish
    String? token = await _firebaseMessaging.getToken();
    print("📲 Firebase Token: $token");

    // Xabar foreground holatda kelsa
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print("🔔 Foreground notification:");
      print("   📩 Title: ${message.notification?.title}");
      print("   📝 Body: ${message.notification?.body}");
      print("   🧾 Data: ${message.data}");
    });

    // Ilova background yoki o'chirilgan holatda turganida ochilsa
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print("📬 Notification opened from background:");
      print("   📩 Title: ${message.notification?.title}");
      print("   🧾 Data: ${message.data}");
    });
  }
}
