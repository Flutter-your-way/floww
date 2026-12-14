import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:floww/config/constants/app_api.dart';
import 'package:floww/config/services/app_api_client.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/core/habits/models/habit_nudge.dart';

class HabitNudgeService {
  HabitNudgeService({AppApiClient? apiClient})
    : _apiClient = apiClient ?? AppApiClient();

  static const String _messagesKey = 'habit_nudge_messages';
  static const String _dismissedKey = 'habit_nudge_dismissed';
  static const int _keepDays = 2;

  final AppApiClient _apiClient;

  bool get _isSignedIn {
    try {
      return FirebaseAuth.instance.currentUser != null;
    } catch (e) {
      return false;
    }
  }

  Future<String?> cachedMessage(String key) async {
    final messages = await _readMap(_messagesKey);
    final message = messages[key];
    return message is String ? message : null;
  }

  Future<String?> personalise(HabitNudge nudge, {required String draft}) async {
    final cached = await cachedMessage(nudge.key);
    if (cached != null) return cached;
    if (!_isSignedIn) return null;
    try {
      final data = await _apiClient.post(
        AppApi.habitNudge,
        body: {
          'kind': nudge.kind.name,
          'habit': nudge.habitTitle,
          'isQuit': nudge.isQuit,
          'streakDays': nudge.streakDays,
          'previousStreakDays': nudge.previousStreakDays,
          'missedDays': nudge.missedDays,
          'recentSlips': nudge.recentSlips,
          'draft': draft,
        },
        timeout: AppApi.habitNudgeTimeout,
      );
      final message = data['message'];
      if (message is! String || message.trim().isEmpty) return null;
      await _writeEntry(_messagesKey, nudge.key, message.trim());
      return message.trim();
    } catch (e) {
      debugPrint('habit nudge personalise failed: $e');
      return null;
    }
  }

  Future<Set<String>> dismissedKeys() async =>
      (await _readMap(_dismissedKey)).keys.toSet();

  Future<void> dismiss(String key) => _writeEntry(_dismissedKey, key, true);

  Future<Map<String, dynamic>> _readMap(String storageKey) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(storageKey);
      if (raw == null) return {};
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : {};
    } catch (e) {
      debugPrint('habit nudge cache unavailable: $e');
      return {};
    }
  }

  Future<void> _writeEntry(String storageKey, String key, Object value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final entries = await _readMap(storageKey);
      final today = AppDateUtils.dateOnly(DateTime.now());
      final recent = {
        for (var offset = 0; offset < _keepDays; offset++)
          AppDateUtils.dateKey(AppDateUtils.addDays(today, -offset)),
      };
      entries
        ..removeWhere((entry, _) => !recent.contains(entry.split('|').first))
        ..[key] = value;
      await prefs.setString(storageKey, jsonEncode(entries));
    } catch (e) {
      debugPrint('habit nudge cache write failed: $e');
    }
  }
}
