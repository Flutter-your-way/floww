import 'package:floww/core/safety/models/health_screening.dart';
import 'package:floww/core/calisthenics/services/calisthenics_profile_builder.dart';
import 'package:floww/config/entities/workout_plan_entity.dart';
import 'package:floww/config/entities/workout_session_entity.dart';
import 'package:floww/core/calisthenics/data/generated/cal_calendar_data.dart';
import 'package:floww/core/calisthenics/data/generated/cal_exercises_data.dart';
import 'package:floww/core/calisthenics/data/generated/cal_gates_data.dart';
import 'package:floww/core/calisthenics/data/generated/cal_ladders_data.dart';
import 'package:floww/core/calisthenics/data/generated/cal_programs_data.dart';
import 'package:floww/core/calisthenics/data/generated/cal_routines_data.dart';
import 'package:floww/core/calisthenics/data/generated/cal_screening_data.dart';
import 'package:floww/core/calisthenics/data/generated/cal_sessions_data.dart';
import 'package:floww/core/calisthenics/data/generated/cal_skills_data.dart';
import 'package:floww/core/calisthenics/models/cal_entry_key.dart';
import 'package:floww/core/calisthenics/models/cal_gear.dart';
import 'package:floww/core/calisthenics/models/cal_level.dart';
import 'package:floww/core/calisthenics/models/cal_plan.dart';
import 'package:floww/core/calisthenics/models/cal_program.dart';
import 'package:floww/core/calisthenics/models/cal_taxonomy.dart';
import 'package:floww/core/calisthenics/models/cal_user_state.dart';
import 'package:floww/core/calisthenics/models/calisthenics_profile.dart';
import 'package:floww/core/calisthenics/services/calisthenics_library.dart';
import 'package:floww/core/calisthenics/services/calisthenics_pathways.dart';
import 'package:floww/core/calisthenics/services/calisthenics_placement.dart';
import 'package:floww/core/calisthenics/services/calisthenics_plan_mapper.dart';
import 'package:floww/core/calisthenics/services/calisthenics_progression.dart';
import 'package:floww/core/calisthenics/services/calisthenics_screening.dart';
import 'package:floww/core/calisthenics/services/calisthenics_session_builder.dart';
import 'package:floww/core/calisthenics/services/calisthenics_skill_slots.dart';
import 'package:floww/core/calisthenics/services/calisthenics_weeks.dart';
import 'package:floww/core/workout/models/workout_section_kind.dart';
import 'package:floww/core/workout/models/set_type.dart';
import 'package:floww/core/workout/services/workout_readiness_service.dart';
import 'package:flutter_test/flutter_test.dart';

final DateTime _now = DateTime(2026, 11, 16, 9);

CalUserState _screened({
  bool passed = true,
  Map<String, bool> overrides = const {},
}) => CalUserState(
  screens: {
    for (final screen in CalisthenicsLibrary.screens)
      screen.id: CalScreenResult(
        passed: overrides[screen.id] ?? passed,
        date: _now,
      ),
  },
);

CalisthenicsProfile _profile({
  Map<String, double> results = const {},
  CalUserState? state,
  String? primary,
  String? secondary,
  Set<CalGear>? gear,
  CalAgeBand age = CalAgeBand.adult,
  double? weight,
  double? height,
}) => CalisthenicsProfile(
  gear: gear ?? CalGear.values.toSet(),
  results: results,
  state: state ?? _screened(),
  primarySkill: primary,
  secondarySkill: secondary,
  ageBand: age,
  bodyweightKg: weight,
  heightCm: height,
);

const Map<String, double> _strong = {
  'cal_max_pushups': 45,
  'cal_max_dips': 25,
  'cal_max_pullups': 16,
  'cal_test_weighted_pullup': 30,
  'cal_test_squats': 50,
  'cal_test_pistol': 6,
  'cal_test_plank': 120,
  'cal_test_hollow': 50,
  'cal_test_lsit': 22,
  'cal_test_handstand': 65,
  'cal_test_tuck_lever': 12,
  'cal_test_adv_lever': 9,
  'cal_test_planche_lean': 35,
  'cal_test_tuck_planche': 9,
  'cal_test_muscle_up': 2,
};

CalProgram _program(String id) => CalisthenicsLibrary.program(id)!;

