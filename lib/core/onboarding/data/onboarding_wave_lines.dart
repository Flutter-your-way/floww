import 'dart:math';

import 'package:floww/config/utils/formatters/measurement_converter.dart';

import 'package:floww/core/safety/models/health_screening.dart';
import 'package:floww/core/safety/services/age_policy.dart';

import '../models/onboarding_models.dart';
import '../services/onboarding_rules.dart';
import 'onboarding_data.dart';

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

  static const Set<String> scriptedOnlyIds = {
    'dob',
    ...HealthScreening.partAIds,
    HealthScreening.heartTypeId,
    HealthScreening.bloodPressureId,
    HealthScreening.conditionsId,
    HealthScreening.calisthenicsRisksId,
    'injuries',
    'injury_pain',
    'eating_now',
    'health_access',
  };

  static const Set<String> silentIds = {'biological_sex', 'height', 'weight'};
  static const Set<String> _bodyWeightIds = {
    'weight',
    OnboardingData.targetWeightId,
    'cal_bodyweight',
  };
  static const String _waterId = 'water_target';
  static const String _imperial = 'Imperial';
  static const double _flOzPerLiter = 33.814;
  static const Set<String> _legSports = {
    'Football',
    'Padel',
    'Tennis',
    'Badminton',
    'Basketball',
    'Running',
    'Cycling',
  };

  static const String _calCountsId = 'cal_counts';
  static const Set<String> wholeScreenIds = {
    OnboardingData.gymLiftsGroupId,
    _calCountsId,
  };

  static bool readsWholeScreen(OnboardingQuestion page) =>
      wholeScreenIds.contains(page.id) && page.subQuestions != null;

  static bool isScriptedOnly(String questionId) =>
      scriptedOnlyIds.contains(questionId) || questionId.startsWith('pain_');

  static String? answerText(
    OnboardingQuestion answered,
    Map<String, dynamic> answers,
  ) {
    if (readsWholeScreen(answered)) return _screenText(answered, answers);
    final value = answers[answered.id];
    return switch (value) {
      null => null,
      List() when value.isEmpty => null,
      List() => _join(value),
      DateTime() when answered.inputType == InputType.datePicker =>
        'born in ${value.year}',
      DateTime() =>
        '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}',
      num() when _bodyWeightIds.contains(answered.id) => _weightText(
        value,
        answers,
      ),
      num() when answered.id == _waterId => _waterText(value, answers),
      num() =>
        '${_n(value)}${answered.suffixText == null ? '' : ' ${answered.suffixText}'}',
      _ => value.toString().trim().isEmpty ? null : value.toString().trim(),
    };
  }

  static String? lineFor(
    OnboardingQuestion answered,
    Map<String, dynamic> answers,
  ) {
    final id = answered.id;
    if (readsWholeScreen(answered)) return _screenLine(answered, answers);
    if (silentIds.contains(id)) return null;
    final value = answers[id];
    if (value == null) return null;
    if (value is List && value.isEmpty) return null;
    if (value is String && value.trim().isEmpty) return null;

    final named = _scripted[id];
    if (named != null) return named(value, answers);
    if (id.startsWith('cal_hold_') && value is String) {
      return value == "Can't"
          ? "No problem. We'll build toward it, step by step."
          : '$value, noted. Day 1 tests the right holds for you.';
    }
    if (value == OnboardingQuestion.unsureAnswer) {
      return "That's fine. Your day-1 session tests it properly.";
    }
    if (id.startsWith('pain_') && value is num) {
      return value >= 5
          ? "${_n(value)}/10. I'll keep that area fully off-limits for now."
          : "${_n(value)}/10, noted. I'll protect it and train the rest.";
    }
    if (id.endsWith('_days')) return _daysLine(value);
    if (OnboardingData.liftIds.containsKey(id) && value is num) {
      return value <= 0
          ? "No recent ${answered.title.toLowerCase()}, that's fine. Day 1 covers it."
          : "${_n(value)} kg on the ${answered.title.toLowerCase()}. Your warm-ups start there.";
    }
    if (answered.inputType == InputType.inlineSlider && value is num) {
      return _testLine(answered, value);
    }
    final base = _byOption[id]?[value];
    if (base == null) return null;
    return _pick([base, ...?_alternates[id]?[value]]);
  }

  static final Map<String, String? Function(dynamic, Map<String, dynamic>)>
  _scripted = {
    'name': (value, _) => _pick([
      "Great to meet you, ${_first(value)}. Let's build your plan.",
      "${_first(value)}, welcome to Floww. I'm with you all the way.",
      'Nice to meet you, ${_first(value)}. Your plan starts here.',
      "Welcome, ${_first(value)}. Let's make every session count.",
      "Good to have you, ${_first(value)}. Let's get started.",
    ]),
    'dob': (value, _) => value is DateTime ? _ageLine(value) : null,
    for (final id in HealthScreening.partAIds)
      id: (value, _) => value == HealthScreening.yes
          ? "Thanks for telling me. I'll build your plan safely around it."
          : null,
    HealthScreening.heartTypeId: (value, _) =>
        value == HealthScreening.bloodPressureOption
        ? 'Thanks. One more question about it, then we move on.'
        : "Get a doctor's go-ahead first. Walks and mobility are fine.",
    HealthScreening.bloodPressureId: (value, _) =>
        value == HealthScreening.controlledOption
        ? "Good. I'll keep every set steady and controlled."
        : "Let's get a doctor's go-ahead first. Walks are fine.",
    'height': (value, answers) =>
        "${_heightText(value, answers)}, noted. I'll scale to your frame.",
    'weight': (value, answers) => _pick([
      "${_weightText(value, answers)}, noted. We'll track the trend from here.",
      '${_weightText(value, answers)}. A clear starting point for your targets.',
    ]),
    'target_weight': _targetLine,
    'why_start': (value, _) => _pick([
      "I'll hold on to that for the hard days.",
      "That's your why. I'll bring it back when a session feels heavy.",
      "Noted, word for word. It's what we're building toward.",
    ]),
    'health_access': (value, _) => value == 'Allow'
        ? "Thanks. I'll fill in what I can, and you just confirm."
        : "No problem. I'll ask instead, and you can connect it later.",
    'recent_training': (value, _) => switch (value) {
      '0 days' => _pick([
        'A fresh start. Week 1 stays light, so your body can catch up.',
        "Zero is a fine place to begin. I'll ease you in gently.",
        "We'll start a level lower and build fast from there.",
      ]),
      '1–4 days' => _pick([
        'Some recent training. Week 1 runs a little lighter to build back in.',
        "A few sessions in. I'll keep week 1 a little lighter.",
        'Good, there is something to build on. Easy first week.',
      ]),
      _ => _pick([
        "You're already moving regularly. We can start at full volume.",
        'Consistent lately. That makes week 1 a lot more productive.',
        "Training rhythm is there. I'll match it from day one.",
      ]),
    },
    'sport': (value, _) => value == 'No' ? null : _sportLine(value),
    'secondary_type': (value, _) => value == _none
        ? null
        : _pick([
            "$value once a week, 20 to 30 minutes, for technique.",
            "A weekly $value session. Short and focused.",
            "I'll add one $value session a week without stealing recovery.",
          ]),
    'training_history': (value, _) => switch (value) {
      'Not yet' || 'Under 2 months' => _pick([
        "We'll lay the foundations. That's where progress starts.",
        'Early days. Clean technique first, then load.',
        'A new lifter. The first months bring the quickest gains.',
      ]),
      '3+ years' => _pick([
        'Years in. Day 1 confirms where you are, then we push.',
        'A seasoned trainee. Day 1 shows where to start.',
        "That's real experience. I'll test before I trust the numbers.",
      ]),
      _ => _pick([
        "Solid training history. Day 1 confirms your level.",
        'A good base. Your placement session will fine-tune the start.',
        "Enough experience to progress well. Let's confirm it on day 1.",
      ]),
    },
    OnboardingData.gymPushupsId: (value, answers) => value is num
        ? _pushupLine(value, answers)
        : "No problem. Your history sets the level, and day 1 confirms it.",
    OnboardingData.liftRepsId: (value, answers) => _hasLift(answers)
        ? _pick([
            "${_n(value)}-rep sets, noted. That sets your day-1 warm-ups.",
            "Sets of ${_n(value)}, noted. I'll build your warm-ups from it.",
          ])
        : "No lifts entered, and that's fine. Day 1 finds your numbers.",
    'session_length': (value, _) => _pick([
      "$value per session. I'll fit every day into that.",
      "$value it is. If a day runs long, I'll trim the right parts.",
      "I'll keep sessions to $value, warm-up included.",
    ]),
    'injuries': (value, _) => _list(value).contains(_none)
        ? "No pain anywhere. We'll keep it that way with good form."
        : "Noted. I'll protect your ${_join(value).toLowerCase()}.",
    'injury_pain': (value, _) =>
        'Thanks. Anything at 5 or more stays off-limits for now.',
    'eating_now': (value, _) => value == 'I often skip meals or eat very little'
        ? 'We start at maintenance for 2 weeks. Fuel comes first.'
        : "Thanks. That's where your Fuel score starts.",
    'sleep_time': _sleepLine,
    'wake_time': _sleepLine,
    'preferred_diet': (value, _) => _dietLine(value),
    HealthScreening.conditionsId: (value, _) => _careLine(
      value,
      clear: 'Good to hear. That gives us room to train with confidence.',
      noted: "Thank you. I'll keep it moderate until a doctor clears you.",
    ),
    'food_allergies': (value, _) => _careLine(
      value,
      clear: 'No allergies, so your meal options stay wide open.',
      noted: '${_join(value)}, noted. Never in a meal I suggest.',
    ),
    'dietary_restrictions': (value, _) => _careLine(
      value,
      clear: 'No restrictions. That gives us plenty of flexibility with meals.',
      noted: '${_join(value)}, noted. Every meal I suggest will respect that.',
    ),
    'training_type': (value, _) => _trainingLine(value),
    'gym_goals': (value, _) => _gymGoalsLine(value),
    'gym_muscle_groups': (value, _) => _list(value).contains('Legs')
        ? '${_join(value)}, legs included. Good call.'
        : '${_join(value)}. Those get extra focus.',
    HealthScreening.calisthenicsRisksId: (value, _) => _careLine(
      value,
      clear: "All clear. Let's build your pushing, pulling and holds.",
      noted: "Thank you. I'll lock inverted and neck-loaded skills.",
    ),
    'cal_injuries': (value, _) => _injuryLine(value),
    'yoga_injuries': (value, _) => _injuryLine(value),
    'cal_bodyweight': (value, answers) =>
        "${_weightText(value, answers)}. I'll scale every progression to you.",
    'cal_equipment': (value, _) => _list(value).contains('Rings')
        ? "Rings open up a lot of options. I'll make good use of them."
        : "${_join(value)}. That's a solid setup, and I'll plan around it.",
    'cal_skills': (value, _) => _careLine(
      value,
      clear: 'Starting from scratch is fine. Step by step.',
      noted: "${_join(value)} already? That's a strong base to build on.",
    ),
    'cal_primary_skill': (value, _) =>
        "$value as your main skill. I'll build around it.",
    'cal_secondary_skill': (value, _) => value == _none
        ? 'One skill with full focus. That usually means faster progress.'
        : "$value as your second skill. I'll balance both.",
    'yoga_equipment': (value, _) =>
        "${_join(value)}. I'll pick poses that make the most of it.",
    'steps_target': (value, _) => _stepsLine(value),
    'sleep_target': (value, _) => _sleepTargetLine(value),
    'water_target': (value, answers) => value is num && value >= 4
        ? "${_waterText(value, answers)} a day. Ambitious, I'll help you spread it."
        : "${_waterText(value, answers)} a day. I'll help make it automatic.",
    'miss_workouts': (value, _) => _list(value).contains('Low Motivation')
        ? 'Low motivation is common. Consistency is my job.'
        : "${_join(value)}, understood. I'll plan around it.",
  };

  static const Map<String, Map<String, String>> _byOption = {
    'biological_sex': {
      'Male': 'Thanks. That helps me set more accurate baselines for you.',
      'Female': 'Thanks. That helps me set more accurate baselines for you.',
      'Intersex / Other':
          "Thanks for sharing. I'll start balanced and tune it.",
      'Prefer not to say':
          "No problem. I'll start balanced and adjust as we go.",
    },
    'unit_system': {
      'Metric':
          "Metric it is. I'll show everything in kilograms and centimeters.",
      'Imperial': "Imperial it is. I'll show everything in pounds and inches.",
    },
    'primary_goal': {
      'Lose Fat': 'Fat loss it is. Sustainable, with good food and training.',
      'Gain Muscle':
          'Building muscle. Progressive training and enough protein.',
      'Recomposition': "Losing fat while building muscle. I'll pace it well.",
      'Lifestyle': 'Feeling good every day. Consistency is our focus.',
      'Maintain': "Maintaining what you've built. Balanced and steady.",
    },
    'weighing_scale': {
      'Yes': 'Good. Regular weigh-ins help me read your progress.',
      'No': "No problem. We'll track performance and how you feel.",
    },
    'activity_level': {
      'Sedentary': "Thanks for being honest. We'll build momentum.",
      'Lightly Active': 'Some movement already. A good base to build on.',
      'Active': "You're already active, so we can focus on real progression.",
      'Very Active':
          "Very active. I'll make sure recovery keeps up with your output.",
    },
    'preferred_diet': {
      'Flexible': "Flexible eating. Nothing's off limits, just balance.",
      'Vegetarian': 'Vegetarian, noted. Good plant protein, every day.',
      'Vegan': "Fully plant-based. I'll cover protein and key nutrients.",
      'Eggetarian': 'Eggetarian, noted. Eggs make protein much easier.',
      'Non-Vegetarian': "Everything's on the menu. Protein will be easy.",
    },
    'motivation': {
      'Looking Better': "Looking better is a great motivator. You'll see it.",
      'Building Strength': 'Strength it is. Steady, measurable progress.',
      'Better Health':
          "Health first. It's the goal that supports every other one.",
      'Sports Performance':
          'Performance it is. Power, conditioning and recovery.',
      'Mental Wellbeing':
          'Mind first. Movement is one of the best tools for it.',
    },
    'create_plan': {
      'Yes': "Great. I'll build a plan around all of this.",
      "I'll do it later":
          "No problem. Your plan will be ready whenever you are.",
    },
    'gym_experience': {
      'Beginner':
          "A fresh start. We'll focus on technique first, then build load.",
      'Intermediate': "Intermediate. I'll vary things so you keep progressing.",
      'Advanced':
          "Advanced. I'll program with the detail and intensity you need.",
    },
    'gym_duration': {
      '30 min': "30 minutes. I'll keep sessions focused, with no wasted time.",
      '45 min': '45 minutes is a great window for focused, effective sessions.',
      '60 min': "An hour gives us room for proper warm-ups and quality work.",
      '90 min':
          "90 minutes. I'll structure the volume so the time is well spent.",
      '120 min': "Two hours. I'll balance the volume so recovery keeps up.",
    },
    'gym_equipment': {
      'Full Gym':
          "Full gym access. That gives me every option for your program.",
      'Basic Gym':
          'The basics are enough. Great results come from simple equipment.',
      'Home Gym':
          "Home gym, noted. I'll design every session around what you have.",
    },
    'gym_split': {
      'Recommended':
          "Leave it with me. I'll pick the split that suits your schedule.",
      'Push Pull Legs':
          'Push, pull, legs. A proven structure, and a great choice.',
      'Upper Lower':
          'Upper and lower. Balanced, efficient and easy to recover from.',
      'Full Body': 'Full body sessions. Efficient, and great for frequency.',
      'Bro Split':
          "A body part split. I'll make sure each muscle gets enough work.",
    },
    'gym_plan_length': {
      '1 month': 'One month. Enough to build the habit and see progress.',
      '3 months':
          "Three months. That's a strong block for real, visible progress.",
    },
    'cal_workout_time': _workoutTimes,
    'yoga_workout_time': _workoutTimes,
    'yoga_experience': {
      'Beginner': "New to yoga. We'll start with the foundations.",
      'Intermediate':
          "Some experience already. Let's take your practice deeper.",
      'Advanced': "An advanced practice. I'll keep the sessions challenging.",
    },
    'yoga_style': {
      'Hatha': 'Hatha. Slow, deliberate and great for building a strong base.',
      'Vinyasa': "Vinyasa. I'll build smooth, flowing sequences for you.",
      'Ashtanga': 'Ashtanga. Structured and disciplined, a great choice.',
      'Yin': 'Yin. Long holds and deep stretches, excellent for recovery.',
      'Power': "Power yoga. I'll build strength and sweat into every flow.",
    },
    'yoga_goal': {
      'Flexibility': "Flexibility. I'll build your range gradually and safely.",
      'Mobility': "Mobility. Your joints will move more freely as we go.",
      'Stress Relief':
          "Stress relief. I'll keep sessions calming and restorative.",
      'Balance': "Balance. I'll add stability work to every session.",
      'Strength': "Yoga for strength is underrated. It'll challenge you.",
    },
    'yoga_meditation': {
      'Yes': "Meditation included. I'll add short sessions to your routine.",
      'No': "Movement only, understood. I'll keep the focus on your practice.",
    },
    'yoga_flexibility': {
      'Low': 'A common start, and where progress shows fastest.',
      'Moderate': "A good starting range. We'll keep building from here.",
      'High': "Great flexibility. I'll add strength and control.",
    },
    'yoga_duration': {
      '15 min': '15 minutes a day. Small and consistent works really well.',
      '30 min': '30 minutes. A solid daily practice that fits most schedules.',
      '45 min': '45 minutes. Enough time for a full, well-rounded session.',
      '60 min': 'A full hour. Plenty of time for a complete practice.',
    },
    'wearable_device': {
      'Apple Watch': 'Apple Watch. Easy, it already talks to Apple Health.',
      'Oura Ring': "Oura. Great sleep data, I'll lean on it for recovery.",
      'WHOOP': "WHOOP. Your recovery data will make my calls sharper.",
      'Garmin': "Garmin. Solid training data, I'll put it to work.",
      'Fitbit': "Fitbit, noted. I'll show you the best way to connect it.",
      'Samsung Galaxy Watch': 'Galaxy Watch. It shares via Health Connect.',
      'Another device': "No problem. I'll walk you through connecting it.",
      'No wearable':
          "That's fine. Your phone's steps are enough to start with.",
    },
    'referral': {
      'Instagram': "Instagram, noted. Glad it brought you here.",
      'TikTok': "TikTok, noted. Glad you decided to take the next step.",
      'YouTube': "YouTube, noted. Glad you found your way here.",
      'Friend': 'A friend recommended us. Please thank them for me.',
      'App Store': 'You found us on the App Store. Glad you did.',
      'Google': 'You found us through Google. Glad you did.',
      'Other': "However you found us, I'm glad you're here.",
    },
    'morning_energy': {
      'Very Low':
          "Tough mornings, noted. Better sleep and timing can change a lot.",
      'Low': "Slow mornings. I'll schedule around that.",
      'Average': "Average mornings. Let's work on making them better.",
      'High': "Good morning energy. That's a great window for training.",
      'Very High': "High energy in the mornings. I'll put that to good use.",
    },
    'recovery_speed': {
      'Very Slow': 'Slow recovery, noted. More rest between hard days.',
      'Slow': "Noted. I'll keep the volume smart and the rest days protected.",
      'Average': "Normal recovery. We'll balance hard sessions and rest well.",
      'Fast': 'Fast recovery. That lets us train a bit more often.',
      'Very Fast': "Very fast recovery. I'll use that to push your progress.",
    },
    'stress_level': {
      'Very Low': "Low stress is a great position to train from.",
      'Low': 'Low stress. Good conditions for steady progress.',
      'Moderate': "Some everyday pressure. Training can really help with that.",
      'High': 'Thank you for sharing. Training will be a break.',
      'Very High': 'That sounds like a lot. Training will support you.',
    },
    'sleep_quality': {
      'Poor': "Thanks for being honest. Better sleep will be part of our plan.",
      'Fair': "Fair sleep. Small changes here can make a real difference.",
      'Good': "Good sleep is a real advantage for recovery.",
      'Excellent': 'Excellent sleep. One of the hardest habits, done.',
    },
    'training_behaviour': {
      'Push Through':
          "You push through. I'll tell you when it's smarter to ease off.",
      'Reduce Intensity': "Showing up lighter is smart. I'll plan for that.",
      'Skip Workout':
          "Rest days happen. I'll give you lighter options for those days.",
    },
    'wave_communication': {
      'Motivating': "Motivating it is. Expect plenty of encouragement from me.",
      'Data Driven':
          "Data driven. I'll keep it to numbers, trends and clear insights.",
      'Supportive': "Supportive it is. I'll always be in your corner.",
      'Minimal': 'Minimal. Short and to the point.',
    },
    'push_intensity': {
      'Gentle': "Gentle it is. Steady progress, one step at a time.",
      'Balanced': 'Balanced. Challenging, while respecting your limits.',
      'Push Me': "You asked for it. I'll hold you to a high standard.",
    },
  };

  static const Map<String, Map<String, List<String>>> _alternates = {
    'primary_goal': {
      'Lose Fat': ['Fat loss, noted. Steady, so the results last.'],
      'Gain Muscle': ['Muscle gain. Training and food will do the work.'],
      'Recomposition': [
        'Recomposition. A smart goal, and one that rewards consistency.',
      ],
      'Lifestyle': [
        'Feeling good every day. That makes everything else easier.',
      ],
      'Maintain': [
        "Maintaining. I'll keep you consistent without burning out.",
      ],
    },
    'activity_level': {
      'Sedentary': [
        "Understood. We'll build movement into your day gradually.",
      ],
      'Active': ['Already active. We can start a step ahead.'],
      'Very Active': [
        "Very active. I'll keep your training and recovery in balance.",
      ],
    },
    'motivation': {
      'Looking Better': [
        "I'll help you see and track the changes as they happen.",
      ],
      'Building Strength': [
        "Strength it is. We'll track it session by session.",
      ],
      'Better Health': ["Health first. Everything else builds on it."],
      'Mental Wellbeing': ['A clear mind and a strong body go hand in hand.'],
    },
    'gym_experience': {
      'Beginner': ["Starting out. We'll build good habits from day one."],
      'Advanced': [
        "Experienced. I'll make sure your program keeps challenging you.",
      ],
    },
    'preferred_diet': {
      'Vegetarian': ['Vegetarian. Plenty of great protein options.'],
      'Non-Vegetarian': [
        'Plenty of protein options, which makes planning easy.',
      ],
    },
    'wave_communication': {
      'Motivating': ["Motivating it is. I'll keep the energy up for you."],
      'Minimal': ['Minimal. Clear and brief.'],
    },
    'push_intensity': {
      'Push Me': ["Understood. I'll keep the bar high."],
      'Gentle': ["Gentle and steady. That's how habits stick."],
    },
    'referral': {
      'Friend': ['A recommendation from a friend. Glad they sent you.'],
      'Instagram': ['Instagram, noted. Glad you took the step.'],
    },
  };

  static const Map<String, String> _workoutTimes = {
    'Morning': 'Mornings. Training done before the day starts.',
    'Afternoon': "Afternoons. Often a great time for strength and energy.",
    'Evening': "Evenings. A good way to unwind and finish the day strong.",
    'Flexible': "Flexible timing. I'll fit sessions wherever your day allows.",
  };

  static String? _ageLine(DateTime dob) {
    final age = AgePolicy.ageOf(dob);
    if (age == null || age < AgePolicy.minimumAge) return null;
    if (age < 20) {
      return _pick([
        'Starting early is a real advantage.',
        "Great time to start. I'll focus on building a strong foundation.",
      ]);
    }
    if (age < 30) {
      return _pick([
        "Thanks. I'll use that to set your recovery and training targets.",
        "Noted. It helps me tune your training load and recovery.",
      ]);
    }
    if (age < 40) {
      return _pick([
        "Thanks. I'll factor that into your recovery and intensity.",
        "Noted. It helps me balance your training with recovery.",
      ]);
    }
    if (age < 50) {
      return _pick([
        "Thanks. I'll balance strength and recovery.",
        "Noted. I'll tune your training load and recovery around it.",
      ]);
    }
    return _pick([
      'Thanks. Extra care on recovery and joints.',
      "Noted. I'll help you stay consistent.",
    ]);
  }

  static String? _targetLine(dynamic value, Map<String, dynamic> answers) {
    final weight = answers['weight'];
    if (value is! num || weight is! num) return null;
    final diff = value - weight;
    final amount = _weightText(diff.abs(), answers, whole: true);
    if (amount.startsWith('0 ')) {
      return 'Same weight, better composition. Strength and shape.';
    }
    if (diff < 0) {
      return '$amount to lose. Steady and sustainable.';
    }
    if (diff > 0) {
      return '$amount to gain. Training plus the right food.';
    }
    return 'Same weight, better composition. Strength and shape.';
  }

  static String? _sleepLine(dynamic _, Map<String, dynamic> answers) {
    final sleep = answers['sleep_time'];
    final wake = answers['wake_time'];
    if (sleep is! DateTime || wake is! DateTime) {
      if (wake is DateTime && wake.hour < 6) {
        return "An early start. I'll keep your evenings in mind for recovery.";
      }
      if (sleep is DateTime && sleep.hour >= 1 && sleep.hour < 5) {
        return "A late bedtime, noted. I'll plan your sessions around it.";
      }
      return sleep is DateTime
          ? 'Bedtime noted. Next, let me know when you usually wake up.'
          : "Wake-up time noted. Next, tell me when you usually go to bed.";
    }
    final minutes =
        (wake.hour * 60 + wake.minute - sleep.hour * 60 - sleep.minute) %
        Duration.minutesPerDay;
    final hours = _n(minutes / 60);
    if (minutes < 6 * 60) {
      return '$hours hours is low. Better sleep is part of the plan.';
    }
    if (minutes < 7 * 60) {
      return '$hours hours. A little more would help recovery.';
    }
    if (minutes <= 9 * 60) {
      return "$hours hours of sleep. That's a strong base for recovery.";
    }
    return "$hours hours. Plenty of rest, which is great for recovery.";
  }

  static String? _trainingLine(dynamic value) {
    if (value == 'My own program') {
      return "Your program, your lead. I'll handle food and recovery.";
    }
    final types = _list(value);
    if (types.isEmpty) return null;
    if (types.length > 1) {
      return '${types.first} first, plus ${_join(types.skip(1).toList())}.';
    }
    return switch (types.first) {
      'Gym' => "Gym training. I'll build a structured program around it.",
      'Calisthenics' => 'Calisthenics. Every progression, step by step.',
      'Yoga' => "Yoga. I'll build a practice for strength, mobility and calm.",
      _ => null,
    };
  }

  static String? _gymGoalsLine(dynamic value) {
    final goals = _list(value);
    if (goals.isEmpty) return null;
    if (goals.length > 1) {
      return '${_join(goals)}. Your program covers each.';
    }
    return switch (goals.first) {
      'Strength' =>
        "Strength. I'll focus on compound lifts and steady progression.",
      'Muscle Growth' =>
        "Muscle growth. I'll focus on volume and progressive overload.",
      'Fat Loss' => 'Fat loss with weights. Keep muscle while leaning out.',
      'Endurance' =>
        "Endurance. I'll build your work capacity session by session.",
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
      return "One day a week. I'll make every session count.";
    }
    if (count <= 3) {
      final short = days.map((day) => day.substring(0, 3)).join(', ');
      return _hasRestBetween(days)
          ? "$short, with rest days in between. That's a smart structure."
          : "$short, back to back. I'll manage the load so you recover well.";
    }
    if (count <= 5) {
      return "$count days a week. I'll balance effort and rest.";
    }
    return "$count days a week. I'll keep a close eye on your recovery.";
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
      return "Zero is a perfectly fine starting point. We'll build from here.";
    }
    final unit = test.suffixText == null ? '' : ' ${test.suffixText}';
    return _pick([
      "${_n(value)}$unit on ${test.title}. I'll start from there.",
      '${_n(value)}$unit of ${test.title}, noted.',
      '${test.title}: ${_n(value)}$unit. Noted.',
    ]);
  }

  static String? readFor(
    OnboardingQuestion answered,
    Map<String, dynamic> answers,
  ) {
    final id = answered.id;
    if (readsWholeScreen(answered)) return _screenRead(answered, answers);
    final value = answers[id];
    if (value == null) return null;
    if (value == OnboardingQuestion.unsureAnswer) {
      return 'They are not sure of this. That is fine, day 1 tests it. '
          'Do not guess a level.';
    }
    if (id == OnboardingData.gymPushupsId && value is num) {
      return _pushupRead(value, answers);
    }
    if (OnboardingData.liftIds.containsKey(id) && value is num && value <= 0) {
      return 'They left this lift at 0 kg, meaning they have no recent '
          'number for it. It is not a result. Do not comment on strength.';
    }
    if (id == OnboardingData.liftRepsId) {
      return _hasLift(answers)
          ? 'Rep count of the recent sets they listed. It only sets day-1 '
                'warm-ups, never their level.'
          : 'They entered no lift weights, so this rep count says nothing '
                'about their strength. Do not praise or judge it.';
    }
    if (value is num && value <= 0) {
      return 'Zero: they cannot do this yet or have none. It is a starting '
          'point, not a result. Be encouraging, never call it strong.';
    }
    if (id == 'sleep_target' && value is num && value < 7) {
      return 'Below the sleep most adults need. Gently encourage a little '
          'more, without lecturing or alarming them.';
    }
    if (id == OnboardingData.recentTrainingId &&
        value == OnboardingData.recentTrainingBands.first) {
      return 'They have not trained recently, so week 1 starts lighter.';
    }
    return null;
  }

  static List<OnboardingQuestion> _lifted(
    OnboardingQuestion page,
    Map<String, dynamic> answers,
  ) => [
    for (final sub in page.subQuestions!)
      if (OnboardingData.liftIds.containsKey(sub.id) &&
          answers[sub.id] is num &&
          answers[sub.id] > 0)
        sub,
  ];

  static String _liftText(
    OnboardingQuestion lift,
    Map<String, dynamic> answers,
  ) => '${lift.title.toLowerCase()} ${_n(answers[lift.id])} kg';

  static String _countText(OnboardingQuestion sub, num value) {
    final name = sub.title.toLowerCase();
    if (value <= 0) return 'no $name yet';
    return sub.suffixText == 's' ? '${_n(value)}s $name' : '${_n(value)} $name';
  }

  static bool _touched(OnboardingQuestion page, Map<String, dynamic> answers) =>
      page.subQuestions!.any((sub) => answers[sub.id] != null);

  static String? _screenText(
    OnboardingQuestion page,
    Map<String, dynamic> answers,
  ) {
    if (!_touched(page, answers)) return null;
    if (page.id == OnboardingData.gymLiftsGroupId) {
      final lifts = _lifted(page, answers);
      if (lifts.isEmpty) return 'no lifts entered';
      final reps = answers[OnboardingData.liftRepsId];
      final listed = _join([
        for (final lift in lifts) _liftText(lift, answers),
      ]);
      return reps is num ? '$listed, for sets of ${_n(reps)}' : listed;
    }
    return [
      for (final sub in page.subQuestions!)
        if (answers[sub.id] case final value?)
          value is num
              ? '${sub.title} ${_n(value)} ${sub.suffixText ?? ''}'.trim()
              : '${sub.title} ${value.toString().toLowerCase()}',
    ].join(', ');
  }

  static String? _screenLine(
    OnboardingQuestion page,
    Map<String, dynamic> answers,
  ) {
    if (!_touched(page, answers)) return null;
    if (page.id == OnboardingData.gymLiftsGroupId) {
      final lifts = _lifted(page, answers);
      final reps = answers[OnboardingData.liftRepsId];
      final sets = reps is num ? ' for sets of ${_n(reps)}' : '';
      if (lifts.isEmpty) {
        return "No lifts entered, and that's fine. Day 1 finds your numbers.";
      }
      final head = switch (lifts.length) {
        1 => '${_capital(_liftText(lifts.first, answers))}$sets',
        2 => _capital(
          '${_liftText(lifts.first, answers)} and ${_liftText(lifts.last, answers)}',
        ),
        _ => '${lifts.length} lifts logged$sets',
      };
      return '$head. Your warm-ups start there.';
    }
    final counts = [
      for (final sub in page.subQuestions!)
        if (answers[sub.id] case final num value) _countText(sub, value),
    ];
    if (counts.isEmpty) {
      return "That's fine. Your day-1 session tests it properly.";
    }
    if (counts.every((text) => text.startsWith('no '))) {
      return "Zero is a fine starting point. We'll build from the ground up.";
    }
    return "${_capital(_join(counts))}. I'll start from there.";
  }

  static String? _screenRead(
    OnboardingQuestion page,
    Map<String, dynamic> answers,
  ) {
    if (!_touched(page, answers)) return null;
    if (page.id == OnboardingData.gymLiftsGroupId) {
      return _lifted(page, answers).isEmpty
          ? 'They entered no lift weights. Nothing here says anything about '
                'their strength. Do not praise or judge, day 1 finds it.'
          : 'Their recent sets. A lift at 0 kg means no recent number. '
                'This only sets day-1 warm-ups, never their level.';
    }
    return 'Their max strict reps or hold time for each exercise. 0 means they '
        'cannot do it yet: encourage, never call it strong. Not sure means '
        'day 1 tests it. Mention only what they entered.';
  }

  static String _capital(String text) =>
      text.isEmpty ? text : '${text[0].toUpperCase()}${text.substring(1)}';

  static bool _isImperial(Map<String, dynamic> answers) =>
      answers['unit_system'] == _imperial || answers['height_unit'] == 'ft';

  static String _weightText(
    dynamic kg,
    Map<String, dynamic> answers, {
    bool whole = false,
  }) {
    if (kg is! num) return kg.toString();
    final imperial = _isImperial(answers);
    final value = imperial
        ? MeasurementConverter.kgToLbs(kg.toDouble())
        : kg.toDouble();
    final shown = whole || imperial ? value.round().toString() : _n(value);
    return '$shown ${imperial ? 'lb' : 'kg'}';
  }

  static String _waterText(dynamic liters, Map<String, dynamic> answers) {
    if (liters is! num) return liters.toString();
    if (!_isImperial(answers)) return '${_n(liters)} liters';
    return '${_thousands((liters * _flOzPerLiter).round())} fl oz';
  }

  static String _sportLine(dynamic value) {
    if (value == 'Swimming') {
      return _pick([
        "Swimming counts as conditioning. I'll keep your shoulders fresh.",
        "Swimming, noted. I'll balance your pressing around pool days.",
      ]);
    }
    if (!_legSports.contains(value)) {
      return _pick([
        "Your sport days count as conditioning. I'll plan around them.",
        'Got it. Those sport days count toward your weekly load.',
      ]);
    }
    return _pick([
      "$value days count as conditioning. I'll plan around them.",
      "Got it, $value. I'll keep your legs fresh for match days.",
      "$value it is. Those days count toward your weekly load.",
    ]);
  }

  static int _pushupBand(num value, Map<String, dynamic> answers) {
    if (value <= 0) return 0;
    final gates = OnboardingRules.pushupGatesFor(answers);
    if (value < gates[0]) return 1;
    if (value < gates[2]) return 2;
    return 3;
  }

  static String _pushupRead(num value, Map<String, dynamic> answers) =>
      switch (_pushupBand(value, answers)) {
        0 =>
          'Zero strict push-ups: pushing strength is at the very start. '
              'Training begins with incline or knee push-ups. Be warm and '
              'encouraging. Never call it strong or a strength marker.',
        1 =>
          'Low for strict push-ups: an early stage of pushing strength. '
              'Building the base comes first. Encourage, do not praise it '
              'as strong.',
        2 =>
          'A moderate count: a solid beginner to intermediate base for '
              'pushing strength.',
        _ =>
          'A high count: strong pushing strength, in the upper range. '
              'Genuine praise fits.',
      };

  static String _pushupLine(num value, Map<String, dynamic> answers) {
    final reps = '${_n(value)} push-up${value == 1 ? '' : 's'}';
    return _pick(switch (_pushupBand(value, answers)) {
      0 => [
        "No push-ups yet. We'll start with incline and build up.",
        'Zero is an honest start. Incline push-ups come first.',
      ],
      1 => [
        "$reps. We'll build your pushing strength from here.",
        '$reps, noted. A base to build on, step by step.',
      ],
      2 => [
        '$reps, noted. Day 1 will confirm your level.',
        '$reps. A solid base for your pressing work.',
      ],
      _ => [
        "$reps. That's strong pushing strength.",
        '$reps. Your pressing can start with real load.',
      ],
    });
  }

  static bool _hasLift(Map<String, dynamic> answers) => [
    for (final id in OnboardingData.liftIds.keys) answers[id],
  ].any((load) => load is num && load > 0);

  static String? _injuryLine(dynamic value) => _careLine(
    value,
    clear: "No pain anywhere. We'll keep it that way with good form.",
    noted: "Got it. I'll go easy on your ${_join(value).toLowerCase()}.",
  );

  static String? _stepsLine(dynamic value) {
    if (value is! num) return null;
    final steps = _thousands(value.round());
    if (value < 5000) {
      return '$steps steps a day. A comfortable start.';
    }
    if (value < 10000) {
      return "$steps steps a day. A solid target for everyday activity.";
    }
    return "$steps steps a day. Ambitious, I'll help you hit it.";
  }

  static String? _sleepTargetLine(dynamic value) {
    if (value is! num) return null;
    if (value < 7) {
      return _pick([
        '${_n(value)} hours to start. A little more would really help recovery.',
        "${_n(value)} hours is a start. We'll nudge it up as we go.",
      ]);
    }
    if (value <= 9) {
      return "${_n(value)} hours a night. A great target for recovery.";
    }
    return '${_n(value)} hours a night. Plenty of recovery.';
  }

  static String _heightText(dynamic value, Map<String, dynamic> answers) =>
      value is num && answers['height_unit'] == 'ft'
      ? MeasurementConverter.feetInchesLabel(value.toDouble())
      : '${_n(value)} cm';

  static String? _dietLine(dynamic value) {
    final items = _list(value);
    if (items.isEmpty) return null;
    if (items.length > 1) {
      return '${_join(items)}, noted. Meals that fit how you eat.';
    }
    final base = _byOption['preferred_diet']?[items.first];
    if (base == null) return null;
    return _pick([base, ...?_alternates['preferred_diet']?[items.first]]);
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

  static final Random _random = Random();

  static String _pick(List<String> pool) => pool[_random.nextInt(pool.length)];
}
