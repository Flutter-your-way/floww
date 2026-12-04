import '../models/onboarding_models.dart';

class OnboardingWaveLines {
  OnboardingWaveLines._();

  static const String _none = 'None';
  static const List<String> _weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static String? lineFor(
    OnboardingQuestion answered,
    Map<String, dynamic> answers,
  ) {
    final id = answered.id;
    final value = answers[id];
    if (value == null) return null;
    if (value is List && value.isEmpty) return null;
    if (value is String && value.trim().isEmpty) return null;

    final named = _scripted[id];
    if (named != null) return named(value, answers);
    if (id.endsWith('_days')) return _daysLine(value);
    if (answered.inputType == InputType.inlineSlider && value is num) {
      return _testLine(answered, value);
    }
    final pick = _byOption[id]?[value];
    return pick;
  }

  static final Map<String, String? Function(dynamic, Map<String, dynamic>)>
  _scripted = {
    'name': (value, _) => _pick([
      "${_first(value)}! That's a main-character name if I've ever heard one.",
      "${_first(value)}. Okay, I'm already hyped. Nice to meet you.",
      'Locked in, ${_first(value)}. Future you is going to thank present you for this.',
    ], value),
    'dob': (value, _) => value is DateTime ? _ageLine(value) : null,
    'height': (value, _) =>
        '${_n(value)} cm of pure potential. Every rep is getting tuned to your frame.',
    'weight': (value, _) => _pick([
      "${_n(value)} kg, locked in. That's the 'before'. We're here to write the 'after'.",
      '${_n(value)} kg. Just a starting line, and starting lines never judge.',
    ], value),
    'target_weight': _targetLine,
    'sleep_time': _sleepLine,
    'wake_time': _sleepLine,
    'health_conditions': (value, _) => _careLine(
      value,
      clear: 'Clean bill of health. Time to put that engine to work.',
      noted:
          "Thanks for telling me. I'll keep that in mind with every session I build.",
    ),
    'food_allergies': (value, _) => _careLine(
      value,
      clear: 'No allergies? Your menu just got huge.',
      noted:
          '${_join(value)}, crossed off. Nothing sneaks onto your plate on my watch.',
    ),
    'dietary_restrictions': (value, _) => _careLine(
      value,
      clear: "No restrictions, maximum options. Let's eat.",
      noted: '${_join(value)}, noted. Every meal I suggest will respect that.',
    ),
    'training_type': (value, _) => _trainingLine(value),
    'gym_goals': (value, _) => _gymGoalsLine(value),
    'gym_muscle_groups': (value, _) => _list(value).contains('Legs')
        ? '${_join(value)}? And you picked legs. Respect, most people run from them.'
        : '${_join(value)}, priority unlocked. Those are getting extra love.',
    'cal_health': (value, _) => _careLine(
      value,
      clear: "All clear. Let's get you hanging, pushing and flying.",
      noted:
          "Thank you for being upfront. Get a doctor to clear you first, and I'll keep it safe.",
    ),
    'cal_injuries': (value, _) => _injuryLine(value),
    'yoga_injuries': (value, _) => _injuryLine(value),
    'cal_bodyweight': (value, _) =>
        '${_n(value)} kg of resistance. Your body is the whole gym now.',
    'cal_equipment': (value, _) => _list(value).contains('Rings')
        ? "Rings? Ohh, you're serious. I love it."
        : "${_join(value)}. That's a proper setup, let's put it to work.",
    'cal_skills': (value, _) => _careLine(
      value,
      clear: 'No skills yet? Perfect. You get to unlock every single one.',
      noted: 'You can hold a ${_join(value)}? Okay, show-off. I love it.',
    ),
    'cal_primary_skill': (value, _) =>
        "$value as your main quest. Let's make it happen.",
    'cal_secondary_skill': (value, _) => value == _none
        ? 'One skill, full focus. Laser mode.'
        : '$value as a side quest. Love a multitasker.',
    'yoga_equipment': (value, _) =>
        '${_join(value)}. Your mat corner is looking elite.',
    'steps_target': (value, _) => _stepsLine(value),
    'sleep_target': (value, _) => _sleepTargetLine(value),
    'water_target': (value, _) => value is num && value >= 4
        ? "${_n(value)} liters? You're basically a houseplant now. A thriving one."
        : '${_n(value)} liters a day. Hydration station, fully open.',
    'miss_workouts': (value, _) => _list(value).contains('Low Motivation')
        ? "Low motivation? That's literally my job. Leave it with me."
        : "${_join(value)}? Totally human. I'll plan around it.",
  };

