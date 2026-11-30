import 'package:flutter/material.dart';

import 'package:floww/core/guide/models/guide_step.dart';

class GuideContent {
  GuideContent._();

  static const String _sectionFinish = 'Got it';

  static GuideFlow flowFor(GuideSection section) => switch (section) {
    GuideSection.intro => intro,
    GuideSection.home => home,
    GuideSection.nutrition => nutrition,
    GuideSection.workout => workout,
    GuideSection.habits => habits,
    GuideSection.progress => progress,
  };

  static const GuideFlow intro = GuideFlow(
    section: GuideSection.intro,
    host: GuideSection.home,
    label: 'APP TOUR',
    finishLabel: _sectionFinish,
    steps: [
      GuideStep(
        icon: Icons.waving_hand_outlined,
        hero: true,
        action: 'Show me around',
        title: "Hi, I'm WAVE 👋",
        body:
            "Your coach in Floww. I'll show you the flow: your score, "
            'workouts, food and habits. It takes about a minute.',
      ),
    ],
  );

  static const GuideFlow home = GuideFlow(
    section: GuideSection.home,
    label: 'HOME GUIDE',
    finishLabel: _sectionFinish,
    steps: [
      GuideStep(
        icon: Icons.bolt_rounded,
        targets: [GuideTargetId.homeFlowScore],
        title: 'FLOWW Score',
        body:
            'Your day in one number. Training, food, habits and recovery all '
            'feed it. Tap the card for the full breakdown.',
      ),
      GuideStep(
        icon: Icons.contrast_rounded,
        targets: [GuideTargetId.homeMode, GuideTargetId.homeFlowScore],
        title: "Today's mode",
        body:
            'Flow, Steady or Restore. It follows your score and recovery, sets '
            'how hard today should be, and the app colour shifts with it. It '
            'shows here once you have a score.',
      ),
      GuideStep(
        icon: Icons.check_circle_outline_rounded,
        targets: [GuideTargetId.homeHabits],
        title: "Today's habits",
        body: 'Tick them off right here. Every check-in nudges your score.',
      ),
      GuideStep(
        icon: Icons.fitness_center_rounded,
        targets: [GuideTargetId.homeWorkout],
        title: "Today's workout",
        body:
            'The session planned for today. Start it from this card, or open '
            'the summary once it is done.',
      ),
      GuideStep(
        icon: Icons.restaurant_rounded,
        targets: [GuideTargetId.homeNutrition],
        title: 'Food so far',
        body:
            'Calories and macros eaten today. Tap it for your weekly '
            'nutrition report.',
      ),
      GuideStep(
        icon: Icons.favorite_border_rounded,
        targets: [GuideTargetId.homeHealth],
        title: 'Health sync',
        body:
            'Connect your health app so sleep, steps and recovery fill in on '
            'their own.',
      ),
    ],
  );

  static const GuideFlow nutrition = GuideFlow(
    section: GuideSection.nutrition,
    label: 'NUTRITION GUIDE',
    finishLabel: _sectionFinish,
    steps: [
      GuideStep(
        icon: Icons.calendar_month_rounded,
        targets: [GuideTargetId.nutritionDate],
        title: 'Pick a day',
        body: 'Tap the date to look back at what you ate on any day.',
      ),
      GuideStep(
        icon: Icons.local_fire_department_outlined,
        targets: [GuideTargetId.nutritionCalories],
        title: 'Calories',
        body: 'Eaten against your daily target. It updates with every log.',
      ),
      GuideStep(
        icon: Icons.pie_chart_outline_rounded,
        targets: [GuideTargetId.nutritionMacros],
        title: 'Macros',
        body: 'Protein, carbs and fats for the day, split by share.',
      ),
      GuideStep(
        icon: Icons.eco_outlined,
        targets: [GuideTargetId.nutritionMicros],
        title: 'Micronutrients',
        body:
            'Fibre, sugar, sodium plus vitamins and minerals. Tap the card '
            'for the full breakdown and which foods they came from.',
      ),
      GuideStep(
        icon: Icons.add_circle_outline_rounded,
        audience: GuideAudience.premium,
        targets: [GuideTargetId.nutritionMeals],
        title: 'Log a meal',
        body:
            'Add food to each meal with a photo scan or a search. Tap the '
            'meals chip to set 3, 4 or 5 meals a day.',
      ),
      GuideStep(
        icon: Icons.add_circle_outline_rounded,
        audience: GuideAudience.free,
        targets: [GuideTargetId.nutritionMeals],
        title: 'Log a meal',
        body:
            'Add food to each meal with a search, a quick description or your '
            'Food Log History.',
      ),
    ],
  );

