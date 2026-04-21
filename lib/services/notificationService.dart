import 'package:firebase_messaging/firebase_messaging.dart';
import "package:legal_mobile/modal/notification_modal.dart";

class notificationService {
  Future<void> handleFirebaseNotificationMessages() async {
    //   Foregrounddan kelgan messagelarni tutib olamiz
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (message.notification != null) {
        NotificationModel notificationModel = NotificationModel.fromJson(
          message.data,
        );
      }
    });
  }
}
