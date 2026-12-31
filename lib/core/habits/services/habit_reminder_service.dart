import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import 'package:floww/config/utils/notifications/notification_tones.dart';
import 'package:floww/config/utils/notifications/local_notifications.dart';
import 'package:floww/core/habits/models/habit_reminder.dart';
import 'package:floww/core/habits/services/tracked_reminder_channel.dart';

class HabitReminderService {
  HabitReminderService({
    FlutterLocalNotificationsPlugin? plugin,
    TrackedReminderChannel? trackedChannel,
  }) : _plugin = plugin ?? LocalNotifications.plugin,
       _trackedChannel = trackedChannel ?? const TrackedReminderChannel();

  static const String _payload = 'habit_reminder';
  static const String _payloadSeparator = '|';
  static const int _baseId = 20000;
  static const String _channelId = 'habit_reminder';
  static const String _channelName = 'Habit reminders';
  static const String _channelDescription =
      'Reminds you to complete your habits at the time you chose';

  NotificationDetails get _details => NotificationTones.details(
    channelId: _channelId,
    channelName: _channelName,
    channelDescription: _channelDescription,
  );

  final FlutterLocalNotificationsPlugin _plugin;
  final TrackedReminderChannel _trackedChannel;

  Future<void> replaceAll(List<HabitReminder> reminders) async {
    try {
      if (reminders.isEmpty) {
        await LocalNotifications.ensureInitialized();
      } else {
        await LocalNotifications.requestPermissionOnce();
      }
      await _cancelScheduled();
      final native = [
        if (_trackedChannel.isSupported)
          for (final reminder in reminders)
            if (reminder.tracked != null) reminder,
      ];
      await _trackedChannel.replaceAll(native, _details);
      for (var index = 0; index < reminders.length; index++) {
        final reminder = reminders[index];
        if (native.contains(reminder)) continue;
        await _plugin.zonedSchedule(
          id: _baseId + index,
          title: reminder.title,
          body: reminder.body,
          scheduledDate: tz.TZDateTime.from(reminder.at.toUtc(), tz.UTC),
          notificationDetails: _details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          payload: payloadOf(reminder),
        );
      }
    } catch (error) {
      debugPrint('habit reminders sync failed: $error');
    }
  }

  @visibleForTesting
  static String payloadOf(HabitReminder reminder) {
    final tracked = reminder.tracked;
    return tracked == null
        ? _payload
        : '$_payload$_payloadSeparator${jsonEncode(tracked.toJson())}';
  }

  static bool _isOurs(String? payload) =>
      payload == _payload ||
      (payload?.startsWith('$_payload$_payloadSeparator') ?? false);

  Future<void> _cancelScheduled() async {
    final pending = await _plugin.pendingNotificationRequests();
    for (final request in pending) {
      if (_isOurs(request.payload)) await _plugin.cancel(id: request.id);
    }
  }
}
