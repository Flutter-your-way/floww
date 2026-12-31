import 'dart:async';

import 'package:flutter/widgets.dart';

import 'package:floww/config/utils/notifications/notification_tones.dart';
import 'package:floww/config/utils/streams/combine_latest.dart';
import 'package:floww/core/profile/models/profile_account.dart';
import 'package:floww/core/profile/services/profile_service.dart';
import 'package:floww/core/settings/models/bedtime_reminder.dart';
import 'package:floww/core/settings/models/settings_view_data.dart';
import 'package:floww/core/settings/services/bedtime_reminder_service.dart';
import 'package:floww/core/settings/services/settings_service.dart';

class BedtimeReminderProvider {
  BedtimeReminderProvider(
    this._userIds, {
    ProfileService? profileService,
    SettingsService? settingsService,
    BedtimeReminderService? reminderService,
  }) : _profileService = profileService ?? ProfileService(),
       _settingsService = settingsService ?? SettingsService(),
       _reminderService = reminderService ?? BedtimeReminderService();

  static const String notificationId = 'sleep_reminder';

  final Stream<String?> _userIds;
  final ProfileService _profileService;
  final SettingsService _settingsService;
  final BedtimeReminderService _reminderService;

  StreamSubscription<String?>? _userWatch;
  StreamSubscription<List<Object?>>? _dataWatch;
  AppLifecycleListener? _lifecycle;
  Future<void> _queue = Future.value();
  BedtimeReminder? _reminder;

  void start() {
    NotificationTones.selected.addListener(_sync);
    _lifecycle ??= AppLifecycleListener(onResume: _sync);
    _userWatch ??= _userIds.listen(
      _onUser,
      onError: (Object error) =>
          debugPrint('bedtime reminder user watch failed: $error'),
    );
  }

  void dispose() {
    NotificationTones.selected.removeListener(_sync);
    _lifecycle?.dispose();
    _userWatch?.cancel();
    _dataWatch?.cancel();
  }

  void _onUser(String? uid) {
    _dataWatch?.cancel();
    _dataWatch = null;
    if (uid == null) {
      _reminder = null;
      _sync();
      return;
    }
    _dataWatch =
        combineLatest([
          _profileService.watchAccount(),
          _settingsService.watchNotifications(),
        ]).listen(
          (values) {
            _reminder = reminderOf(
              values[0]! as ProfileAccount,
              values[1]! as NotificationSettings,
            );
            _sync();
          },
          onError: (Object error) =>
              debugPrint('bedtime reminder watch failed: $error'),
        );
  }

  void _sync() {
    final reminder = _reminder;
    _queue = _queue.then((_) => _reminderService.replace(reminder));
  }

  @visibleForTesting
  static BedtimeReminder? reminderOf(
    ProfileAccount account,
    NotificationSettings settings,
  ) {
    final bedtime = account.bedtimeMinutes;
    final isEnabled =
        settings.master.isEnabled &&
        settings.sections.any(
          (section) => section.items.any(
            (item) => item.id == notificationId && item.isEnabled,
          ),
        );
    if (bedtime == null || !isEnabled) return null;
    return BedtimeReminder(
      bedtimeMinutes: bedtime,
      sleepGoalHours: account.sleepTargetHours,
    );
  }
}
