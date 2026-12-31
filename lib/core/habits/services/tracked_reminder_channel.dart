import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'package:floww/core/habits/models/habit_reminder.dart';

class TrackedReminderChannel {
  const TrackedReminderChannel();

  static const MethodChannel _channel = MethodChannel(
    'floww/tracked_reminders',
  );
  static const String _replaceAllMethod = 'replaceAll';

  bool get isSupported => Platform.isAndroid;

  Future<void> replaceAll(
    List<HabitReminder> reminders,
    NotificationDetails details,
  ) async {
    if (!isSupported) return;
    final android = details.android;
    final sound = android?.sound;
    try {
      await _channel.invokeMethod<void>(_replaceAllMethod, {
        'channelId': android?.channelId,
        'channelName': android?.channelName,
        'channelDescription': android?.channelDescription,
        'sound': sound is RawResourceAndroidNotificationSound
            ? sound.sound
            : null,
        'reminders': jsonEncode([
          for (final reminder in reminders)
            {
              'at': reminder.at.millisecondsSinceEpoch,
              'title': reminder.title,
              'body': reminder.body,
              'tracked': reminder.tracked!.toJson(),
            },
        ]),
      });
    } on MissingPluginException {
      return;
    } on PlatformException catch (e, stackTrace) {
      debugPrint('tracked reminders sync failed: $e\n$stackTrace');
    }
  }
}
