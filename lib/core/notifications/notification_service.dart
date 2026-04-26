import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/data/latest.dart' as tzData;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  /// 🚀 Initialize notification system
  Future<void> init() async {
    tzData.initializeTimeZones();

    if (Platform.isAndroid) {
      await requestNotificationPermission();
    }

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const settings = InitializationSettings(android: androidSettings);

    await _notifications.initialize(settings);

    debugPrint("✅ Notification service initialized");
  }

  /// ⏰ Schedule medicine reminder
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
  }) async {
    if (!scheduledTime.isAfter(DateTime.now())) {
      debugPrint("⏭ Skipped past notification");
      return;
    }

    final androidDetails = AndroidNotificationDetails(
      'medicine_alarm_channel',
      'Medicine Alarms',
      channelDescription: 'Alarm to remind medicine intake',

      // 🔊 IMPORTANT
      importance: Importance.max,
      priority: Priority.high,

      playSound: true,
      sound: const RawResourceAndroidNotificationSound('alarm'),

      enableVibration: true,
      vibrationPattern: Int64List.fromList(const [0, 500, 500, 500]),

      category: AndroidNotificationCategory.alarm,
      fullScreenIntent: true,

      ongoing: true, // keeps notification until user dismisses
      autoCancel: false,
    );

    final notificationDetails = NotificationDetails(android: androidDetails);

    await _notifications.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduledTime, tz.local),
      notificationDetails,
      androidAllowWhileIdle: true,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );

    debugPrint("✅ Alarm scheduled at $scheduledTime");
  }

  /// 🗑 Cancel a single notification
  Future<void> cancel(int id) async {
    await _notifications.cancel(id);
    debugPrint("🗑 Notification $id cancelled");
  }

  /// 🗑 Cancel all notifications
  Future<void> cancelAll() async {
    await _notifications.cancelAll();
    debugPrint("🗑 All notifications cancelled");
  }

  /// 🔔 Request notification permission (Android 13+)
  Future<void> requestNotificationPermission() async {
    final status = await Permission.notification.request();
    debugPrint("🔔 Notification permission: $status");
  }
}
