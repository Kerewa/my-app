import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
// Top-level function for background message handling (Required by FCM)
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (kDebugMode) {
    print("Handling a background message: ${message.messageId}");
    print("Notification Title: ${message.notification?.title}");
    print("Notification Body: ${message.notification?.body}");
  }
}
class NotificationService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  bool _initialized = false;
  Future<void> initialize() async {
    if (_initialized) return;
    try {
      // 1. Request notification permissions (iOS and Android 13+)
      NotificationSettings settings = await _fcm.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );
      if (kDebugMode) {
        print('User granted notification permission: ${settings.authorizationStatus}');
      }
      // 2. Register background handler
      FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
      // 3. Handle messages when the app is in the foreground
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        if (kDebugMode) {
          print('Got a message whilst in the foreground!');
          print('Message data: ${message.data}');
        }
        if (message.notification != null) {
          if (kDebugMode) {
            print('Message also contained a notification: ${message.notification}');
          }
          // Note: Here you can trigger local notifications if needed using flutter_local_notifications
        }
      });
      // 4. Handle notification clicks when app is opened from background
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        if (kDebugMode) {
          print('A new onMessageOpenedApp event was published!');
        }
        // Navigate or take action based on message.data
      });
      _initialized = true;
    } catch (e) {
      if (kDebugMode) {
        print("FCM initialization skipped/failed: $e");
      }
    }
  }
  // Subscribe ICT staff to the ICT notification topic
  Future<void> subscribeToIctTopic() async {
    try {
      await _fcm.subscribeToTopic('ict_team');
      if (kDebugMode) {
        print('Subscribed to topic: ict_team');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error subscribing to topic: $e');
      }
    }
  }
  // Unsubscribe (e.g., when signing out)
  Future<void> unsubscribeFromIctTopic() async {
    try {
      await _fcm.unsubscribeFromTopic('ict_team');
      if (kDebugMode) {
        print('Unsubscribed from topic: ict_team');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error unsubscribing from topic: $e');
      }
    }
  }
  // Get FCM token (useful for sending individual targeted notifications)
  Future<String?> getToken() async {
    try {
      return await _fcm.getToken();
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching FCM token: $e');
      }
      return null;
    }
  }
}
