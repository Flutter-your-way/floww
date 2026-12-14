import 'package:flutter/foundation.dart';

import 'package:floww/core/habits/data/habit_nudge_lines.dart';
import 'package:floww/core/habits/models/habit_nudge.dart';
import 'package:floww/core/habits/models/habits_view_data.dart';
import 'package:floww/core/habits/services/habit_nudge_service.dart';

class HabitNudgeController {
  HabitNudgeController(this._service, this._onChanged) {
    _loadDismissed();
  }

  final HabitNudgeService _service;
  final VoidCallback _onChanged;

  final Map<String, String> _messages = {};
  final Set<String> _requested = {};
  Set<String> _dismissed = {};
  List<HabitNudge> _nudges = const [];
  bool _isReady = false;
  bool _isDisposed = false;

  HabitNudge? get _lead =>
      _nudges.where((nudge) => !_dismissed.contains(nudge.key)).firstOrNull;

  HabitNudgeItem? get item {
    final lead = _lead;
    if (lead == null) return null;
    final message = _messages[lead.key];
    if (message == null) return null;
    return HabitNudgeItem(
      key: lead.key,
      label: HabitNudgeLines.label(lead),
      title: HabitNudgeLines.title(lead),
      message: message,
      isCelebration: lead.kind == HabitNudgeKind.milestone,
    );
  }

  void update(List<HabitNudge> nudges) {
    _nudges = nudges;
    _requestLead();
  }

  Future<void> dismiss() async {
    final lead = _lead;
    if (lead == null) return;
    _dismissed = {..._dismissed, lead.key};
    _requestLead();
    _notify();
    await _service.dismiss(lead.key);
  }

  void dispose() => _isDisposed = true;

  Future<void> _loadDismissed() async {
    final dismissed = await _service.dismissedKeys();
    if (_isDisposed) return;
    _dismissed = {..._dismissed, ...dismissed};
    _isReady = true;
    _requestLead();
    _notify();
  }

  void _requestLead() {
    final lead = _lead;
    if (!_isReady || lead == null || !_requested.add(lead.key)) return;
    _resolve(lead);
  }

  Future<void> _resolve(HabitNudge nudge) async {
    final draft = HabitNudgeLines.message(nudge);
    final message = await _service.personalise(nudge, draft: draft);
    if (_isDisposed) return;
    _messages[nudge.key] = message ?? draft;
    _notify();
  }

  void _notify() {
    if (!_isDisposed) _onChanged();
  }
}