  static const Map<String, Map<String, String>> _byOption = {
    'biological_sex': {
      'Male': 'Got it. Your baselines just got way more precise.',
      'Female': 'Got it. Your baselines just got way more precise.',
    },
    'unit_system': {
      'Metric': 'Metric it is. Clean numbers, zero mental math.',
      'Imperial': 'Pounds and inches, classic. I speak fluent freedom units.',
    },
    'primary_goal': {
      'Lose Fat':
          "Fat loss mode: on. We're doing this the smart way. No starving, no misery.",
      'Gain Muscle':
          'Gain muscle? Say less. Your t-shirts are about to feel very, very small.',
      'Recomposition':
          "Lose fat AND build muscle? Greedy. I love it. Let's do both.",
      'Lifestyle':
          'Feeling good every single day? Honestly the most underrated goal there is.',
      'Maintain': "Keep what you've built and level up the rest. Respect.",
    },
    'weighing_scale': {
      'Yes': "A scale at home? Perfect. We'll track every win.",
      'No':
          "No scale? No stress. We'll track the wins you can see in the mirror.",
    },
    'activity_level': {
      'Sedentary':
          "Desk life, huh? Don't worry, we're about to make your chair jealous.",
      'Lightly Active':
          "A little movement already? Great, we've a foundation to stack on.",
      'Active': 'Already moving a lot? You came here to level up. I see you.',
      'Very Active': 'Very active?! You might be faster than my servers.',
    },
    'preferred_diet': {
      'Flexible':
          'Flexible eater? Nothing is off the table, it just gets portioned right.',
      'Vegetarian':
          'Veggie power. Plenty of protein in plants, and I know where to find it.',
      'Vegan': 'Fully plant-powered. Gorillas are vegan, just saying.',
      'Eggetarian':
          'Eggs in, meat out. Honestly, eggs are a protein cheat code.',
      'Non-Vegetarian':
          "Everything's on the menu. Chicken is about to become your best friend.",
    },
    'motivation': {
      'Looking Better':
          'Looking better? The mirror is about to become your biggest hype man.',
      'Building Strength':
          'Strength it is. Heavy things are about to get very nervous.',
      'Better Health':
          "Health first. That's the goal that makes every other goal possible.",
      'Sports Performance':
          'Athlete mode. Your opponents should probably start worrying now.',
      'Mental Wellbeing':
          "Head first, body second. Honestly, that's the smartest order.",
    },
    'create_plan': {
      'Yes': 'Yes! Clearing my schedule. Building you something special.',
      "I'll do it later": "No pressure. I'll be right here when you're ready.",
    },
    'gym_experience': {
      'Beginner': 'Fresh start, perfect. No ego lifting, just gains.',
      'Intermediate':
          'Intermediate? Time to smash that plateau into tiny pieces.',
      'Advanced': 'Advanced? Okay, okay. The plates are scared already.',
    },
    'gym_duration': {
      '30 min': '30 minutes, zero wasted seconds. Short and savage.',
      '45 min': '45 minutes, the sweet spot. In, done, glowing.',
      '60 min': 'A full hour. Plenty of time to really get after it.',
      '90 min': "90 minutes? You're not here to play around.",
      '120 min': "Two hours?! Elite volume. I'll make every minute count.",
    },
    'gym_equipment': {
      'Full Gym': "Full gym access? Every toy in the toybox. Let's play.",
      'Basic Gym': 'The basics are all you need. Legends were built on less.',
      'Home Gym': 'Home gym. No commute, no queue for the bench. Unbeatable.',
    },
    'gym_split': {
      'Recommended': "Leaving it to me? Bold. I won't let you down.",
      'Push Pull Legs': 'Push, pull, legs. A classic for a reason.',
      'Upper Lower': 'Upper and lower, balanced and brutal. Good taste.',
      'Full Body': 'Full body every session. Efficient and dangerous.',
      'Bro Split': 'Bro split! Chest day Monday is basically the law.',
    },
    'gym_plan_length': {
      '1 month': '30 days to build the habit. Then we raise the bar.',
      '3 months':
          "90 days. Long enough for people to start asking what you're doing.",
    },
    'cal_workout_time': _workoutTimes,
    'yoga_workout_time': _workoutTimes,
    'yoga_experience': {
      'Beginner':
          'New to the mat? Best time to start was yesterday. Second best is right now.',
      'Intermediate': "Already flowing? Let's take it deeper.",
      'Advanced': "Advanced yogi. I'm going to have to keep up with you.",
    },
    'yoga_style': {
      'Hatha': 'Hatha, slow and solid. Patience is a superpower.',
      'Vinyasa': 'Vinyasa, flowing like water. Very smooth choice.',
      'Ashtanga': 'Ashtanga? Discipline unlocked. Respect.',
      'Yin': 'Yin. Deep stretches, deeper calm. Your body says thanks.',
      'Power': 'Power yoga. Sweaty, strong and slightly unfair.',
    },
    'yoga_goal': {
      'Flexibility': "Flexibility. Toes, we're coming for you.",
      'Mobility': 'Mobility. Your joints are about to feel brand new.',
      'Stress Relief': 'Stress relief. Inhale calm, exhale the group chats.',
      'Balance': 'Balance. Soon you will stand on one leg just for fun.',
      'Strength': "Yoga for strength? People underestimate it. We don't.",
    },
    'yoga_meditation': {
      'Yes': 'Meditation in. Your mind gets a workout too.',
      'No': 'No meditation, all movement. Got it.',
    },
    'yoga_flexibility': {
      'Low':
          'Barely touching your knees? Perfect. Your progress is going to be dramatic.',
      'Moderate': "Halfway to the floor. We'll close that gap.",
      'High': "Palms flat?! You're basically made of rubber.",
    },
    'yoga_duration': {
      '15 min': '15 minutes. Tiny habit, giant results.',
      '30 min': '30 minutes, your daily dose of calm.',
      '45 min': '45 minutes. Deep work for the body.',
      '60 min': 'A full hour on the mat. Pure ritual.',
    },
    'referral': {
      'Instagram': 'Instagram sent you? Finally, a good use of scrolling.',
      'TikTok': 'From TikTok to real life. Best plot twist ever.',
      'YouTube': 'YouTube sent you? The algorithm finally got one right.',
      'Friend': 'A friend sent you? Remind me to thank them.',
      'App Store': 'Found me all by yourself? Great taste.',
      'Google': 'You Googled your way here. Detective work, love it.',
      'Other': "However you found me, I'm really glad you did.",
    },
    'morning_energy': {
      'Very Low': "Snooze-button warrior? We're going to fix those mornings.",
      'Low': 'Groggy mornings? Sleep and timing fix more than you think.',
      'Average': "Average mornings. We're aiming for great ones.",
      'High': 'Up and ready? Morning person detected.',
      'Very High': 'Bursting with energy at sunrise? Teach me your ways.',
    },
    'recovery_speed': {
      'Very Slow': 'Sore for days? Then I build in more recovery. Zero shame.',
      'Slow': 'Slow recovery, noted. More rest, smarter volume.',
      'Average': 'Normal recovery. We push, we rest, we repeat.',
      'Fast': 'Fast recovery? Then we can train a little harder.',
      'Very Fast': 'Ready the next day? Your body is a machine.',
    },
    'stress_level': {
      'Very Low': "Very low stress? I'm a little jealous, honestly.",
      'Low': 'Low stress. Perfect conditions for growth.',
      'Moderate': 'Normal life pressure. Training will help burn it off.',
      'High':
          "A lot on your plate. I'll make your sessions a break, not another chore.",
      'Very High':
          'That sounds like a lot. Training here will be your break from it, never more pressure.',
    },
    'sleep_quality': {
      'Poor': "Rough nights? We're going to work on that together.",
      'Fair': "Restless sleep. Let's turn it into deep sleep.",
      'Good': "Solid sleep. That's a recovery superpower.",
      'Excellent':
          "Excellent sleep?! You're already winning the hardest habit.",
    },
    'training_behaviour': {
      'Push Through':
          "Push through every time? Warrior. I'll tell you when to back off.",
      'Reduce Intensity':
          'Show up and take it easy. Honestly the smartest move there is.',
      'Skip Workout':
          "Rest days are allowed. I'll give you an easier option for those days.",
    },
    'wave_communication': {
      'Motivating':
          "HYPE MODE ACTIVATED. You're not ready for how hard I'm going to cheer.",
      'Data Driven': 'Numbers only. Charts, trends, zero fluff.',
      'Supportive': 'Gentle and always in your corner. Always.',
      'Minimal': 'Minimal. Got it.',
    },
    'push_intensity': {
      'Gentle': 'Gentle it is. Small steps, every single day.',
      'Balanced': 'Push hard, respect the limits. Best combo there is.',
      'Push Me': 'You asked for it. No excuses accepted from now on.',
    },
  };

