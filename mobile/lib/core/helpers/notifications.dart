import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import '../../config/network_service.dart';

class Notifications {
  static Future<void> init() async {
    try {
      await Firebase.initializeApp();
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission();
      final token = await messaging.getToken();
      if (token != null) {
        try {
          await NetworkService.instance.dio
              .patch('/profile/me', data: {'fcmToken': token});
        } catch (_) {}
      }
      FirebaseMessaging.onMessage.listen((m) {
        debugPrint('Push received: ${m.notification?.title}');
      });
    } catch (e) {
      debugPrint('Firebase init skipped: $e');
    }
  }
}
