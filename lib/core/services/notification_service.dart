import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class NotificationService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    // Initialize Timezone
    tz.initializeTimeZones();

    // Request permission (Android 13+ and iOS)
    NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      debugPrint('User granted notification permission');
    }

    // Initialize Local Notifications for Foreground
    const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings iosSettings = DarwinInitializationSettings();
    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(initSettings);

    // Create Android Channel for high priority
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'high_importance_channel',
      'High Importance Notifications',
      description: 'This channel is used for important notifications.',
      importance: Importance.max,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    // Listen for foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      saveNotification(message);
      RemoteNotification? notification = message.notification;
      AndroidNotification? android = message.notification?.android;

      if (notification != null && android != null) {
        _localNotifications.show(
          notification.hashCode,
          notification.title,
          notification.body,
          NotificationDetails(
            android: AndroidNotificationDetails(
              channel.id,
              channel.name,
              channelDescription: channel.description,
              icon: android.smallIcon,
            ),
          ),
        );
      }
    });

    // Handle background/terminated messages
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Save token if user is logged in
    _messaging.getToken().then((token) {
      debugPrint('FCM Token: $token');
      updateToken(token);
    });

    // Listen for token refresh
    _messaging.onTokenRefresh.listen(updateToken);
  }

  static Future<void> showStreakMilestone(int streak) async {
    await _localNotifications.show(
      999,
      'Streak Milestone! 🔥',
      'Congratulations on reaching a $streak day streak! Keep it up!',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'high_importance_channel',
          'High Importance Notifications',
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  static Future<void> scheduleStreakReminder() async {
    // Cancel existing reminder first
    await _localNotifications.cancel(888);

    // Schedule for 24 hours from now
    await _localNotifications.zonedSchedule(
      888,
      'Your streak is at risk! ⚠️',
      'Don\'t forget to practice today to keep your streak alive!',
      tz.TZDateTime.now(tz.local).add(const Duration(hours: 23)), // Remind slightly before 24h
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'high_importance_channel',
          'High Importance Notifications',
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  static Future<void> cancelStreakReminder() async {
    await _localNotifications.cancel(888);
  }

  static Future<void> showLevelUpNotification(String newLevel) async {
    await _localNotifications.show(
      777,
      'Level Up! 🏆',
      'You have reached the $newLevel level! Your dedication is paying off.',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'high_importance_channel',
          'High Importance Notifications',
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  static Future<void> showTotalTimeMilestone(int hours) async {
    await _localNotifications.show(
      666,
      'Time Milestone! ⏱️',
      'You have practiced for a total of $hours hours! That is incredible progress.',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'high_importance_channel',
          'High Importance Notifications',
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  static Future<void> saveNotification(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;

    await sendInternalNotification(
      title: notification.title ?? 'New Message',
      body: notification.body ?? '',
      data: message.data,
    );
  }

  static Future<void> sendInternalNotification({
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final messageId = DateTime.now().millisecondsSinceEpoch.toString();
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('notifications')
          .doc(messageId)
          .set({
        'title': title,
        'body': body,
        'sentTime': DateTime.now().toIso8601String(),
        'isRead': false,
        'data': data ?? {},
      });
      debugPrint('Internal notification saved: $messageId');
    } catch (e) {
      debugPrint('Error saving internal notification: $e');
    }
  }

  static Future<void> updateToken(String? token) async {
    if (token == null) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
        'fcmToken': token,
        'lastTokenUpdate': FieldValue.serverTimestamp(),
      }).catchError((e) => debugPrint('Error saving FCM token: $e'));
    }
  }
}

// Global background handler
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  await NotificationService.saveNotification(message);
  debugPrint('Handling a background message: ${message.messageId}');
}
