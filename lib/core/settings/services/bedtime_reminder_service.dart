import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import 'package:floww/config/utils/notifications/local_notifications.dart';
import 'package:floww/config/utils/notifications/notification_tones.dart';
import 'package:floww/core/settings/models/bedtime_reminder.dart';

class BedtimeReminderService {
  BedtimeReminderService({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? LocalNotifications.plugin;

  static const int _notificationId = 4201;
  static const String _payload = 'bedtime_reminder';
  static const String _channelId = 'bedtime_reminder';
  static const String _channelName = 'Bedtime reminder';
  static const String _channelDescription =
      'Tells you when to start winding down for bed';

  final FlutterLocalNotificationsPlugin _plugin;

  Future<void> replace(BedtimeReminder? reminder) async {
    try {
      await LocalNotifications.ensureInitialized();
      await _plugin.cancel(id: _notificationId);
      if (reminder == null) return;
      await _plugin.zonedSchedule(
        id: _notificationId,
        title: reminder.title,
        body: reminder.body,
        scheduledDate: tz.TZDateTime.from(
          reminder.nextAfter(DateTime.now()).toUtc(),
          tz.UTC,
        ),
        notificationDetails: NotificationTones.details(
          channelId: _channelId,
          channelName: _channelName,
          channelDescription: _channelDescription,
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: _payload,
      );
    } catch (error) {
      debugPrint('bedtime reminder sync failed: $error');
    }
  }
}
