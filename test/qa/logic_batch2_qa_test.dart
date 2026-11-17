import 'package:floww/config/entities/daily_flow_entity.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/core/habits/models/habit_schedule.dart';
import 'package:floww/core/home/services/recovery_calculator.dart';
import 'package:floww/core/progress/services/flow_score_handover.dart';
import 'package:floww/core/progress/services/strength_level_calculator.dart';
import 'package:floww/core/recovery/models/muscle_emphasis.dart';
import 'package:floww/core/recovery/models/muscle_group.dart';
import 'package:floww/core/recovery/services/muscle_targeting.dart';
import 'package:floww/core/workout/services/workout_metrics.dart';
import 'package:floww/core/workout/services/workout_plan_build_service.dart';
import 'package:floww/core/yoga/data/yoga_module_data.dart';
import 'package:floww/core/yoga/models/yoga_caution.dart';
import 'package:floww/core/yoga/models/yoga_profile.dart';
import 'package:floww/core/yoga/services/yoga_class_builder.dart';
import 'package:flutter_test/flutter_test.dart';

DailyFlowEntry _entry(int score, {bool active = true}) => DailyFlowEntry(
  date: DateTime(2026, 11, 16),
  score: score,
  workoutScore: active ? score : 0,
  habitScore: 0,
  nutritionScore: 0,
  isActive: active,
);

