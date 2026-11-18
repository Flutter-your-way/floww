import 'package:floww/config/entities/workout_program_entity.dart';
import 'package:floww/core/workout/models/program_goal.dart';
import 'package:floww/core/workout/models/workout_section_kind.dart';

class WorkoutExtrasData {
  WorkoutExtrasData._();

  static const String challengePrefix = 'challenge-';

  static ProgramExerciseEntry _prep(String id) =>
      ProgramExerciseEntry(exerciseId: id, section: WorkoutSectionKind.warmUp);

  static ProgramExerciseEntry _cool(String id) => ProgramExerciseEntry(
    exerciseId: id,
    section: WorkoutSectionKind.coolDown,
  );

  static ProgramExerciseEntry _main(
    String id, {
    int? sets,
    int? reps,
    int? rest,
  }) => ProgramExerciseEntry(
    exerciseId: id,
    section: WorkoutSectionKind.main,
    sets: sets,
    reps: reps,
    restSeconds: rest,
  );

  static WorkoutProgramEntity _challenge({
    required String id,
    required String name,
    required String description,
    required String focus,
    required String goal,
    required int minutes,
    required ProgramGoal programGoal,
    required List<ProgramExerciseEntry> exercises,
  }) => WorkoutProgramEntity(
    id: id,
    name: name,
    description: description,
    level: ProgramLevel.allLevels.label,
    weeks: 1,
    goal: programGoal,
    kind: ProgramKind.challenge,
    days: [
      ProgramDayEntry(
        weekday: DateTime.monday,
        name: name,
        focus: focus,
        goal: goal,
        durationMinutes: minutes,
        exercises: exercises,
      ),
    ],
  );

  static final List<WorkoutProgramEntity> challenges = [
    _challenge(
      id: 'challenge-office-20',
      name: 'Quick 20-min Office Workout',
      description:
          'No kit, no changing room. A full-body circuit you can do next to '
          'your desk.',
      focus: 'Full body',
      goal: 'Keep moving; rest only as long as you need.',
      minutes: 20,
      programGoal: ProgramGoal.home,
      exercises: [
        _prep('cal-wu-easy-march-skipping-or-jumping-jacks'),
        _main('bodyweight-squat', sets: 3, reps: 15, rest: 30),
        _main('push-up', sets: 3, reps: 10, rest: 30),
        _main('glute-bridge', sets: 3, reps: 15, rest: 30),
        _main('plank', sets: 3, reps: 30, rest: 30),
        _cool('hip-flexor-stretch'),
      ],
    ),
    _challenge(
      id: 'challenge-core-10',
      name: '10-min Core Burner',
      description: 'Four core moves, back to back. Short, sharp and done.',
      focus: 'Core',
      goal: 'Brace on every rep and keep your lower back down.',
      minutes: 10,
      programGoal: ProgramGoal.home,
      exercises: [
        _main('dead-bug', sets: 2, reps: 12, rest: 20),
        _main('plank', sets: 2, reps: 40, rest: 20),
        _main('EX-0127', sets: 2, reps: 25, rest: 20),
        _main('mountain-climber', sets: 2, reps: 30, rest: 20),
      ],
    ),
    _challenge(
      id: 'challenge-hiit-15',
      name: '15-min HIIT Sprint',
      description:
          'Work hard, rest briefly, repeat. A quick conditioning hit for '
          'busy days.',
      focus: 'Conditioning',
      goal: 'Hold the same pace from the first round to the last.',
      minutes: 15,
      programGoal: ProgramGoal.cardio,
      exercises: [
        _prep('cal-wu-easy-march-skipping-or-jumping-jacks'),
        _main('burpee', sets: 4, reps: 8, rest: 30),
        _main('mountain-climber', sets: 4, reps: 30, rest: 30),
        _main('bodyweight-squat', sets: 4, reps: 20, rest: 30),
        _cool('hamstring-stretch'),
      ],
    ),
    _challenge(
      id: 'challenge-desk-reset-15',
      name: '15-min Desk Reset',
      description:
          'Undo a day of sitting: hips, hamstrings, shoulders and spine.',
      focus: 'Mobility',
      goal: 'Breathe slowly and ease into each position.',
      minutes: 15,
      programGoal: ProgramGoal.mobility,
      exercises: [
        _main('cal-wu-shoulder-cars', sets: 2, reps: 8, rest: 15),
        _main('cal-wu-hip-circles-90-90-switches', sets: 2, reps: 6, rest: 15),
        _main('hip-flexor-stretch', sets: 2, reps: 40, rest: 15),
        _main('hamstring-stretch', sets: 2, reps: 40, rest: 15),
        _main('downward-dog', sets: 2, reps: 45, rest: 15),
      ],
    ),
    _challenge(
      id: 'challenge-push-squat-100',
      name: '100-Rep Push & Squat',
      description:
          '50 push-ups and 50 squats, split into five rounds. Simple to '
          'count, hard to finish.',
      focus: 'Strength endurance',
      goal: 'Finish all five rounds with clean reps.',
      minutes: 15,
      programGoal: ProgramGoal.home,
      exercises: [
        _prep('cal-wu-easy-march-skipping-or-jumping-jacks'),
        _main('push-up', sets: 5, reps: 10, rest: 45),
        _main('bodyweight-squat', sets: 5, reps: 10, rest: 45),
        _cool('hip-flexor-stretch'),
      ],
    ),
  ];
}
