import 'dart:async';
import 'package:flutter/services.dart';
import 'notification_service.dart';

class NotificationActionHandler {
  static const EventChannel _channel = EventChannel('medicine_alarm_actions');

  static StreamSubscription? _subscription;

  static void startListening() {
    _subscription ??= _channel.receiveBroadcastStream().listen((event) async {
      final action = event['action'];
      final id = event['notification_id'];

      if (action == 'TAKEN_ACTION') {
        await NotificationService().cancelAll();
        // TODO: Save taken to Firestore
      }

      if (action == 'SNOOZE_ACTION') {
        await NotificationService().cancelAll();
        await NotificationService().scheduleNotification(
          id: id,
          title: "💊 Snoozed",
          body: "Time to take medicine",
          scheduledTime: DateTime.now().add(const Duration(minutes: 10)),
        );
      }
    });
  }
}
