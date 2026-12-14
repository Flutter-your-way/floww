import 'package:floww/core/guide/models/guide_step.dart';
import 'package:floww/config/constants/app_icons.dart';

class GuideContent {
  GuideContent._();

  static const String _sectionFinish = 'Got it';

  static const List<GuideFlow> all = [
    intro,
    home,
    nutrition,
    workout,
    habits,
    progress,
  ];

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
        icon: AppIcons.wave,
        hero: true,
        action: 'Show me around',
        title: "Hi, I'm WAVE",
        body:
            "Your coach in Floww. I'll walk you through each tab, top to "
            'bottom. Tap the orb by the tab bar any time to chat with me, and '
            'replay this tour from the guide button up top.',
      ),
    ],
  );

  static const GuideFlow home = GuideFlow(
    section: GuideSection.home,
    label: 'HOME GUIDE',
    finishLabel: _sectionFinish,
    steps: [
      GuideStep(
        icon: AppIcons.healthSync,
        targets: [GuideTargetId.homeHealth],
        title: 'Health sync',
        body:
            'Connect Apple Health or Health Connect so sleep, steps and '
            'recovery fill in on their own.',
      ),
      GuideStep(
        icon: AppIcons.flowScore,
        targets: [GuideTargetId.homeFlowScore],
        title: 'FLOWW Score',
        body:
            'Your day in one number, built from Body (recovery), Fuel (food '
            'and water) and Balance (training load and steps). Tap the card '
            'for the full breakdown.',
      ),
      GuideStep(
        icon: AppIcons.steady,
        targets: [GuideTargetId.homeMode, GuideTargetId.homeFlowScore],
        title: "Today's mode",
        body:
            'Flow, Steady or Restore. It follows your score and recovery, sets '
            'how hard today should be, and the app colour shifts with it. It '
            'shows here once you have a score.',
      ),
      GuideStep(
        icon: AppIcons.workouts,
        targets: [GuideTargetId.homeWorkout],
        title: "Today's workout",
        body:
            'The session planned for today. Start it from this card, or open '
            'the summary once it is done.',
      ),
      GuideStep(
        icon: AppIcons.bodyMap,
        targets: [GuideTargetId.homeRecovery],
        title: 'Muscle recovery',
        body:
            'Which muscles are ready and which are still recovering from your '
            'last sessions. Tap it for the full view.',
      ),
      GuideStep(
        icon: AppIcons.habits,
        targets: [GuideTargetId.homeHabits],
        title: "Today's habits",
        body: 'Tick them off right here. Every check-in nudges your score.',
      ),
      GuideStep(
        icon: AppIcons.meal,
        targets: [GuideTargetId.homeNutrition],
        title: 'Food so far',
        body:
            'Calories and macros eaten today. Tap it for your weekly '
            'nutrition report.',
      ),
      GuideStep(
        icon: AppIcons.heartRate,
        targets: [GuideTargetId.homeMetrics],
        title: 'Daily metrics',
        body:
            'Steps, sleep, heart rate and more from your health app. Tap a '
            'tile for its trend, or customise which ones show.',
      ),
    ],
  );

  static const GuideFlow nutrition = GuideFlow(
    section: GuideSection.nutrition,
    label: 'NUTRITION GUIDE',
    finishLabel: _sectionFinish,
    steps: [
      GuideStep(
        icon: AppIcons.calendar,
        targets: [GuideTargetId.nutritionDate],
        title: 'Pick a day',
        body: 'Tap the date to look back at what you ate on any day.',
      ),
      GuideStep(
        icon: AppIcons.progress,
        targets: [GuideTargetId.nutritionWeekly],
        title: 'Your week',
        body:
            'How this week is going against your targets. Tap it for the '
            'full weekly report.',
      ),
      GuideStep(
        icon: AppIcons.calories,
        targets: [GuideTargetId.nutritionCalories],
        title: 'Calories',
        body: 'Eaten against your daily target. It updates with every log.',
      ),
      GuideStep(
        icon: AppIcons.macros,
        targets: [GuideTargetId.nutritionMacros],
        title: 'Macros',
        body: 'Protein, carbs and fats for the day, split by share.',
      ),
      GuideStep(
        icon: AppIcons.micronutrients,
        targets: [GuideTargetId.nutritionMicros],
        title: 'Micronutrients',
        body:
            'Fibre, sugar, sodium plus vitamins and minerals. Tap the card '
            'for the full breakdown and which foods they came from.',
      ),
      GuideStep(
        icon: AppIcons.logFood,
        audience: GuideAudience.premium,
        targets: [GuideTargetId.nutritionMeals],
        title: 'Log a meal',
        body:
            'Add food to each meal with a photo scan or a search. Tap the '
            'meals chip to set 3, 4 or 5 meals a day.',
      ),
      GuideStep(
        icon: AppIcons.logFood,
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
        icon: AppIcons.gym,
        targets: [GuideTargetId.workoutType],
        title: 'Pick a discipline',
        body: 'Tap the title to switch between Gym, Calisthenics and Yoga.',
      ),
      GuideStep(
        icon: AppIcons.calendar,
        targets: [GuideTargetId.workoutDate],
        title: 'Any day',
        body: 'Tap the date to see what is planned, or was done, on any day.',
      ),
      GuideStep(
        icon: AppIcons.menu,
        targets: [GuideTargetId.workoutTabs],
        title: 'Four views',
        body:
            'Today for your session, Programs to find a plan, Exercises for '
            'the library and History for past sessions. Swipe to move between '
            'them.',
      ),
      GuideStep(
        icon: AppIcons.reminder,
        optional: true,
        audience: GuideAudience.premium,
        targets: [GuideTargetId.workoutShift],
        title: 'Catch up',
        body:
            'Missed a session? WAVE offers to move it to today and reshapes '
            'your week around your sleep and recovery.',
      ),
      GuideStep(
        icon: AppIcons.insight,
        optional: true,
        audience: GuideAudience.free,
        targets: [GuideTargetId.workoutShift],
        title: 'Adaptive Engine',
        body:
            'Missed a session? With Premium, WAVE moves it and reshapes your '
            'week around your sleep and recovery.',
      ),
      GuideStep(
        icon: AppIcons.calendar,
        optional: true,
        targets: [GuideTargetId.workoutAgenda],
        title: "Today's plan",
        body:
            'Everything scheduled for today, including any catch-up you added. '
            'Start any of them from here.',
      ),
      GuideStep(
        icon: AppIcons.program,
        optional: true,
        audience: GuideAudience.premium,
        targets: [
          GuideTargetId.workoutToday,
          GuideTargetId.workoutOverview,
          GuideTargetId.workoutEmpty,
        ],
        title: "Today's session",
        body:
            'What WAVE lined up for today and why it picked it. Once you '
            'train, your summary and training effect show up here.',
      ),
      GuideStep(
        icon: AppIcons.program,
        optional: true,
        audience: GuideAudience.free,
        targets: [
          GuideTargetId.workoutToday,
          GuideTargetId.workoutOverview,
          GuideTargetId.workoutEmpty,
        ],
        title: "Today's session",
        body:
            'What WAVE lined up for today and why it picked it. Once you '
            'train, your session summary shows up here.',
      ),
      GuideStep(
        icon: AppIcons.plus,
        optional: true,
        targets: [GuideTargetId.workoutLog],
        title: 'Log a workout',
        body:
            'Trained outside the app? Log it here so it still shows in your '
            'history.',
      ),
      GuideStep(
        icon: AppIcons.play,
        optional: true,
        targets: [GuideTargetId.workoutStart],
        title: 'Start',
        body:
            "Runs today's session one exercise at a time, with a rest timer "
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
        icon: AppIcons.calendar,
        targets: [GuideTargetId.habitsDate],
        title: 'Any day',
        body: 'Tap the date to see how a past day went.',
      ),
      GuideStep(
        icon: AppIcons.flowScore,
        targets: [GuideTargetId.habitsScore],
        title: 'Daily score',
        body: "How much of today's habits are done. It feeds your FLOWW Score.",
      ),
      GuideStep(
        icon: AppIcons.check,
        targets: [GuideTargetId.habitsToday, GuideTargetId.habitsEmpty],
        title: 'Check in',
        body:
            'Tap a habit to log it. Steps and sleep can sync from your health '
            'app.',
      ),
      GuideStep(
        icon: AppIcons.calendar,
        targets: [GuideTargetId.habitsWeekly],
        title: 'Your week',
        body: 'Which days you hit your habits, at a glance.',
      ),
      GuideStep(
        icon: AppIcons.addHabit,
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
        icon: AppIcons.home,
        targets: [GuideTargetId.progressOverview],
        title: 'At a glance',
        body: 'Your key numbers, up top.',
      ),
      GuideStep(
        icon: AppIcons.progress,
        targets: [GuideTargetId.progressFlowScore],
        title: 'FLOWW Score trend',
        body:
            'The quickest answer to "am I improving?". Your week, and how it '
            'compares to the last.',
      ),
      GuideStep(
        icon: AppIcons.skillLevel,
        targets: [GuideTargetId.progressStrength],
        title: 'Strength level',
        body:
            'Your level on each main lift, from the weights you log. Tap it to '
            'see where you stand and what moves you up.',
      ),
      GuideStep(
        icon: AppIcons.premium,
        audience: GuideAudience.free,
        targets: [GuideTargetId.progressAnalytics],
        title: 'Advanced Analytics',
        body:
            'Workout volume, habit consistency and personal records live here. '
            'Unlock them with Premium.',
      ),
      GuideStep(
        icon: AppIcons.workouts,
        audience: GuideAudience.premium,
        targets: [GuideTargetId.progressVolume],
        title: 'Workout volume',
        body:
            'How much you lifted each day this week. Every session you finish '
            'adds a bar.',
      ),
      GuideStep(
        icon: AppIcons.habits,
        audience: GuideAudience.premium,
        targets: [GuideTargetId.progressHabits],
        title: 'Habit consistency',
        body:
            'How many days this week you hit each habit, with your strongest '
            'and weakest called out.',
      ),
      GuideStep(
        icon: AppIcons.trophy,
        optional: true,
        audience: GuideAudience.premium,
        targets: [GuideTargetId.progressRecords],
        title: 'Personal records',
        body: 'Your longest streak, highest FLOWW Score and best week so far.',
      ),
      GuideStep(
        icon: AppIcons.insight,
        optional: true,
        audience: GuideAudience.premium,
        targets: [GuideTargetId.progressInsights],
        title: 'WAVE Insights',
        body:
            'Where you are improving, where you are slipping and what to focus '
            'on next.',
      ),
      GuideStep(
        icon: AppIcons.insight,
        optional: true,
        audience: GuideAudience.free,
        targets: [GuideTargetId.progressInsights],
        title: 'WAVE Insights',
        body:
            'With Premium, WAVE reads your month and tells you where you are '
            'improving, where you are slipping and what to focus on next.',
      ),
      GuideStep(
        icon: AppIcons.bodyComposition,
        targets: [GuideTargetId.progressWeight],
        title: 'Weight',
        body: 'Log a weigh-in and follow the trend.',
      ),
    ],
  );
}
