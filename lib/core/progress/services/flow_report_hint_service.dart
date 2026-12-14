import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FlowReportHintService {
  const FlowReportHintService();

  static const String _swipeHintKey = 'flow_report_swipe_hint_seen';

  Future<bool> hasSeenSwipeHint() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_swipeHintKey) ?? false;
    } catch (error) {
      debugPrint('Swipe hint state unavailable: $error');
      return true;
    }
  }

  Future<void> markSwipeHintSeen() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_swipeHintKey, true);
    } catch (error) {
      debugPrint('Swipe hint state not saved: $error');
    }
  }
}