  static const Map<String, String> _workoutTimes = {
    'Morning':
        "Morning sessions? You're done before most people find their slippers.",
    'Afternoon': 'Afternoon sessions. Peak body temperature, peak strength.',
    'Evening': 'Evening sessions. Best way to burn off the day.',
    'Flexible': "Flexible? I'll fit sessions wherever life leaves a gap.",
  };

  static String? _ageLine(DateTime dob) {
    final age = DateTime.now().year - dob.year;
    if (age < 20) {
      return "Under 20 and already here? You're speedrunning this whole fitness thing.";
    }
    if (age < 30) {
      return "Your twenties are the perfect time to build an engine. Let's build a V8.";
    }
    if (age < 40) {
      return "Thirties are where the real glow-up happens. Ask anyone who's done it.";
    }
    if (age < 50) {
      return 'Starting in your forties is the most powerful move on the board.';
    }
    return "Age is a number. Consistency is the cheat code, and we've plenty of it.";
  }

  static String? _targetLine(dynamic value, Map<String, dynamic> answers) {
    final weight = answers['weight'];
    if (value is! num || weight is! num) return null;
    final diff = (value - weight).round();
    if (diff < 0) {
      return '${-diff} kg down. I can already see the victory lap.';
    }
    if (diff > 0) return '$diff kg up. Time to eat like you mean it.';
    return 'Same weight, totally different body. Recomp energy.';
  }

