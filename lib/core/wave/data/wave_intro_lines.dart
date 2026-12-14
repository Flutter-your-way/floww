import 'dart:math' as math;

class WaveIntroLines {
  WaveIntroLines._();

  static const String _name = '{name}';

  static const List<String> named = [
    'Hey $_name, WAVE here. I have pulled your day together, have a look.',
    '$_name! Good to see you. Here is where today stands.',
    'Hey $_name. I went through your data, this is your day at a glance.',
    'Welcome back, $_name. Your score, workout and fuel for today are ready.',
  ];

  static const List<String> anonymous = [
    'Hey, WAVE here. I have pulled your day together, have a look.',
    'Good to see you. Here is where today stands.',
    'I went through your data, this is your day at a glance.',
  ];

  static String pick({String? name, math.Random? random}) {
    final rng = random ?? math.Random();
    if (name == null || name.isEmpty) {
      return anonymous[rng.nextInt(anonymous.length)];
    }
    return named[rng.nextInt(named.length)].replaceAll(_name, name);
  }
}
