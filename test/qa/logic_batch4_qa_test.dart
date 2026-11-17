import 'package:floww/config/entities/habit_day_log_entity.dart';
import 'package:floww/config/entities/workout_plan_entity.dart';
import 'package:floww/config/entities/workout_program_entity.dart';
import 'package:floww/config/theme/app_mode.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/core/calisthenics/data/calisthenics_gates_data.dart';
import 'package:floww/core/calisthenics/services/calisthenics_progression.dart';
import 'package:floww/core/habits/models/habit.dart';
import 'package:floww/core/habits/models/habit_definition.dart';
import 'package:floww/core/habits/models/habit_schedule.dart';
import 'package:floww/core/habits/models/habits_view_data.dart';
import 'package:floww/core/habits/services/habit_service.dart';
import 'package:floww/core/habits/services/habit_snapshot_builder.dart';
import 'package:floww/core/habits/view_models/habit_heatmap_builder.dart';
import 'package:floww/core/profile/models/profile_edit_data.dart';
import 'package:floww/core/profile/services/profile_avatar_service.dart';
import 'package:floww/core/profile/view_models/edit_personal_info_view_model.dart';
import 'package:floww/core/progress/services/flow_readiness_calculator.dart';
import 'package:floww/core/workout/models/workout_section_kind.dart';
import 'package:floww/core/workout/services/workout_extras_data.dart';
import 'package:floww/core/workout/services/workout_progression.dart';
import 'package:floww/core/yoga/data/yoga_module_data.dart';
import 'package:floww/core/yoga/models/yoga_profile.dart';
import 'package:floww/core/yoga/services/yoga_course_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_services.dart';

final _now = DateTime(2026, 11, 16, 9);

WorkoutEntryEntity _entry({
  int sets = 3,
  int reps = 10,
  double? weightKg = 60,
  int rir = 2,
  List<LoggedSetEntry> logged = const [],
}) => WorkoutEntryEntity(
  id: 'e1',
  exerciseId: 'bench',
  name: 'Bench Press',
  section: WorkoutSectionKind.main,
  targetSets: sets,
  targetReps: reps,
  restSeconds: 90,
  repsInReserve: rir,
  met: 6,
  muscleShares: const {'Chest': 1},
  targetWeightKg: weightKg,
  sets: logged,
);

List<LoggedSetEntry> _sets(int count, int reps, {double? kg, int? rir}) => [
  for (var i = 0; i < count; i++)
    LoggedSetEntry(
      reps: reps,
      loggedAt: _now,
      weightKg: kg,
      repsInReserve: rir,
    ),
];

HabitDefinition _habit(String id, {HabitSchedule? schedule}) => HabitDefinition(
  id: id,
  title: id,
  target: 1,
  metric: HabitMetric.sessions,
  icon: HabitIconKind.clipboard,
  createdAt: DateTime(2026, 10, 1),
  sortOrder: 0,
  schedule: schedule ?? const HabitSchedule.daily(),
);

HabitDayLog _log(DateTime day, Map<String, double> values) => HabitDayLog(
  date: day,
  entries: [
    for (final e in values.entries)
      HabitLogEntry(id: e.key, title: e.key, value: e.value, target: 1),
  ],
);

