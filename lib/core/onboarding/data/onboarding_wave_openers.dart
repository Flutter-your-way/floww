import 'dart:math';

import 'package:floww/config/constants/app_constants.dart';

class OnboardingWaveOpeners {
  OnboardingWaveOpeners({Random? random}) : _random = random ?? Random();

  static const String _nameId = 'name';
  static const int _memory = 4;
  static const double _openerChance = 0.75;

  static const Set<String> _gentleIds = {
    'dob',
    'parq_heart',
    'parq_chest_pain',
    'parq_dizzy',
    'parq_chronic',
    'parq_joint',
    'parq_supervised',
    'parq_surgery',
    'parq_pregnant',
    'parq_heart_type',
    'bp_controlled',
    'health_conditions',
    'cal_health',
    'cal_injuries',
    'yoga_injuries',
    'stress_level',
    'food_allergies',
  };

  static const List<String> _hype = [
    'Great, {name}.',
    'Got it, {name}.',
    'Good call, {name}.',
    'Perfect, {name}.',
    'Nice, {name}.',
    'Understood, {name}.',
    'That helps, {name}.',
    'Noted, {name}.',
    'Love that, {name}.',
    'Smart choice, {name}.',
    'Okay {name}, good to know.',
    'Thanks, {name}.',
    'Right, {name}.',
    'Excellent, {name}.',
  ];

  static const List<String> _hypeNameless = [
    'Great.',
    'Got it.',
    'Good call.',
    'Perfect.',
    'Nice.',
    'Understood.',
    'That helps.',
    'Noted.',
    'Love that.',
    'Smart choice.',
    'Okay, good to know.',
    'Thanks.',
    'Right.',
    'Excellent.',
  ];

  static const List<String> _gentle = [
    'Thank you, {name}.',
    'Got you, {name}.',
    'Understood, {name}.',
    'Thanks for sharing, {name}.',
  ];

  static const List<String> _gentleNameless = [
    'Thank you.',
    'Got you.',
    'Understood.',
    'Thanks for sharing.',
  ];

  static bool isSensitive(String questionId) => _gentleIds.contains(questionId);

  final Random _random;
  final List<String> _recent = [];

  Random get random => _random;

  String decorate(
    String line,
    String questionId,
    Map<String, dynamic> answers,
  ) {
    if (questionId == _nameId) return line;
    final gentle = _gentleIds.contains(questionId);
    if (!gentle && _random.nextDouble() > _openerChance) return line;

    final name = _firstNameOf(answers[_nameId]);
    final pool = switch ((gentle, name == null)) {
      (true, false) => _gentle,
      (true, true) => _gentleNameless,
      (false, false) => _hype,
      (false, true) => _hypeNameless,
    };
    final fresh = [
      for (final opener in pool)
        if (!_recent.contains(opener)) opener,
    ];
    final choices = fresh.isEmpty ? pool : fresh;
    final opener = choices[_random.nextInt(choices.length)];
    final decorated = '${opener.replaceAll('{name}', name ?? '')} $line';
    if (decorated.length > AppLimits.onboardingWaveLineChars) return line;
    _recent.add(opener);
    if (_recent.length > _memory) _recent.removeAt(0);
    return decorated;
  }

  static String? _firstNameOf(dynamic value) {
    if (value is! String) return null;
    final first = value.trim().split(' ').first;
    return first.isEmpty ? null : first;
  }
}