  static const GuideFlow workout = GuideFlow(
    section: GuideSection.workout,
    label: 'WORKOUTS GUIDE',
    finishLabel: _sectionFinish,
    steps: [
      GuideStep(
        icon: Icons.calendar_month_rounded,
        targets: [GuideTargetId.workoutDate],
        title: 'Your week',
        body: 'Tap the date to see what is planned, or was done, on any day.',
      ),
      GuideStep(
        icon: Icons.view_week_outlined,
        targets: [GuideTargetId.workoutTabs],
        title: 'Pick a discipline, then a view',
        body:
            'Choose Calisthenics, Gym or Yoga above, then Today for your '
            'session, Programs to find a plan, Exercises for the library and '
            'History for past sessions.',
      ),
      GuideStep(
        icon: Icons.event_note_rounded,
        optional: true,
        audience: GuideAudience.premium,
        targets: [GuideTargetId.workoutAgenda, GuideTargetId.workoutShift],
        title: "Today's plan",
        body:
            'What is scheduled today. Missed yesterday? You can add it to today '
            'as a catch-up.',
      ),
      GuideStep(
        icon: Icons.auto_awesome_rounded,
        optional: true,
        audience: GuideAudience.free,
        targets: [GuideTargetId.workoutShift],
        title: 'Adaptive Engine',
        body:
            'Missed a session? With Premium, WAVE moves it and reshapes your '
            'week around your sleep and recovery.',
      ),
      GuideStep(
        icon: Icons.today_rounded,
        audience: GuideAudience.premium,
        targets: [
          GuideTargetId.workoutToday,
          GuideTargetId.workoutOverview,
          GuideTargetId.workoutEmpty,
          GuideTargetId.workoutAgenda,
        ],
        title: "Today's session",
        body:
            'What WAVE lined up for today and why it picked it. Once you '
            'train, your summary and training effect show up here.',
      ),
      GuideStep(
        icon: Icons.today_rounded,
        audience: GuideAudience.free,
        targets: [
          GuideTargetId.workoutToday,
          GuideTargetId.workoutOverview,
          GuideTargetId.workoutEmpty,
          GuideTargetId.workoutAgenda,
        ],
        title: "Today's session",
        body:
            'What WAVE lined up for today and why it picked it. Once you '
            'train, your session summary shows up here.',
      ),
      GuideStep(
        icon: Icons.play_arrow_rounded,
        targets: [GuideTargetId.workoutStart],
        title: 'Start',
        body:
            'Runs today\'s session one exercise at a time, with a rest timer '
            'between sets.',
      ),
    ],
  );

  static const GuideFlow habits = GuideFlow(
    section: GuideSection.habits,
    label: 'HABITS GUIDE',
    finishLabel: _sectionFinish,
    steps: [
      GuideStep(
        icon: Icons.calendar_month_rounded,
        targets: [GuideTargetId.habitsDate],
        title: 'Any day',
        body: 'Tap the date to see how a past day went.',
      ),
      GuideStep(
        icon: Icons.speed_rounded,
        targets: [GuideTargetId.habitsScore],
        title: 'Daily score',
        body: "How much of today's habits are done. It feeds your FLOWW Score.",
      ),
      GuideStep(
        icon: Icons.touch_app_outlined,
        targets: [GuideTargetId.habitsToday, GuideTargetId.habitsEmpty],
        title: 'Check in',
        body:
            'Tap a habit to log it. Steps and sleep can sync from your health '
            'app.',
      ),
      GuideStep(
        icon: Icons.date_range_rounded,
        targets: [GuideTargetId.habitsWeekly],
        title: 'Your week',
        body: 'Which days you hit your habits, at a glance.',
      ),
      GuideStep(
        icon: Icons.add_task_rounded,
        targets: [GuideTargetId.habitsAdd],
        title: 'Add a habit',
        body: 'Track anything. Set the amount, unit and days it repeats.',
      ),
    ],
  );

  static const GuideFlow progress = GuideFlow(
    section: GuideSection.progress,
    label: 'PROGRESS GUIDE',
    finishLabel: _sectionFinish,
    steps: [
      GuideStep(
        icon: Icons.dashboard_outlined,
        targets: [GuideTargetId.progressOverview],
        title: 'At a glance',
        body: 'Your key numbers, up top.',
      ),
      GuideStep(
        icon: Icons.show_chart_rounded,
        targets: [GuideTargetId.progressFlowScore],
        title: 'FLOWW Score trend',
        body:
            'The quickest answer to "am I improving?". Your week, and how it '
            'compares to the last.',
      ),
      GuideStep(
        icon: Icons.monitor_weight_outlined,
        targets: [GuideTargetId.progressWeight],
        title: 'Weight',
        body: 'Log a weigh-in and follow the trend.',
      ),
      GuideStep(
        icon: Icons.fitness_center_rounded,
        audience: GuideAudience.premium,
        targets: [GuideTargetId.progressVolume],
        title: 'Workout volume',
        body:
            'How much you lifted each day this week. Every session you finish '
            'adds a bar.',
      ),
      GuideStep(
        icon: Icons.checklist_rounded,
        audience: GuideAudience.premium,
        targets: [GuideTargetId.progressHabits],
        title: 'Habit consistency',
        body:
            'How many days this week you hit each habit, with your strongest '
            'and weakest called out.',
      ),
      GuideStep(
        icon: Icons.emoji_events_outlined,
        optional: true,
        audience: GuideAudience.premium,
        targets: [GuideTargetId.progressRecords],
        title: 'Personal records',
        body: 'Your longest streak, highest FLOWW Score and best week so far.',
      ),
      GuideStep(
        icon: Icons.insights_rounded,
        audience: GuideAudience.free,
        targets: [GuideTargetId.progressAnalytics],
        title: 'Advanced Analytics',
        body:
            'Workout volume, habit consistency and personal records live here. '
            'Unlock them with Premium.',
      ),
      GuideStep(
        icon: Icons.lightbulb_outline_rounded,
        optional: true,
        audience: GuideAudience.premium,
        targets: [GuideTargetId.progressInsights],
        title: 'WAVE Insights',
        body:
            'Where you are improving, where you are slipping and what to focus '
            'on next.',
      ),
      GuideStep(
        icon: Icons.lightbulb_outline_rounded,
        optional: true,
        audience: GuideAudience.free,
        targets: [GuideTargetId.progressInsights],
        title: 'WAVE Insights',
        body:
            'With Premium, WAVE reads your month and tells you where you are '
            'improving, where you are slipping and what to focus on next.',
      ),
    ],
  );
}