void main() {
  group('WK-05 workout progression', () {
    test('no history keeps the plan', () {
      final s = WorkoutProgression.suggest(
        planned: _entry(),
        history: const [],
        weightStepKg: 2.5,
      );
      expect([s.sets, s.reps, s.weightKg], [3, 10, 60]);
    });

    test('all sets hit with reps to spare adds one weight step', () {
      final s = WorkoutProgression.suggest(
        planned: _entry(),
        history: [_entry(logged: _sets(3, 10, kg: 60, rir: 2))],
        weightStepKg: 2.5,
      );
      expect(s.weightKg, 62.5);
    });

    test('all sets hit but close to failure holds the weight', () {
      final s = WorkoutProgression.suggest(
        planned: _entry(),
        history: [_entry(logged: _sets(3, 10, kg: 60, rir: 0))],
        weightStepKg: 2.5,
      );
      expect(s.weightKg, 60);
    });

    test('missed reps never increase the weight', () {
      final s = WorkoutProgression.suggest(
        planned: _entry(),
        history: [_entry(logged: _sets(3, 7, kg: 60, rir: 2))],
        weightStepKg: 2.5,
      );
      expect(s.weightKg, lessThanOrEqualTo(60));
    });

    test('deload drops weight about 10% and volume about 40%', () {
      final s = WorkoutProgression.suggest(
        planned: _entry(),
        history: [_entry(logged: _sets(3, 10, kg: 100, rir: 2))],
        weightStepKg: 2.5,
        isDeload: true,
      );
      expect(s.weightKg, 90);
      expect(WorkoutProgression.deloadSetsOf(5), 3);
      expect(WorkoutProgression.deloadSetsOf(1), 1);
    });

    test('bodyweight: +1 rep when every set is hit with reserve', () {
      final s = WorkoutProgression.suggest(
        planned: _entry(weightKg: null),
        history: [_entry(weightKg: null, logged: _sets(3, 10, rir: 2))],
        weightStepKg: 2.5,
      );
      expect([s.sets, s.reps], [3, 11]);
    });

    test('bodyweight: at 20 reps an extra set is added instead', () {
      final s = WorkoutProgression.suggest(
        planned: _entry(weightKg: null, reps: 20),
        history: [
          _entry(weightKg: null, reps: 20, logged: _sets(3, 20, rir: 2)),
        ],
        weightStepKg: 2.5,
      );
      expect([s.sets, s.reps], [4, 20]);
    });
  });

  group('CAL-03 calisthenics boundaries', () {
    test('hitTarget needs every working set at or above target', () {
      expect(
        CalisthenicsProgression.hitTarget(
          _entry(weightKg: null, logged: _sets(3, 10)),
        ),
        isTrue,
      );
      expect(
        CalisthenicsProgression.hitTarget(
          _entry(weightKg: null, logged: _sets(3, 9)),
        ),
        isFalse,
      );
      expect(
        CalisthenicsProgression.hitTarget(
          _entry(weightKg: null, logged: _sets(2, 12)),
        ),
        isFalse,
      );
    });

    test('fellShort compares the best set with the minimum', () {
      final entry = _entry(weightKg: null, logged: _sets(3, 5));
      expect(CalisthenicsProgression.fellShort(entry, 6), isTrue);
      expect(CalisthenicsProgression.fellShort(entry, 5), isFalse);
      expect(CalisthenicsProgression.fellShort(entry, 4), isFalse);
    });

    test('gate pass threshold is 80%', () {
      expect(CalisthenicsGatesData.passThreshold, 0.8);
    });
  });

  group('CAL-05 skill program requirements', () {
    test('every skill program has requirements tied to real gate tests', () {
      final gateIds = {for (final t in CalisthenicsGatesData.tests) t.id};
      final problems = <String>[];
      for (final skill in WorkoutExtrasData.skills) {
        if (skill.id == WorkoutExtrasData.firstPullUpId) continue;
        final reqs = WorkoutExtrasData.requirements[skill.id];
        if (reqs == null || reqs.isEmpty) {
          problems.add('${skill.id}: no requirements');
          continue;
        }
        for (final r in reqs) {
          if (!gateIds.contains(r.testId)) {
            problems.add('${skill.id}: unknown test ${r.testId}');
          }
          if (r.minimum <= 0) problems.add('${skill.id}: minimum ${r.minimum}');
        }
        if (!skill.isSkill) problems.add('${skill.id}: not marked as skill');
      }
      expect(problems, isEmpty, reason: problems.join('\n'));
    });
  });

  group('WK-12 challenges catalogue', () {
    test('every challenge is a challenge program with days', () {
      final problems = [
        for (final c in WorkoutExtrasData.challenges)
          if (!c.isChallenge ||
              !c.id.startsWith(WorkoutExtrasData.challengePrefix) ||
              c.days.isEmpty)
            c.id,
      ];
      expect(WorkoutExtrasData.challenges, isNotEmpty);
      expect(problems, isEmpty);
    });
  });

  group('YOGA-02 yoga course week', () {
    ActiveProgramEntry started(int daysAgo) => ActiveProgramEntry(
      id: 'yoga',
      name: 'Yoga',
      level: 'Beginner',
      startedAt: AppDateUtils.addDays(_now, -daysAgo),
      totalWeeks: YogaModuleData.weeks.length,
      daysPerWeek: 3,
    );

    test('a beginner starts in week 1 and advances weekly', () {
      const profile = YogaProfile(startWeek: 1);
      expect(YogaCourseService.weekOf(started(0), _now, profile), 1);
      expect(
        YogaCourseService.weekOf(started(14), _now, profile),
        greaterThanOrEqualTo(2),
      );
    });

    test(
      'experience shifts the start week; result stays within the course',
      () {
        expect(YogaModuleData.startWeekFor('Beginner'), 1);
        expect(YogaModuleData.startWeekFor('Intermediate'), 2);
        expect(YogaModuleData.startWeekFor('Advanced'), 3);
        final week = YogaCourseService.weekOf(
          started(400),
          _now,
          const YogaProfile(startWeek: 3),
        );
        expect(week, inInclusiveRange(1, YogaModuleData.weeks.length));
      },
    );
  });

  group('HAB-03 habit snapshot', () {
    final today = AppDateUtils.dateOnly(DateTime.now());

    test('completion is the average over habits due that day', () {
      final snap = HabitSnapshot.of(
        HabitRecords(
          habits: [_habit('a'), _habit('b')],
          days: [
            _log(today, {'a': 1, 'b': 0}),
          ],
        ),
      );
      expect(snap.completionFor(today), 0.5);
      expect(snap.engagedOn(today), isTrue);
    });

    test('nothing logged gives 0 and not engaged', () {
      final snap = HabitSnapshot.of(
        HabitRecords(habits: [_habit('a')], days: const []),
      );
      expect(snap.completionFor(today), 0);
      expect(snap.engagedOn(today), isFalse);
    });
  });

  group('HAB-04 habit heatmap', () {
    test('builds week rows of 7 and marks a full day', () {
      final today = AppDateUtils.dateOnly(DateTime.now());
      final snap = HabitSnapshot.of(
        HabitRecords(
          habits: [_habit('a')],
          days: [
            for (var i = 0; i < 20; i++)
              _log(AppDateUtils.addDays(today, -i), {'a': 1}),
          ],
        ),
      );
      final data = HabitHeatmapBuilder.build(
        snap,
        accountCreatedAt: AppDateUtils.addDays(today, -27),
      );
      expect(data.weeks, isNotEmpty);
      expect(data.weeks.every((w) => w.length == 7), isTrue);
      final levels = [
        for (final w in data.weeks)
          for (final c in w)
            if (c != null) c.level,
      ];
      expect(levels, contains(HabitHeatmapLevel.full));
    });
  });

  group('REC-03 restore mode', () {
    test('score bands: 0–30 restore, 31–70 steady, 71+ flow', () {
      expect(AppThemeMode.fromFlowScore(0), AppThemeMode.restore);
      expect(AppThemeMode.fromFlowScore(30), AppThemeMode.restore);
      expect(AppThemeMode.fromFlowScore(31), AppThemeMode.steady);
      expect(AppThemeMode.fromFlowScore(70), AppThemeMode.steady);
      expect(AppThemeMode.fromFlowScore(71), AppThemeMode.flow);
    });

    test('a poor night (3 h sleep, low HRV) lands in restore', () {
      final readiness = const FlowReadinessCalculator().readinessOf(
        sleepMinutes: 180,
        hrvMs: 22,
      );
      expect(AppThemeMode.fromFlowScore(readiness), AppThemeMode.restore);
    });
  });

  group('HOME-08 day rollover timing', () {
    test('time until midnight', () {
      expect(
        AppDateUtils.untilNextDay(DateTime(2026, 11, 16, 23, 59, 30)),
        const Duration(seconds: 30),
      );
      expect(
        AppDateUtils.untilNextDay(DateTime(2026, 11, 16)),
        const Duration(hours: 24),
      );
    });
  });

  group('PROF-02 personal info', () {
    Future<EditPersonalInfoViewModel> vm() async {
      final model = EditPersonalInfoViewModel(
        FakeProfileService(),
        ProfileAvatarService(),
      );
      await Future<void>.delayed(Duration.zero);
      return model;
    }

    test('cm ↔ inches and kg ↔ lbs convert and convert back', () async {
      final model = await vm();
      expect(model.heightController.text, '178');
      model.selectHeightUnit(HeightUnit.inches);
      expect(double.parse(model.heightController.text), closeTo(70.08, 0.05));
      model.selectHeightUnit(HeightUnit.cm);
      expect(double.parse(model.heightController.text), closeTo(178, 0.1));
      model.selectWeightUnit(WeightUnit.lbs);
      expect(double.parse(model.weightController.text), closeTo(167.55, 0.1));
      model.selectWeightUnit(WeightUnit.kg);
      expect(double.parse(model.weightController.text), closeTo(76, 0.1));
      model.dispose();
    });

    test('empty, zero, negative and non-numeric values block save', () async {
      final model = await vm();
      expect(model.canSave, isTrue);
      for (final bad in const ['', '0', '-5', 'abc']) {
        model.weightController.text = bad;
        expect(model.canSave, isFalse, reason: 'weight "$bad"');
      }
      model.dispose();
    });

    test('impossible body values are rejected', () async {
      final model = await vm();
      final accepted = <String>[];
      for (final (height, weight) in const [
        ('9000', '76'),
        ('178', '5000'),
        ('5', '76'),
      ]) {
        model.heightController.text = height;
        model.weightController.text = weight;
        if (model.canSave) accepted.add('$height cm / $weight kg');
      }
      expect(accepted, isEmpty, reason: 'accepted: $accepted');
      model.dispose();
    });
  });
}
