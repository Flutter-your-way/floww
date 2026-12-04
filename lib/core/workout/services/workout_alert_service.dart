import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:wakelock_plus/wakelock_plus.dart';

import 'package:floww/config/utils/notifications/notification_tones.dart';
import 'package:floww/config/utils/notifications/local_notifications.dart';

class WorkoutAlertService {
  WorkoutAlertService({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? LocalNotifications.plugin;

  static const int _restNotificationId = 4101;
  static const String _channelId = 'workout_rest';
  static const String _channelName = 'Rest timer';
  static const String _channelDescription =
      'Tells you when your rest between sets is over';
  static const String restTitle = "Rest's over, let's go!";
  static const String workTitle = "Time's up, nice work!";

  final FlutterLocalNotificationsPlugin _plugin;

  Future<void> keepAwake(bool enabled) async {
    try {
      await WakelockPlus.toggle(enable: enabled);
    } catch (error) {
      debugPrint('keepAwake failed: $error');
    }
  }

  Future<void> scheduleRestEnd(
    DateTime endsAt,
    String nextLabel, {
    String title = restTitle,
  }) async {
    try {
      await LocalNotifications.requestPermissionOnce();
      await _plugin.cancel(id: _restNotificationId);
      if (!endsAt.isAfter(DateTime.now())) return;
      await _plugin.zonedSchedule(
        id: _restNotificationId,
        title: title,
        body: nextLabel,
        scheduledDate: tz.TZDateTime.from(endsAt.toUtc(), tz.UTC),
        notificationDetails: NotificationTones.details(
          channelId: _channelId,
          channelName: _channelName,
          channelDescription: _channelDescription,
          interruptionLevel: InterruptionLevel.timeSensitive,
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (error) {
      debugPrint('scheduleRestEnd failed: $error');
    }
  }

  Future<void> cancelRestEnd() async {
    try {
      if (!LocalNotifications.isInitialized) return;
      await _plugin.cancel(id: _restNotificationId);
    } catch (error) {
      debugPrint('cancelRestEnd failed: $error');
    }
  }
}