  static String? _sleepLine(dynamic _, Map<String, dynamic> answers) {
    final sleep = answers['sleep_time'];
    final wake = answers['wake_time'];
    if (sleep is! DateTime || wake is! DateTime) {
      if (wake is DateTime && wake.hour < 6) {
        return "Up before 6? You're basically a superhero.";
      }
      if (sleep is DateTime && sleep.hour >= 1 && sleep.hour < 5) {
        return "Past 1 AM? Night owl confirmed. We'll make it work.";
      }
      return sleep is DateTime
          ? 'Bedtime locked. Now, when does the alarm ruin everything?'
          : 'Alarm noted. Now tell me when you actually hit the pillow.';
    }
    final minutes =
        (wake.hour * 60 + wake.minute - sleep.hour * 60 - sleep.minute) %
        Duration.minutesPerDay;
    final hours = _n(minutes / 60);
    if (minutes < 6 * 60) {
      return '$hours hours? We need to talk. Sleep is the most legal performance boost there is.';
    }
    if (minutes < 7 * 60) {
      return '$hours hours. Not bad, but your muscles are quietly asking for more.';
    }
    if (minutes <= 9 * 60) {
      return '$hours hours of sleep? Your recovery is about to be elite.';
    }
    return '$hours hours! Hibernating bear energy. Your body will thank you.';
  }

  static String? _trainingLine(dynamic value) {
    final types = _list(value);
    if (types.isEmpty) return null;
    if (types.length > 1) {
      return '${types.first} as the main plan, plus ${_join(types.skip(1).toList())}. Hybrid athlete unlocked.';
    }
    return switch (types.first) {
      'Gym' => "Gym it is. Iron doesn't lie, and neither do I.",
      'Calisthenics' => "Calisthenics? You're about to become your own gym.",
      'Yoga' => 'Yoga. Strong, bendy and calm. The triple threat.',
      _ => null,
    };
  }