WorkoutPlanEntity _planOf(CalPlannedSession session) => WorkoutPlanEntity(
  id: 'plan',
  date: _now,
  name: session.day.name,
  focus: '',
  goal: '',
  insight: '',
  durationMinutes: session.minutes,
  exercises: [
    for (final item in session.items)
      ?CalisthenicsPlanMapper.entryOf(item, const {}),
  ],
  programId: session.program.courseId,
);

WorkoutSessionEntity _session(
  DateTime date,
  List<WorkoutEntryEntity> exercises,
) => WorkoutSessionEntity(
  id: 's-${date.millisecondsSinceEpoch}',
  workoutId: 'plan',
  name: 'Session',
  date: date,
  status: WorkoutSessionStatus.completed,
  startedAt: date,
  completedAt: date,
  durationSeconds: 3000,
  exercises: exercises,
);

WorkoutEntryEntity _logged(
  WorkoutEntryEntity entry,
  int value, {
  SetForm? form,
  int? pain,
  int? sets,
}) => entry.copyWith(
  sets: [
    for (var index = 0; index < (sets ?? entry.targetSets); index++)
      LoggedSetEntry(
        reps: entry.isTimed ? 0 : value,
        durationSeconds: entry.isTimed ? value : null,
        loggedAt: _now,
        form: form,
        painScore: pain,
      ),
  ],
);

