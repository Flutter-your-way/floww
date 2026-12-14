import 'dart:async';

import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:floww/core/app_update/models/app_update_config.dart';

class AppUpdateService {
  AppUpdateService({FirebaseRemoteConfig? remoteConfig})
    : _injected = remoteConfig;

  final FirebaseRemoteConfig? _injected;

  FirebaseRemoteConfig get _remoteConfig =>
      _injected ?? FirebaseRemoteConfig.instance;

  static const String requiredKey = 'force_update_required';
  static const String titleKey = 'force_update_title';
  static const String messageKey = 'force_update_message';
  static const String iosUrlKey = 'force_update_url_ios';
  static const String androidUrlKey = 'force_update_url_android';

  static const String defaultTitle = 'A new version is available';
  static const String defaultMessage =
      'We have released a new version of Floww.\n'
      'Please update to continue using the app.';
  static const String defaultAndroidUrl =
      'https://play.google.com/store/apps/details?id=com.flowwfitness.app';

  static const Duration fetchTimeout = Duration(seconds: 10);
  static const Duration releaseFetchInterval = Duration(hours: 1);

  Future<AppUpdateConfig> load() async {
    await _remoteConfig.setConfigSettings(
      RemoteConfigSettings(
        fetchTimeout: fetchTimeout,
        minimumFetchInterval: kReleaseMode
            ? releaseFetchInterval
            : Duration.zero,
      ),
    );
    await _remoteConfig.setDefaults(const {
      requiredKey: false,
      titleKey: defaultTitle,
      messageKey: defaultMessage,
      iosUrlKey: '',
      androidUrlKey: defaultAndroidUrl,
    });
    await _remoteConfig.activate();
    return current;
  }

  Future<AppUpdateConfig> refresh() async {
    await _remoteConfig.fetchAndActivate();
    return current;
  }

  Stream<AppUpdateConfig> watch() =>
      _remoteConfig.onConfigUpdated.asyncMap((_) async {
        await _remoteConfig.activate();
        return current;
      });

  AppUpdateConfig get current => AppUpdateConfig(
    isRequired: _remoteConfig.getBool(requiredKey),
    title: _orDefault(_remoteConfig.getString(titleKey), defaultTitle),
    message: _orDefault(_remoteConfig.getString(messageKey), defaultMessage),
    storeUrl: _remoteConfig.getString(
      defaultTargetPlatform == TargetPlatform.iOS ? iosUrlKey : androidUrlKey,
    ),
  );

  Future<bool> openStore(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme) return false;
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (error) {
      debugPrint('AppUpdateService openStore failed: $error');
      return false;
    }
  }

  String _orDefault(String value, String fallback) =>
      value.trim().isEmpty ? fallback : value.replaceAll(r'\n', '\n');
}
