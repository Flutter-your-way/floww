import 'package:flutter/widgets.dart';

enum HomeBodyPin { sleep, hrv, calories, steps, recovery }

class HomeBodyPinData {
  const HomeBodyPinData({
    required this.pin,
    required this.icon,
    required this.value,
    required this.label,
  });

  final HomeBodyPin pin;
  final IconData icon;
  final String value;
  final String label;
}
