import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_time_picker.dart';

enum FlowwTimeSegment { hour, minute }

class FlowwTimePickerController extends ChangeNotifier {
  FlowwTimePickerController(TimeOfDay initial)
    : _hour = initial.hour,
      _minute = initial.minute;

  static const int _hoursOnDial = 12;
  static const int _minutesOnDial = 60;
  static const double _turn = math.pi * 2;

  int _hour;
  int _minute;
  FlowwTimeSegment _segment = FlowwTimeSegment.hour;

  int get hour => _hour;
  int get minute => _minute;
  FlowwTimeSegment get segment => _segment;
  bool get isMinute => _segment == FlowwTimeSegment.minute;
  bool get isPm => _hour >= _hoursOnDial;
  int get hour12 =>
      _hour % _hoursOnDial == 0 ? _hoursOnDial : _hour % _hoursOnDial;
  TimeOfDay get value => TimeOfDay(hour: _hour, minute: _minute);

  String get hourText => '$hour12';
  String get minuteText => _minute.toString().padLeft(2, '0');

  String get partOfDay {
    if (_hour >= AppTimePicker.nightFrom ||
        _hour < AppTimePicker.earlyMorningFrom) {
      return 'Night';
    }
    if (_hour >= AppTimePicker.eveningFrom) return 'Evening';
    if (_hour >= AppTimePicker.afternoonFrom) return 'Afternoon';
    if (_hour >= AppTimePicker.morningFrom) return 'Morning';
    return 'Early morning';
  }

  double get targetAngle => isMinute
      ? _minute / _minutesOnDial * _turn
      : (hour12 % _hoursOnDial) / _hoursOnDial * _turn;

  void selectSegment(FlowwTimeSegment segment) {
    if (_segment == segment) return;
    _segment = segment;
    notifyListeners();
  }

  void setPm(bool pm) {
    if (pm == isPm) return;
    _hour = (_hour + _hoursOnDial) % (_hoursOnDial * 2);
    notifyListeners();
  }

  bool setFromAngle(double angle) {
    final turn = ((angle % _turn) + _turn) % _turn;
    if (isMinute) {
      final next = (turn / _turn * _minutesOnDial).round() % _minutesOnDial;
      if (next == _minute) return false;
      _minute = next;
    } else {
      final step = (turn / _turn * _hoursOnDial).round() % _hoursOnDial;
      final next = step + (isPm ? _hoursOnDial : 0);
      if (next == _hour) return false;
      _hour = next;
    }
    notifyListeners();
    return true;
  }
}
