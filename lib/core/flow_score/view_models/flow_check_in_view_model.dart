import 'package:flutter/foundation.dart';

import 'package:floww/core/flow_score/models/flow_check_in.dart';

typedef FlowCheckInSaver = Future<void> Function(FlowCheckIn checkIn);

enum FlowCheckInItem { sleepHours, sleepQuality, energy, soreness, stress }

class FlowCheckInViewModel extends ChangeNotifier {
  FlowCheckInViewModel(
    this._saver, {
    required this.hasWearable,
    FlowCheckIn? initial,
  }) : _answers = {
         FlowCheckInItem.sleepHours: initial?.sleepHours,
         FlowCheckInItem.sleepQuality: initial?.sleepQuality,
         FlowCheckInItem.energy: initial?.energy,
         FlowCheckInItem.soreness: initial?.soreness,
         FlowCheckInItem.stress: initial?.stress,
       },
       _illness = initial?.illness ?? FlowIllness.none,
       _outside = initial?.outsideActivity;

  static const List<int> scale = [1, 2, 3, 4, 5];
  static const List<String> sleepHourLabels = [
    '<5h',
    '5–6',
    '6–7',
    '7–8',
    '8h+',
  ];

  final bool hasWearable;
  final FlowCheckInSaver _saver;
  final Map<FlowCheckInItem, int?> _answers;
  FlowIllness _illness;
  FlowOutsideActivity? _outside;
  bool _isSaving = false;
  String? _errorMessage;

  String get title => 'Morning check-in';

  String get subtitle => hasWearable
      ? 'Two taps. It can only lower today’s Body score, never raise it.'
      : '10 seconds. WAVE uses it as your Body score today.';

  List<FlowCheckInItem> get items => hasWearable
      ? const [FlowCheckInItem.energy, FlowCheckInItem.soreness]
      : FlowCheckInItem.values;

  bool get asksOutsideActivity => !hasWearable;

  FlowIllness get illness => _illness;

  FlowOutsideActivity? get outsideActivity => _outside;

  bool get isSaving => _isSaving;

  String? get errorMessage => _errorMessage;

  bool get canSave =>
      !_isSaving && items.every((item) => _answers[item] != null);

  int? answerOf(FlowCheckInItem item) => _answers[item];

  String labelOf(FlowCheckInItem item) => switch (item) {
    FlowCheckInItem.sleepHours => 'How long did you sleep?',
    FlowCheckInItem.sleepQuality => 'How well did you sleep?',
    FlowCheckInItem.energy => 'Energy right now',
    FlowCheckInItem.soreness => 'How fresh do your muscles feel?',
    FlowCheckInItem.stress => 'How calm do you feel?',
  };

  List<String>? tileLabelsOf(FlowCheckInItem item) =>
      item == FlowCheckInItem.sleepHours ? sleepHourLabels : null;

  String? lowLabelOf(FlowCheckInItem item) => switch (item) {
    FlowCheckInItem.sleepHours => null,
    FlowCheckInItem.sleepQuality => 'Poor',
    FlowCheckInItem.energy => 'Drained',
    FlowCheckInItem.soreness => 'Wrecked',
    FlowCheckInItem.stress => 'Stressed',
  };

  String? highLabelOf(FlowCheckInItem item) => switch (item) {
    FlowCheckInItem.sleepHours => null,
    FlowCheckInItem.sleepQuality => 'Great',
    FlowCheckInItem.energy => 'Full',
    FlowCheckInItem.soreness => 'Fresh',
    FlowCheckInItem.stress => 'Calm',
  };

  String illnessLabelOf(FlowIllness value) => switch (value) {
    FlowIllness.none => 'Feeling fine',
    FlowIllness.aboveNeck => 'Head cold',
    FlowIllness.belowNeck => 'Fever or aches',
  };

  String outsideLabelOf(FlowOutsideActivity value) => switch (value) {
    FlowOutsideActivity.none => 'Nothing yet',
    FlowOutsideActivity.some => 'A little',
    FlowOutsideActivity.fullSession => 'Full session',
  };

  void answer(FlowCheckInItem item, int value) {
    _answers[item] = value;
    _errorMessage = null;
    notifyListeners();
  }

  void setIllness(FlowIllness value) {
    _illness = value;
    notifyListeners();
  }

  void setOutsideActivity(FlowOutsideActivity value) {
    _outside = value;
    notifyListeners();
  }

  FlowCheckIn build(DateTime now) => FlowCheckIn(
    answeredAt: now,
    sleepHours: _answers[FlowCheckInItem.sleepHours],
    sleepQuality: _answers[FlowCheckInItem.sleepQuality],
    energy: _answers[FlowCheckInItem.energy],
    soreness: _answers[FlowCheckInItem.soreness],
    stress: _answers[FlowCheckInItem.stress],
    illness: _illness,
    outsideActivity: _outside,
  );

  Future<bool> save() async {
    if (!canSave) return false;
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _saver(build(DateTime.now()));
      return true;
    } catch (e) {
      debugPrint('check-in save failed: $e');
      _errorMessage = 'Could not save your check-in. Please try again.';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