  static String? _gymGoalsLine(dynamic value) {
    final goals = _list(value);
    if (goals.isEmpty) return null;
    if (goals.length > 1) {
      return "${_join(goals)}? Ambitious. That's exactly what I'm built for.";
    }
    return switch (goals.first) {
      'Strength' =>
        "Strength. We're chasing numbers that make the gym go quiet.",
      'Muscle Growth' => 'Muscle growth. Doorframes, watch out.',
      'Fat Loss' => 'Fat loss with weights? The smartest way to do it.',
      'Endurance' => 'Endurance. Long sets, big lungs, zero quitting.',
      _ => null,
    };
  }

  static String? _daysLine(dynamic value) {
    final days = [
      for (final day in _weekdays)
        if (_list(value).contains(day)) day,
    ];
    if (days.isEmpty) return null;
    final count = days.length;
    if (count == 1) {
      return "One day a week is still one more than zero. We'll make it count.";
    }
    if (count <= 3) {
      final short = days.map((day) => day.substring(0, 3)).join(', ');
      return _hasRestBetween(days)
          ? "$short with rest days built in? You're already training smarter than most."
          : "$short. Back to back, love the energy. I'll handle the recovery.";
    }
    if (count <= 5) {
      return "$count days a week? Okay, beast mode. I'll make sure you recover.";
    }
    return "$count days?! Love the fire. I'll guard your recovery like a hawk.";
  }

  static bool _hasRestBetween(List<String> days) {
    final indexes = [for (final day in days) _weekdays.indexOf(day)];
    for (var i = 1; i < indexes.length; i++) {
      if (indexes[i] - indexes[i - 1] == 1) return false;
    }
    return true;
  }

  static String _testLine(OnboardingQuestion test, num value) {
    if (value <= 0) {
      return 'Zero is a starting line, not a verdict. We build from here.';
    }
    final unit = test.suffixText == null ? '' : ' ${test.suffixText}';
    return _pick([
      '${_n(value)}$unit on ${test.title}? Clean reps only, and I believe you.',
      '${_n(value)}$unit of ${test.title}. Noted with a gold star.',
      '${test.title}: ${_n(value)}$unit. Your future self is taking notes.',
    ], '${test.id}$value');
  }

  static String? _injuryLine(dynamic value) => _careLine(
    value,
    clear: "No pain anywhere? Let's keep it that way with clean form.",
    noted:
        "Got it. I'll go easy on your ${_join(value).toLowerCase()} and pick moves that respect it.",
  );

  static String? _stepsLine(dynamic value) {
    if (value is! num) return null;
    final steps = _thousands(value.round());
    if (value < 5000) {
      return '$steps steps a day, a gentle start. We grow from here.';
    }
    if (value < 10000) {
      return '$steps steps. Your shoes are about to work overtime.';
    }
    return '$steps steps?! Your shoes just filed a complaint.';
  }

  static String? _sleepTargetLine(dynamic value) {
    if (value is! num) return null;
    if (value < 7) {
      return "${_n(value)} hours a night? I'll guard every minute of it.";
    }
    if (value <= 9) {
      return '${_n(value)} hours a night. Recovery is going to love you.';
    }
    return '${_n(value)} hours a night. Sleeping beauty mode. No notes.';
  }

  static String? _careLine(
    dynamic value, {
    required String clear,
    required String noted,
  }) {
    final items = _list(value);
    if (items.isEmpty) return null;
    return items.length == 1 && items.first == _none ? clear : noted;
  }

  static List<String> _list(dynamic value) => switch (value) {
    List() => [for (final item in value) item.toString()],
    String() => [value],
    _ => const [],
  };

  static String _join(dynamic value) {
    final items = _list(value);
    if (items.length <= 1) return items.join();
    return '${items.sublist(0, items.length - 1).join(', ')} and ${items.last}';
  }

  static String _first(dynamic value) =>
      value.toString().trim().split(' ').first;

  static String _n(dynamic value) {
    if (value is! num) return value.toString();
    final rounded = (value * 10).round() / 10;
    return rounded == rounded.roundToDouble()
        ? rounded.toInt().toString()
        : rounded.toString();
  }

  static String _thousands(int value) {
    final digits = value.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  static String _pick(List<String> pool, Object seed) =>
      pool[seed.toString().hashCode.abs() % pool.length];
}