void main() {
  group('HAB-02 habit schedules', () {
    final monday = DateTime(2026, 11, 16);

    test('daily is scheduled every day of the week', () {
      const schedule = HabitSchedule.daily();
      for (var i = 0; i < 7; i++) {
        expect(schedule.isScheduledOn(AppDateUtils.addDays(monday, i)), true);
      }
    });

    test('weekdays schedule only on the chosen days', () {
      const schedule = HabitSchedule.weekdays([
        DateTime.monday,
        DateTime.wednesday,
        DateTime.friday,
      ]);
      final scheduled = [
        for (var i = 0; i < 7; i++)
          schedule.isScheduledOn(AppDateUtils.addDays(monday, i)),
      ];
      expect(scheduled, [true, false, true, false, true, false, false]);
    });

    test('weekly N-times habits are flexible on any day', () {
      const schedule = HabitSchedule.weekly(3);
      expect(schedule.isFlexible, isTrue);
      expect(schedule.isScheduledOn(monday), isTrue);
    });

    test('bad stored schedules fall back to daily', () {
      expect(HabitSchedule.fromJson(null), const HabitSchedule.daily());
      expect(
        HabitSchedule.fromJson({'type': 'weekdays', 'weekdays': []}),
        const HabitSchedule.daily(),
      );
      expect(
        HabitSchedule.fromJson({
          'type': 'weekdays',
          'weekdays': [1, 2, 3, 4, 5, 6, 7],
        }),
        const HabitSchedule.daily(),
      );
      expect(
        HabitSchedule.fromJson({'type': 'weekly', 'timesPerWeek': 9}),
        const HabitSchedule.daily(),
      );
      expect(
        HabitSchedule.fromJson({
          'type': 'weekdays',
          'weekdays': [9, 3, 1],
        }),
        const HabitSchedule.weekdays([1, 3]),
      );
    });

    test('schedules round-trip through JSON', () {
      for (final schedule in const [
        HabitSchedule.daily(),
        HabitSchedule.weekdays([2, 4]),
        HabitSchedule.weekly(4),
      ]) {
        expect(HabitSchedule.fromJson(schedule.toJson()), schedule);
      }
    });
  });

  group('HOME-05 recovery levels', () {
    test('thresholds 75 and 50', () {
      expect(RecoveryCalculator.levelOf(100), 'High');
      expect(RecoveryCalculator.levelOf(75), 'High');
      expect(RecoveryCalculator.levelOf(74), 'Moderate');
      expect(RecoveryCalculator.levelOf(50), 'Moderate');
      expect(RecoveryCalculator.levelOf(49), 'Low');
      expect(RecoveryCalculator.levelOf(0), 'Low');
    });

    test('sleep labels', () {
      expect(RecoveryCalculator.sleepLabel(45), '45m');
      expect(RecoveryCalculator.sleepLabel(480), '8h 0m');
      expect(RecoveryCalculator.sleepLabel(455), '7h 35m');
    });
  });

  group('REC-01 muscle targeting', () {
    test('largest shares are primary, small ones secondary', () {
      final targets = MuscleTargeting.ofShares({
        'Quadriceps': 1,
        'Glutes': 0.8,
        'Hamstrings': 0.5,
      });
      expect(targets.groupsOf(MuscleEmphasis.primary), [
        MuscleGroup.quadriceps,
        MuscleGroup.glutes,
      ]);
      expect(targets.groupsOf(MuscleEmphasis.secondary), [
        MuscleGroup.hamstrings,
      ]);
    });

    test('zero, negative and unknown shares are ignored', () {
      final targets = MuscleTargeting.ofShares({
        'Chest': 0,
        'Back': -1,
        'Elbow lint': 1,
      });
      expect(targets.isEmpty, isTrue);
    });
  });

  group('FLOW-05 Flow Score handover for new members', () {
    const handover = FlowScoreHandover();
    final today = DateTime(2026, 11, 16);

    test('day 1 with no activity shows the onboarding baseline', () {
      expect(
        handover.displayOf(
          entry: _entry(0, active: false),
          baseline: 76,
          memberSince: today,
          today: today,
        ),
        76,
      );
    });

    test('baseline fades out over 3 days', () {
      int shown(int day) => handover.displayOf(
        entry: _entry(0, active: false),
        baseline: 75,
        memberSince: AppDateUtils.addDays(today, -day),
        today: today,
      );
      expect(shown(0), 75);
      expect(shown(1), 50);
      expect(shown(2), 25);
      expect(shown(3), 0);
    });

    test('activity lifts the score above the floor and never past 100', () {
      final value = handover.displayOf(
        entry: _entry(40),
        baseline: 76,
        memberSince: today,
        today: today,
      );
      expect(value, greaterThan(40));
      expect(value, lessThanOrEqualTo(100));
      expect(
        handover.displayOf(
          entry: _entry(100),
          baseline: 90,
          memberSince: today,
          today: today,
        ),
        100,
      );
    });

    test('no baseline shows the raw score', () {
      expect(
        handover.displayOf(
          entry: _entry(42),
          baseline: null,
          memberSince: today,
          today: today,
        ),
        42,
      );
    });
  });

  group('FLOW-06 strength levels', () {
    test('level rises with the lift for every tracked muscle', () {
      for (final group in StrengthLevelCalculator.trackedGroups) {
        var previous = -1.0;
        for (var kg = 0.0; kg <= 300; kg += 10) {
          final level = StrengthLevelCalculator.levelOf(group, kg, 80);
          expect(level, greaterThanOrEqualTo(previous), reason: '$group $kg');
          expect(level, inInclusiveRange(0, StrengthLevelCalculator.maxLevel));
          previous = level;
        }
      }
    });

    test('zero body weight gives level 0 instead of crashing', () {
      expect(
        StrengthLevelCalculator.levelOf(
          StrengthLevelCalculator.trackedGroups.first,
          100,
          0,
        ),
        0,
      );
    });

    test('every level maps to a label', () {
      for (var level = 0.0; level <= 5; level += 0.5) {
        expect(StrengthLevelCalculator.levelLabelOf(level), isNotEmpty);
      }
    });
  });

  group('WK-04 workout metrics', () {
    const totals = WorkoutTotals(
      volumeKg: 5000,
      totalSets: 20,
      totalReps: 200,
      exerciseCount: 5,
      weightedMet: 6,
    );

    test('calories = MET × kg × hours', () {
      expect(
        WorkoutMetrics.caloriesOf(
          totals: totals,
          durationSeconds: 3600,
          bodyWeightKg: 80,
        ),
        480,
      );
      expect(
        WorkoutMetrics.caloriesOf(
          totals: totals,
          durationSeconds: 0,
          bodyWeightKg: 80,
        ),
        0,
      );
    });

    test('training effect stays between 1 and 5 and recovery grows', () {
      final effect = WorkoutMetrics.trainingEffectOf(
        totals: totals,
        durationSeconds: 3600,
      );
      expect(effect, inInclusiveRange(1, 5));
      expect(
        WorkoutMetrics.recoveryHoursOf(1.5),
        lessThan(WorkoutMetrics.recoveryHoursOf(4.5)),
      );
      expect(WorkoutMetrics.effectRatingOf(1.2), 'Easy');
    });
  });

  group('WK-07 gym plan length', () {
    test('only a Gym user who picks 3 months gets the long plan', () {
      expect(
        WorkoutPlanBuildService.wantsLongPlan({
          'training_type': 'Gym',
          'gym_plan_length': '3 months',
        }),
        isTrue,
      );
      expect(
        WorkoutPlanBuildService.wantsLongPlan({
          'training_type': 'Gym',
          'gym_plan_length': '1 month',
        }),
        isFalse,
      );
      expect(
        WorkoutPlanBuildService.wantsLongPlan({
          'training_type': 'Yoga',
          'gym_plan_length': '3 months',
        }),
        isFalse,
      );
    });
  });

  group('YOGA-01 yoga classes', () {
    const builder = YogaClassBuilder();

    test('every week builds a non-empty class at 30, 45 and 60 min', () {
      final empty = <String>[];
      for (var week = 1; week <= YogaModuleData.weeks.length; week++) {
        for (final minutes in const [30, 45, 60]) {
          final plan = builder.build(
            week: week,
            minutes: minutes,
            profile: YogaProfile.standard,
          );
          if (plan.blocks.isEmpty) empty.add('week $week, $minutes min');
        }
      }
      expect(empty, isEmpty);
    });

    test('every caution still leaves a usable class', () {
      final profile = YogaProfile(cautions: YogaCaution.values.toSet());
      for (var week = 1; week <= YogaModuleData.weeks.length; week++) {
        final plan = builder.build(week: week, minutes: 45, profile: profile);
        expect(plan.blocks, isNotEmpty, reason: 'week $week');
      }
    });

    test('gentle classes are capped at the short class length', () {
      final plan = builder.build(
        week: 1,
        minutes: 60,
        profile: YogaProfile.standard,
        isGentle: true,
      );
      expect(plan.minutes, lessThanOrEqualTo(YogaModuleData.shortClassMinutes));
    });
  });
}
