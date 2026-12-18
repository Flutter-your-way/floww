import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_integrations.dart';

import '../models/wearable_device.dart';

class WearableGuideStep {
  const WearableGuideStep({required this.title, required this.detail});

  final String title;
  final String detail;
}

class WearableGuides {
  WearableGuides._();

  static const String questionId = 'wearable_device';

  static String sourceNameOf({required bool ios}) =>
      ios ? AppIntegrations.appleHealthName : AppIntegrations.healthConnectName;

  static IconData iconOf(WearableDevice device) => switch (device) {
    WearableDevice.oura => AppIcons.wearable,
    WearableDevice.other => AppIcons.wearable,
    WearableDevice.none => AppIcons.screenTime,
    _ => AppIcons.wearable,
  };

  static String descriptionOf(WearableDevice device, {required bool ios}) {
    final source = sourceNameOf(ios: ios);
    return switch (device) {
      WearableDevice.appleWatch => 'Syncs to Apple Health on its own',
      WearableDevice.oura => 'Sleep, readiness and HRV',
      WearableDevice.whoop => 'Strain, recovery and sleep',
      WearableDevice.garmin => 'Through the Garmin Connect app',
      WearableDevice.fitbit =>
        ios ? 'Fitbit trackers' : 'Fitbit trackers and Pixel Watch',
      WearableDevice.samsung => 'Through the Samsung Health app',
      WearableDevice.other => 'Any watch or ring that shares with $source',
      WearableDevice.none => 'Just my phone',
    };
  }

  static String? companionAppOf(WearableDevice device) => switch (device) {
    WearableDevice.oura => 'the Oura app',
    WearableDevice.whoop => 'the WHOOP app',
    WearableDevice.garmin => 'Garmin Connect',
    WearableDevice.fitbit => 'the Fitbit app',
    WearableDevice.samsung => 'Samsung Health',
    WearableDevice.other => "your device's app",
    _ => null,
  };

  static String titleOf(WearableDevice? device) => switch (device) {
    null => 'Connect your health data',
    WearableDevice.none => 'Sync your phone',
    WearableDevice.other => 'Sync your wearable',
    _ => 'Sync your ${device.title}',
  };

  static const String pickDeviceLabel = 'Choose your wearable';

  static const String changeDeviceLabel = 'Change';

  static const String deviceSheetTitle = 'Your wearable';

  static const String deviceSectionLabel = 'Your device';

  static const String stepsSectionLabel = 'How to connect';

  static String subtitleOf(WearableDevice? device, {required bool ios}) {
    final source = sourceNameOf(ios: ios);
    if (device == null) {
      return 'WAVE plans each day around your activity, sleep and heart rate. '
          'Tell us what you wear and we show you how to connect it.';
    }
    if (!device.isWearable) {
      return 'WAVE plans each day around how much you move. Your phone '
          'already counts your steps, so you only need to allow Floww in '
          '$source.';
    }
    return 'WAVE plans each day around your sleep, heart rate and recovery. '
        '${device == WearableDevice.other ? 'Your wearable' : device.title} '
        'shares them through $source in three quick steps.';
  }

  static String deviceCaptionOf(WearableDevice? device, {required bool ios}) =>
      switch (device) {
        null => 'The steps below match it',
        WearableDevice.none => 'Using your phone for now',
        _ => descriptionOf(device, ios: ios),
      };

  static WearableGuideStep prepareStep(
    WearableDevice? device, {
    required bool ios,
  }) {
    final source = sourceNameOf(ios: ios);
    return switch (device) {
      WearableDevice.appleWatch => const WearableGuideStep(
        title: 'Wear your Apple Watch to bed',
        detail:
            'It saves to Apple Health by itself. Overnight wear gives WAVE '
            'your sleep, resting heart rate and HRV.',
      ),
      WearableDevice.oura => WearableGuideStep(
        title: 'Turn on $source in the Oura app',
        detail: 'Open Settings › $source in the Oura app and allow all data.',
      ),
      WearableDevice.whoop => WearableGuideStep(
        title: 'Turn on $source in the WHOOP app',
        detail:
            'Open Settings › Integrations › $source in the WHOOP app and '
            'allow all data.',
      ),
      WearableDevice.garmin => WearableGuideStep(
        title: 'Turn on $source in Garmin Connect',
        detail:
            'Open Settings › Connected Apps › $source in Garmin Connect and '
            'turn every category on.',
      ),
      WearableDevice.fitbit when ios => const WearableGuideStep(
        title: "Fitbit can't share with Apple Health",
        detail:
            'Fitbit only reaches Apple Health through a third-party bridge '
            'app. Connect anyway so WAVE gets the steps your iPhone counts.',
      ),
      WearableDevice.fitbit => const WearableGuideStep(
        title: 'Turn on Health Connect in the Fitbit app',
        detail:
            'Open your profile › Settings › Health Connect in the Fitbit app '
            'and turn sync on.',
      ),
      WearableDevice.samsung => const WearableGuideStep(
        title: 'Turn on Health Connect in Samsung Health',
        detail:
            'Open Settings › Health Connect in Samsung Health and allow it to '
            'share your data.',
      ),
      WearableDevice.other => WearableGuideStep(
        title: 'Turn on $source in your device app',
        detail:
            'Look for $source under Settings or Connected apps and allow '
            'all data.',
      ),
      null || WearableDevice.none => WearableGuideStep(
        title: 'Keep your phone with you',
        detail: ios
            ? 'Your iPhone logs steps and distance while you carry it.'
            : 'Your phone logs steps while you carry it. Most step apps '
                  'already share with Health Connect.',
      ),
    };
  }

  static WearableGuideStep allowStep({required bool ios}) => ios
      ? const WearableGuideStep(
          title: 'Allow Floww in Apple Health',
          detail:
              'Tap Connect, choose Turn On All, then tap Allow. Anything left '
              'off stays hidden from WAVE.',
        )
      : const WearableGuideStep(
          title: 'Allow Floww in Health Connect',
          detail: 'Tap Connect, turn on Allow all, then tap Allow.',
        );

  static String allowDoneDetail({required bool ios}) =>
      'Floww is connected to ${sourceNameOf(ios: ios)}.';

  static const String verifyTitle = 'See your data come in';

  static const String verifyIdleDetail =
      "WAVE checks today's numbers as soon as you connect.";

  static const String verifyCheckingDetail = 'Checking your data…';

  static const String verifyEmptyDetail =
      'Nothing for today yet. Try the tips below.';

  static const String troubleshootTitle = 'No data yet?';

  static List<String> troubleshootTips(
    WearableDevice? device, {
    required bool ios,
  }) {
    final source = sourceNameOf(ios: ios);
    final app = device == null ? null : companionAppOf(device);
    return [
      if (app != null)
        'Open $app once so it sends its latest data to $source.'
      else if (device == WearableDevice.appleWatch)
        'Keep your Apple Watch on and unlocked for a few minutes so it syncs.'
      else
        'Walk around with your phone for a few minutes, then check again.',
      ios
          ? 'In Apple Health, tap your profile picture › Apps › Floww and turn '
                'on every category.'
          : 'In Health Connect, open App permissions › Floww and turn on '
                'Allow all.',
    ];
  }
}
