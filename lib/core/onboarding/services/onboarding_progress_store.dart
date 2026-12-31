import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:floww/core/onboarding/models/saved_onboarding.dart';

class OnboardingProgressStore {
  OnboardingProgressStore({FlutterSecureStorage? storage})
    : _storage =
          storage ??
          const FlutterSecureStorage(
            iOptions: IOSOptions(
              accessibility: KeychainAccessibility.first_unlock_this_device,
            ),
          );

  static const String _key = 'floww_onboarding_progress';

  final FlutterSecureStorage _storage;
  Future<void> _last = Future<void>.value();

  Future<SavedOnboarding?> load(String? uid) async {
    try {
      final raw = await _storage.read(key: _key);
      if (raw == null) return null;
      final saved = SavedOnboarding.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      if (uid != null && saved.uid == uid) return saved;
    } catch (e) {
      debugPrint('onboarding progress could not be read: ${e.runtimeType}');
    }
    await clear();
    return null;
  }

  Future<void> save(SavedOnboarding saved) => _queue(
    () => _storage.write(key: _key, value: jsonEncode(saved.toJson())),
  );

  Future<void> clear() => _queue(() => _storage.delete(key: _key));

  Future<void> _queue(Future<void> Function() task) => _last = _last.then((
    _,
  ) async {
    try {
      await task();
    } catch (e) {
      debugPrint('onboarding progress could not be stored: ${e.runtimeType}');
    }
  });
}