void main() {
  group('CAL-10 generated library matches the handover', () {
    test('counts', () {
      expect(CalExercisesData.all.length, 303);
      expect(CalSkillsData.stages.length, 122);
      expect(CalSkillsData.skills.length, 21);
      expect(CalLaddersData.steps.length, 113);
      expect(CalSessionsData.rows.length, 559);
      expect(CalRoutinesData.steps.length, 543);
      expect(CalProgramsData.all.length, 8);
      expect(CalGatesData.all.length, 15);
      expect(CalScreeningData.screens.length, 13);
      expect(CalScreeningData.locks.length, 21);
    });

    test('QA 1–4: ids unique, every session and stage exercise exists', () {
      final ids = [for (final exercise in CalExercisesData.all) exercise.id];
      expect(ids.toSet().length, ids.length);
      for (final row in CalSessionsData.rows) {
        final exercise = CalisthenicsLibrary.exercise(row.exerciseId);
        expect(exercise, isNotNull, reason: row.exerciseId);
        expect(exercise!.name, row.name);
      }
      for (final stage in CalSkillsData.stages) {
        expect(CalisthenicsLibrary.exercise(stage.exerciseId), isNotNull);
      }
    });

    test('QA 9: every template skill row has a slot', () {
      for (final row in CalSessionsData.rows) {
        if (row.isTemplate && row.block == CalBlock.skill) {
          expect(row.slot, isNotNull, reason: row.exerciseId);
        }
      }
    });

    test('QA 13: every training day has a warm-up and a cooldown', () {
      for (final program in CalProgramsData.all) {
        for (final day in CalisthenicsLibrary.trainingDaysOf(program.id)) {
          final routine = CalisthenicsLibrary.routineOf(program.id, day.index);
          expect(
            routine.any((step) => step.phase == CalRoutinePhase.coolDown),
            isTrue,
            reason: '${program.id} ${day.name}',
          );
          if (!program.isAddOn) {
            expect(
              routine.any((step) => step.phase.isWarmUp),
              isTrue,
              reason: '${program.id} ${day.name}',
            );
          }
        }
      }
    });

    test('QA 14: each placement gate is trained by the program before it', () {
      for (final coverage in CalGatesData.coverage) {
        final rows = [
          for (final row in CalSessionsData.rows)
            if (row.programId == coverage.programId) row.exerciseId,
        ];
        expect(
          coverage.exerciseIds.any(rows.contains),
          isTrue,
          reason: '${coverage.gate} → ${coverage.programId}',
        );
      }
    });

    test('QA 17: progressions never go down a level', () {
      for (final exercise in CalExercisesData.all) {
        final up = CalisthenicsLibrary.progressionOf(exercise.id);
        final from = exercise.minLevel;
        final to = up?.minLevel;
        if (up == null || from == null || to == null) continue;
        expect(to.order >= from.order, isTrue, reason: exercise.id);
      }
    });

    test('QA 6: pull sets ≥ push sets in every template program', () {
      for (final program in CalProgramsData.all) {
        if (!program.isTemplate || program.isAddOn) continue;
        var push = 0;
        var pull = 0;
        for (final row in CalSessionsData.rows) {
          if (row.programId != program.id || !row.isTemplate) continue;
          if (CalisthenicsLibrary.dayOf(program.id, row.day)!.isOptional) {
            continue;
          }
          if (row.pattern == CalPattern.push) push += row.sets;
          if (row.pattern == CalPattern.pull) pull += row.sets;
        }
        expect(pull >= push, isTrue, reason: '${program.id} $pull < $push');
      }
    });

    test('QA 8: Weekly Calendar days are within budget', () {
      for (final day in CalCalendarData.days) {
        expect(day.estMinutes <= day.budgetMinutes, isTrue);
      }
    });
  });

  group('CAL-11 placement', () {
    test('80% threshold rounds up: all 4 Beginner gates needed', () {
      final score = CalisthenicsPlacement.scoreOf(CalLevel.bg, const {
        'cal_max_pushups': 10,
        'cal_max_pullups': 1,
        'cal_test_squats': 20,
      });
      expect(score.counted, 4);
      expect(score.needed, 4);
      expect(score.clears, isFalse);
    });

    test('strong athlete places Advanced and starts AD-01', () {
      expect(CalisthenicsPlacement.levelFor(_strong), CalLevel.ad);
      expect(CalisthenicsPlacement.programFor(CalLevel.ad).id, 'AD-01');
    });

    test('alternative gates count for heavier users', () {
      const Map<String, double> results = {
        'cal_max_pushups': 4,
        'cal_max_pullups': 0,
        'cal_test_squats': 25,
        'cal_test_plank': 35,
        'cal_alt_incline_pushups': 12,
        'cal_alt_inverted_rows': 10,
      };
      expect(CalisthenicsPlacement.levelFor(results), CalLevel.ub);
      expect(
        CalisthenicsPlacement.levelFor(results, useAlt: true),
        CalLevel.bg,
      );
      final heavy = _profile(results: results, weight: 110, height: 175);
      expect(heavy.usesAltGates, isTrue);
      expect(CalisthenicsPlacement.levelOfProfile(heavy), CalLevel.bg);
    });

    test('CB3: manual override allows one level down only', () {
      expect(CalisthenicsPlacement.allowedStarts(CalLevel.bi), [
        CalLevel.bi,
        CalLevel.bg,
      ]);
      expect(CalisthenicsPlacement.allowedStarts(CalLevel.ub), [CalLevel.ub]);
    });
  });

  group('CAL-12 pathways', () {
    const Map<String, double> pass = {
      'cal_max_pushups': 10,
      'cal_max_pullups': 1,
      'cal_test_squats': 20,
      'cal_test_plank': 30,
    };

    test('2a all four gates → BG-01', () {
      final decision = CalisthenicsPathways.afterRetest('UB-01', pass);
      expect([decision.step, decision.programId], ['2a', 'BG-01']);
    });

    test('2b push-ups missed → UB-02 + UB-04', () {
      final decision = CalisthenicsPathways.afterRetest('UB-01', {
        ...pass,
        'cal_max_pushups': 6,
      });
      expect(
        [decision.step, decision.programId, decision.addOnId],
        ['2b', 'UB-02', 'UB-04'],
      );
    });

    test('2c pull-up missed → UB-03 + UB-04', () {
      final decision = CalisthenicsPathways.afterRetest('UB-01', {
        ...pass,
        'cal_max_pullups': 0,
      });
      expect(
        [decision.step, decision.programId, decision.addOnId],
        ['2c', 'UB-03', 'UB-04'],
      );
    });

    test('2d both missed → UB-02 then UB-03, never together', () {
      final first = CalisthenicsPathways.afterRetest('UB-01', {
        ...pass,
        'cal_max_pushups': 6,
        'cal_max_pullups': 0,
      });
      expect([first.programId, first.queuedProgramId], ['UB-02', 'UB-03']);
      final second = CalisthenicsPathways.afterRetest(
        'UB-02',
        pass,
        queuedProgramId: first.queuedProgramId,
      );
      expect([second.step, second.programId], ['2d', 'UB-03']);
    });

    test('2e only squat or plank missed → repeat UB-01 weeks 3–8 alone', () {
      final decision = CalisthenicsPathways.afterRetest('UB-01', {
        ...pass,
        'cal_test_plank': 20,
      });
      expect(
        [
          decision.step,
          decision.programId,
          decision.startWeek,
          decision.addOnId,
        ],
        ['2e', 'UB-01', 3, null],
      );
    });

    test('missed gate repeats the last 4 weeks', () {
      final bg = CalisthenicsPathways.afterRetest('BG-01', pass);
      expect([bg.programId, bg.startWeek], ['BG-01', 5]);
      final bi = CalisthenicsPathways.afterRetest('BI-01', pass);
      expect([bi.programId, bi.startWeek], ['BI-01', 9]);
    });

    test('cleared gates move up; AD-01 rotates skills', () {
      expect(
        CalisthenicsPathways.afterRetest('IA-01', _strong).programId,
        'AD-01',
      );
      final ad = CalisthenicsPathways.afterRetest('AD-01', _strong);
      expect([ad.programId, ad.rotatesSkills], ['AD-01', true]);
    });
  });

  group('CAL-13 screening lock map', () {
    test('CB5: failed S3 keeps back lever at stage 1 and hides the flag', () {
      final profile = _profile(state: _screened(overrides: {'S3': false}));
      expect(CalisthenicsScreening.accessOf('SK-BL', profile).maxStage, 1);
      expect(CalisthenicsScreening.accessOf('SK-HF', profile).hidden, isTrue);
      expect(CalisthenicsScreening.accessOf('SK-MU', profile).maxStage, 1);
    });

    test('pending wrist screen swaps the HS1 slot for wrist prep', () {
      final profile = _profile(state: CalUserState.empty);
      final access = CalisthenicsScreening.accessOf('SK-HS1', profile);
      expect(access.replacementId, 'EX-0254');
      expect(access.blockers, contains('S1'));
    });

    test('failed S0 restricts the whole program', () {
      final profile = _profile(state: _screened(overrides: {'S0': false}));
      final session = CalisthenicsSessionBuilder.build(
        program: _program('BI-01'),
        day: CalisthenicsLibrary.trainingDaysOf('BI-01').first,
        week: 1,
        profile: profile,
      );
      expect(session.isRestricted, isTrue);
      expect(
        session.mainItems.every(
          (item) =>
              item.block == CalBlock.prehab ||
              item.block == CalBlock.conditioning ||
              item.block == CalBlock.mobility,
        ),
        isTrue,
      );
    });

    test('health check part B fails S8 and S9 from the answers', () {
      final answers = {
        for (final id in HealthScreening.partAIds) id: HealthScreening.no,
        HealthScreening.calisthenicsRisksId: [HealthScreening.neckIssue],
      };
      final profile = CalisthenicsProfileBuilder.profileOf(answers);
      expect(
        CalisthenicsScreening.statusOf(CalisthenicsScreening.neck, profile),
        CalScreenStatus.failed,
      );
      expect(
        CalisthenicsScreening.statusOf(
          CalisthenicsScreening.inversion,
          profile,
        ),
        CalScreenStatus.passed,
      );
      expect(CalisthenicsScreening.isRestricted(profile), isFalse);
    });

    test('a heart condition in part A restricts calisthenics', () {
      final profile = CalisthenicsProfileBuilder.profileOf({
        for (final id in HealthScreening.partAIds) id: HealthScreening.no,
        HealthScreening.heartId: HealthScreening.yes,
        HealthScreening.heartTypeId: HealthScreening.heartConditionOption,
        HealthScreening.calisthenicsRisksId: [HealthScreening.noneOption],
      });
      expect(CalisthenicsScreening.isRestricted(profile), isTrue);
    });

    test('failed hinge screen removes Nordic curls', () {
      final profile = _profile(state: _screened(overrides: {'S5': false}));
      final session = CalisthenicsSessionBuilder.build(
        program: _program('BI-01'),
        day: CalisthenicsLibrary.trainingDaysOf('BI-01')[1],
        week: 3,
        profile: profile,
      );
      expect(
        session.mainItems.any(
          (item) => item.name.toLowerCase().contains('nordic'),
        ),
        isFalse,
      );
    });
  });

  group('CAL-14 skill slots respect the weekly caps', () {
    test('every primary/secondary pair stays inside the caps', () {
      final problems = <String>[];
      final skills = [
        for (final skill in CalisthenicsLibrary.skills)
          if (CalisthenicsSkillSlots.isSlotEligible(skill.id)) skill.id,
      ];
      for (final program in CalisthenicsLibrary.programs) {
        if (!program.isTemplate) continue;
        final caps = CalisthenicsLibrary.capsOf(program.level);
        for (final primary in skills) {
          for (final week in [1, 7]) {
            final profile = _profile(
              results: _strong,
              primary: primary,
              secondary: primary == 'SK-FL' ? 'SK-PL' : 'SK-FL',
            );
            final choices = CalisthenicsSkillSlots.planWeek(
              program,
              week,
              profile,
            );
            final tagDays = <CalLoadTag, Set<int>>{};
            final saByDay = <int, Set<String>>{};
            for (final entry in choices.entries) {
              if (entry.value.isDropped) continue;
              final day = CalisthenicsLibrary.dayOf(
                program.id,
                int.parse(entry.key.split('-').first),
              )!;
              for (final tag in entry.value.tags) {
                tagDays.putIfAbsent(tag, () => {}).add(day.weekday);
              }
              if (entry.value.tags.contains(CalLoadTag.sa)) {
                saByDay
                    .putIfAbsent(day.weekday, () => {})
                    .add(entry.value.skillId ?? entry.value.exerciseId);
              }
            }
            for (final tag in tagDays.keys) {
              if (!tag.isCapped) continue;
              if (tagDays[tag]!.length > caps.daysFor(tag)) {
                problems.add('${program.id} $primary w$week ${tag.code} cap');
              }
              if (tag.blocksConsecutiveDays &&
                  tagDays[tag]!.any((d) => tagDays[tag]!.contains(d + 1))) {
                problems.add('${program.id} $primary w$week ${tag.code} b2b');
              }
            }
            for (final skills in saByDay.values) {
              if (skills.length > caps.straightArmPerDay) {
                problems.add('${program.id} $primary w$week SA per day');
              }
            }
          }
        }
      }
      expect(problems, isEmpty, reason: problems.take(10).join('\n'));
    });

    test('primary skill takes two slots, on different days', () {
      final profile = _profile(results: _strong, primary: 'SK-PL');
      final choices = CalisthenicsSkillSlots.planWeek(
        _program('BI-01'),
        1,
        profile,
      );
      final days = {
        for (final entry in choices.entries)
          if (entry.value.skillId == 'SK-PL') entry.key.split('-').first,
      };
      expect(days.length, 2);
    });

    test('muscle-up slot is skipped below 10 strict pull-ups', () {
      final profile = _profile(results: {..._strong, 'cal_max_pullups': 8});
      final choices = CalisthenicsSkillSlots.planWeek(
        _program('IA-01'),
        1,
        profile,
      );
      final muscleUp = choices.values.where(
        (choice) => choice.exerciseId == 'EX-0237',
      );
      expect(muscleUp.every((choice) => choice.isDropped), isTrue);
    });
  });

  group('CAL-15 session builder', () {
    test('order: warm-up, Prehab → Power → Skill → strength, cooldown', () {
      final session = CalisthenicsSessionBuilder.build(
        program: _program('BI-01'),
        day: CalisthenicsLibrary.trainingDaysOf('BI-01')[3],
        week: 1,
        profile: _profile(results: _strong),
      );
      final kinds = [for (final item in session.items) item.kind];
      expect(kinds.first, CalItemKind.warmUp);
      expect(kinds.last, CalItemKind.coolDown);
      final ranks = [
        for (final item in session.mainItems)
          switch (item.block) {
            CalBlock.prehab => 0,
            CalBlock.power => 1,
            CalBlock.skill => 2,
            _ => 3,
          },
      ];
      expect(ranks, [...ranks]..sort());
    });

    test('template sets follow the periodization multiplier', () {
      final program = _program('UB-01');
      final day = CalisthenicsLibrary.trainingDaysOf('UB-01').first;
      final deload = CalisthenicsSessionBuilder.build(
        program: program,
        day: day,
        week: 8,
        profile: _profile(),
      );
      final build = CalisthenicsSessionBuilder.build(
        program: program,
        day: day,
        week: 3,
        profile: _profile(),
      );
      int hard(CalPlannedSession s) =>
          s.mainItems.fold(0, (sum, item) => sum + item.hardSets);
      expect(hard(deload) < hard(build), isTrue);
    });

    test('UB-02 stacks UB-04 on Mon and Fri with one combined cooldown', () {
      final program = _program('UB-02');
      final monday = CalisthenicsLibrary.trainingDaysOf('UB-02').first;
      final session = CalisthenicsSessionBuilder.build(
        program: program,
        day: monday,
        week: 1,
        profile: _profile(),
        addOn: _program('UB-04'),
      );
      expect(
        session.mainItems.any((item) => item.programId == 'UB-04'),
        isTrue,
      );
      final cool = [
        for (final item in session.items)
          if (item.kind == CalItemKind.coolDown) item.exerciseId,
      ];
      expect(cool.toSet().length, cool.length);
      expect(cool.last, contains('breathing'));
      final wednesday = CalisthenicsLibrary.trainingDaysOf('UB-02')[1];
      final plain = CalisthenicsSessionBuilder.build(
        program: program,
        day: wednesday,
        week: 1,
        profile: _profile(),
        addOn: _program('UB-04'),
      );
      expect(plain.addOn, isNull);
    });

    test('UB-02 week 12 Friday holds the final push-up test', () {
      final session = CalisthenicsSessionBuilder.build(
        program: _program('UB-02'),
        day: CalisthenicsLibrary.trainingDaysOf('UB-02')[2],
        week: 12,
        profile: _profile(),
      );
      expect(
        session.mainItems.any((item) => item.exerciseId == 'EX-0248'),
        isTrue,
      );
    });

    test('template sessions fit the Weekly Calendar budget', () {
      for (final calendar in CalCalendarData.days) {
        final program = _program(calendar.programId);
        final day = CalisthenicsLibrary.dayOf(program.id, calendar.day)!;
        if (day.isOptional) continue;
        final session = CalisthenicsSessionBuilder.build(
          program: program,
          day: day,
          week: 7,
          profile: _profile(results: _strong),
        );
        expect(
          session.minutes <= calendar.budgetMinutes,
          isTrue,
          reason: '${program.id} ${day.name} ${session.minutes}',
        );
      }
    });

    test(
      'CB15: older adults get the extra raise and step-ups instead of jumps',
      () {
        final session = CalisthenicsSessionBuilder.build(
          program: _program('BI-01'),
          day: CalisthenicsLibrary.trainingDaysOf('BI-01')[3],
          week: 1,
          profile: _profile(results: _strong, age: CalAgeBand.older),
        );
        expect(
          session.items.first.exerciseId,
          CalisthenicsSessionBuilder.olderRaise.id,
        );
        expect(
          CalisthenicsSessionBuilder.restFor(
            90,
            older: true,
            heavyMainLift: false,
          ),
          CalisthenicsSessionBuilder.olderRest,
        );
        expect(
          session.mainItems.any(
            (item) => item.name.toLowerCase().contains('box jump'),
          ),
          isFalse,
        );
      },
    );
  });

  group('CAL-16 progression rules', () {
    final profile = _profile(results: _strong);
    final session = CalisthenicsSessionBuilder.build(
      program: _program('UB-01'),
      day: CalisthenicsLibrary.trainingDaysOf('UB-01').first,
      week: 3,
      profile: profile,
    );
    final plan = _planOf(session);
    final pushUp = plan.exercises.firstWhere(
      (entry) => entry.exerciseId == 'EX-0015',
    );
    final key = CalEntryKey.parse(pushUp.id)!;
    final range = CalisthenicsProgression.rangeOf(key, pushUp.exerciseId);

    WorkoutEntryEntity adapted(List<WorkoutSessionEntity> history) =>
        CalisthenicsProgression.adapt(
          plan,
          history: history,
          catalog: const {},
          profile: profile,
          readiness: WorkoutReadiness.normal,
        ).exercises.firstWhere((entry) => entry.id.startsWith(key.prefix));

    test('CB8 rule 1: top of range twice with clean form advances', () {
      final history = [
        _session(_now.subtract(const Duration(days: 2)), [
          _logged(pushUp, range.max, form: SetForm.clean),
        ]),
        _session(_now.subtract(const Duration(days: 4)), [
          _logged(pushUp, range.max, form: SetForm.clean),
        ]),
      ];
      final next = adapted(history);
      expect(next.exerciseId, CalisthenicsLibrary.progressionOf('EX-0015')!.id);
    });

    test('rule 2: hit the target but not the top adds a rep', () {
      final history = [
        _session(_now.subtract(const Duration(days: 2)), [
          _logged(pushUp, pushUp.targetReps),
        ]),
      ];
      final next = adapted(history);
      expect(next.exerciseId, 'EX-0015');
      expect(next.targetReps, pushUp.targetReps + 1);
    });

    test('rule 3: form broke before the minimum twice regresses', () {
      final history = [
        _session(_now.subtract(const Duration(days: 2)), [
          _logged(pushUp, range.min - 2, form: SetForm.broke),
        ]),
        _session(_now.subtract(const Duration(days: 4)), [
          _logged(pushUp, range.min - 2, form: SetForm.broke),
        ]),
      ];
      final next = adapted(history);
      expect(next.exerciseId, CalisthenicsLibrary.regressionOf('EX-0015')!.id);
    });

    test(
      'CB9 rule 38: clean fatigue misses drop a set, the third regresses',
      () {
        WorkoutEntryEntity after(int misses) => adapted([
          for (var index = 0; index < misses; index++)
            _session(_now.subtract(Duration(days: 2 + index * 2)), [
              _logged(pushUp, range.min - 1, form: SetForm.clean),
            ]),
        ]);
        final twice = after(2);
        expect(twice.exerciseId, 'EX-0015');
        expect(twice.targetSets, pushUp.targetSets - 1);
        final thrice = after(3);
        expect(
          thrice.exerciseId,
          CalisthenicsLibrary.regressionOf('EX-0015')!.id,
        );
      },
    );

    test(
      'CB10 CB11 rule 4: pain 3–4 regresses one stage, pain ≥5 two stages',
      () {
        final sore = adapted([
          _session(_now.subtract(const Duration(days: 2)), [
            _logged(pushUp, range.max, pain: 3),
          ]),
        ]);
        expect(
          sore.exerciseId,
          CalisthenicsLibrary.regressionOf('EX-0015')!.id,
        );
        final hurt = adapted([
          _session(_now.subtract(const Duration(days: 2)), [
            _logged(pushUp, range.max, pain: 6),
          ]),
        ]);
        final one = CalisthenicsLibrary.regressionOf('EX-0015')!.id;
        final two = CalisthenicsLibrary.regressionOf(one)?.id ?? one;
        expect(hurt.exerciseId, two);
      },
    );

    test('CB14 rule 5: 10+ days off steps back with 70% volume', () {
      final next = adapted([
        _session(_now.subtract(const Duration(days: 12)), [
          _logged(pushUp, pushUp.targetReps),
        ]),
      ]);
      expect(next.exerciseId, CalisthenicsLibrary.regressionOf('EX-0015')!.id);
      expect(next.targetSets <= (pushUp.targetSets * 0.7).round(), isTrue);
    });

    test('CB30: 30 days off steps back 2 stages at 60% volume', () {
      final next = adapted([
        _session(_now.subtract(const Duration(days: 30)), [
          _logged(pushUp, pushUp.targetReps),
        ]),
      ]);
      final one = CalisthenicsLibrary.regressionOf('EX-0015')!.id;
      final two = CalisthenicsLibrary.regressionOf(one)?.id ?? one;
      expect(next.exerciseId, two);
      expect(next.targetSets <= (pushUp.targetSets * 0.6).round(), isTrue);
    });

    test('rule 18: first Nordic exposure starts with at most 2 sets', () {
      final bi = CalisthenicsSessionBuilder.build(
        program: _program('BI-01'),
        day: CalisthenicsLibrary.trainingDaysOf('BI-01')[1],
        week: 6,
        profile: profile,
      );
      final biPlan = _planOf(bi);
      final result = CalisthenicsProgression.adapt(
        biPlan,
        history: const [],
        catalog: const {},
        profile: profile,
        readiness: WorkoutReadiness.normal,
      );
      final nordic = result.exercises.where(
        (entry) => entry.name.toLowerCase().contains('nordic'),
      );
      expect(nordic, isNotEmpty);
      expect(nordic.every((entry) => entry.targetSets <= 2), isTrue);
    });

    test('rule 19: weighted pull-ups start at +5% or +10% bodyweight', () {
      final ia = CalisthenicsSessionBuilder.build(
        program: _program('IA-01'),
        day: CalisthenicsLibrary.trainingDaysOf('IA-01').first,
        week: 1,
        profile: profile,
      );
      final heavy = _profile(results: _strong, weight: 80);
      final result = CalisthenicsProgression.adapt(
        _planOf(ia),
        history: const [],
        catalog: const {},
        profile: heavy,
        readiness: WorkoutReadiness.normal,
      );
      final weighted = result.exercises.firstWhere(
        (entry) => entry.name.toLowerCase().startsWith('weighted pull'),
      );
      expect(weighted.targetWeightKg, 8);
    });
  });

  group('beta cases CB4 CB12 CB26 CB28', () {
    test('CB4: a UB user picking Planche gets no planche work', () {
      final profile = _profile(
        results: const {'cal_max_pushups': 5},
        primary: 'SK-PL',
      );
      final readiness = CalisthenicsSkillSlots.readinessOf(
        'SK-PL',
        profile.latestResults,
      );
      expect(readiness.ready, isFalse);
      expect(readiness.missing, isNotEmpty);
      for (final week in [1, 4, 8]) {
        final slots = CalisthenicsSkillSlots.planWeek(
          _program('UB-01'),
          week,
          profile,
        );
        expect(
          slots.values.where((choice) => choice.skillId == 'SK-PL'),
          isEmpty,
        );
      }
    });

    test('CB12: a missed UB-02 standard repeats the week', () {
      final program = _program('UB-02');
      final days = CalisthenicsLibrary.trainingDaysOf('UB-02');
      final row = CalisthenicsLibrary.rowsOf('UB-02', days.first.index, 3)[0];
      expect(row.block, CalBlock.strength);
      WorkoutEntryEntity entry(int day) => WorkoutEntryEntity(
        id: CalEntryKey(
          programCode: program.code,
          day: day,
          week: 3,
          kind: CalItemKind.main,
          seq: 0,
        ).idFor(row.exerciseId),
        exerciseId: row.exerciseId,
        name: row.name,
        section: WorkoutSectionKind.main,
        targetSets: 2,
        targetReps: 10,
        restSeconds: 90,
        repsInReserve: 2,
        met: 4,
        muscleShares: const {},
      );
      final start = DateTime(2026, 11, 1);
      List<WorkoutSessionEntity> pass(int reps) => [
        for (var index = 0; index < days.length; index++)
          _session(start.add(Duration(days: index * 2)), [
            _logged(entry(days[index].index), reps),
          ]),
      ];
      expect(CalisthenicsWeeks.weekOf(program, pass(6), since: start), 1);
      expect(CalisthenicsWeeks.weekOf(program, pass(10), since: start), 2);
    });

    test('CB26: wrist pain 5 flags S7 and moves wrist skills to fists', () {
      final profile = CalisthenicsProfileBuilder.profileOf({
        CalisthenicsProfileBuilder.sharedPainKey: ['Wrist'],
        'pain_wrist': 5,
      });
      expect(profile.painJoints, {'Wrist'});
      expect(
        CalisthenicsScreening.statusOf(CalisthenicsScreening.pain, profile),
        CalScreenStatus.failed,
      );
      expect(
        CalisthenicsScreening.accessOf('SK-FS', profile).note,
        contains('fists or parallettes'),
      );
      expect(
        CalisthenicsScreening.pendingOf(profile).map((screen) => screen.id),
        contains(CalisthenicsScreening.wrist),
      );
    });

    test('CB28: without a vest no session asks for weighted work', () {
      final gear = CalGear.values.toSet()..remove(CalGear.weightVest);
      final profile = _profile(results: _strong, gear: gear);
      for (final program in CalisthenicsLibrary.programs) {
        if (program.isAddOn) continue;
        for (var week = 1; week <= program.weeks; week++) {
          for (final day in CalisthenicsLibrary.trainingDaysOf(program.id)) {
            final session = CalisthenicsSessionBuilder.build(
              program: program,
              day: day,
              week: week,
              profile: profile,
            );
            for (final item in session.mainItems) {
              final exercise = CalisthenicsLibrary.exercise(item.exerciseId);
              if (exercise == null || item.equipmentNeeded) continue;
              expect(
                exercise.fitsGear(gear),
                isTrue,
                reason: '${program.id} w$week ${item.name}',
              );
            }
          }
        }
      }
    });
  });
}
