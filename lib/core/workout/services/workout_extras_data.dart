import 'package:floww/config/entities/workout_program_entity.dart';
import 'package:floww/core/workout/models/program_goal.dart';
import 'package:floww/core/workout/models/workout_section_kind.dart';

class WorkoutExtrasData {
  WorkoutExtrasData._();

  static const String challengePrefix = 'challenge-';
  static const String calisthenicsPrefix = '${challengePrefix}cal-';

  static bool isCalisthenics(WorkoutProgramEntity program) =>
      program.id.startsWith(calisthenicsPrefix);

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

  static ProgramDayEntry _step(
    int index, {
    required String name,
    required String focus,
    required String goal,
    required int minutes,
    required List<ProgramExerciseEntry> exercises,
  }) => ProgramDayEntry(
    weekday: DateTime.monday + index,
    name: name,
    focus: focus,
    goal: goal,
    durationMinutes: minutes,
    exercises: exercises,
  );

  static WorkoutProgramEntity _progression({
    required String id,
    required String name,
    required String description,
    required ProgramGoal programGoal,
    required List<ProgramDayEntry> steps,
  }) => WorkoutProgramEntity(
    id: id,
    name: name,
    description: description,
    level: ProgramLevel.allLevels.label,
    weeks: 1,
    goal: programGoal,
    kind: ProgramKind.challenge,
    days: steps,
  );

  static final List<WorkoutProgramEntity> calisthenicsChallenges = [
    _progression(
      id: '${calisthenicsPrefix}push-up',
      name: 'Push-up Progression',
      description:
          'Incline, then knees, then the floor. Three steps to clean '
          'push-ups.',
      programGoal: ProgramGoal.strength,
      steps: [
        _step(
          0,
          name: 'Incline push-ups',
          focus: 'Push',
          goal: 'Body in one straight line, chest to the edge on every rep.',
          minutes: 10,
          exercises: [
            _prep('cal-wu-scapular-push-ups'),
            _main('EX-0015', sets: 3, reps: 10, rest: 45),
            _main('EX-0120', sets: 3, reps: 20, rest: 30),
            _cool('cal-wu-doorway-chest-stretch'),
          ],
        ),
        _step(
          1,
          name: 'Knee and negative push-ups',
          focus: 'Push',
          goal: 'Lower slowly for the full 5 seconds, then press back up.',
          minutes: 12,
          exercises: [
            _prep('cal-wu-scapular-push-ups'),
            _main('EX-0017', sets: 3, reps: 10, rest: 60),
            _main('EX-0020', sets: 3, reps: 5, rest: 60),
            _cool('cal-wu-doorway-chest-stretch'),
          ],
        ),
        _step(
          2,
          name: 'Full push-ups',
          focus: 'Push',
          goal: 'Chest to the floor and elbows at about 45° on every rep.',
          minutes: 12,
          exercises: [
            _prep('cal-wu-scapular-push-ups'),
            _main('EX-0027', sets: 4, reps: 8, rest: 60),
            _main('EX-0116', sets: 3, reps: 30, rest: 30),
            _cool('cal-wu-doorway-chest-stretch'),
          ],
        ),
      ],
    ),
    _progression(
      id: '${calisthenicsPrefix}pull-up',
      name: 'Pull-up Progression',
      description: 'From a dead hang to strict pull-ups. You need a bar.',
      programGoal: ProgramGoal.strength,
      steps: [
        _step(
          0,
          name: 'Hang and row',
          focus: 'Pull',
          goal: 'Shoulders pulled down from your ears the whole time.',
          minutes: 10,
          exercises: [
            _prep('cal-wu-shoulder-cars'),
            _main('EX-0066', sets: 3, reps: 20, rest: 60),
            _main('EX-0049', sets: 3, reps: 8, rest: 60),
            _cool('cal-wu-lat-stretch-hang-or-wall'),
          ],
        ),
        _step(
          1,
          name: 'Scapular pulls and negatives',
          focus: 'Pull',
          goal:
              'Lower for 4 seconds with control; stop if the lowering speeds '
              'up.',
          minutes: 12,
          exercises: [
            _prep('cal-wu-shoulder-cars'),
            _main('EX-0075', sets: 3, reps: 6, rest: 60),
            _main('EX-0067', sets: 3, reps: 3, rest: 90),
            _cool('cal-wu-lat-stretch-hang-or-wall'),
          ],
        ),
        _step(
          2,
          name: 'Strict pull-ups',
          focus: 'Pull',
          goal:
              'Chin over the bar without kicking. Use a band if you get '
              'fewer than 3.',
          minutes: 14,
          exercises: [
            _prep('cal-wu-active-hang-scapular-pull-ups'),
            _main('EX-0058', sets: 2, reps: 20, rest: 60),
            _main('EX-0073', sets: 4, reps: 3, rest: 120),
            _cool('cal-wu-lat-stretch-hang-or-wall'),
          ],
        ),
      ],
    ),
    _progression(
      id: '${calisthenicsPrefix}hollow',
      name: 'Plank to Hollow Body',
      description:
          'Build the core that every skill needs, from planks to a '
          'full hollow hold.',
      programGoal: ProgramGoal.home,
      steps: [
        _step(
          0,
          name: 'Planks',
          focus: 'Core',
          goal: 'Squeeze your glutes and keep your lower back flat.',
          minutes: 8,
          exercises: [
            _prep('cal-wu-cat-cow'),
            _main('EX-0115', sets: 3, reps: 30, rest: 30),
            _main('EX-0112', sets: 3, reps: 8, rest: 30),
            _cool('cal-wu-cobra-low-back-friendly-extension'),
          ],
        ),
        _step(
          1,
          name: 'Tuck hollow',
          focus: 'Core',
          goal: 'Lower back pressed into the floor for the whole hold.',
          minutes: 10,
          exercises: [
            _prep('cal-wu-cat-cow'),
            _main('EX-0123', sets: 3, reps: 20, rest: 30),
            _main('EX-0127', sets: 2, reps: 20, rest: 30),
            _cool('cal-wu-cobra-low-back-friendly-extension'),
          ],
        ),
        _step(
          2,
          name: 'Full hollow',
          focus: 'Core',
          goal: 'Arms and legs long and low, without your back lifting.',
          minutes: 10,
          exercises: [
            _prep('cal-wu-hollow-hold'),
            _main('EX-0121', sets: 3, reps: 25, rest: 30),
            _main('EX-0124', sets: 3, reps: 10, rest: 30),
            _cool('cal-wu-cobra-low-back-friendly-extension'),
          ],
        ),
      ],
    ),
    _progression(
      id: '${calisthenicsPrefix}squat',
      name: 'Squat to Pistol',
      description: 'From box squats to single-leg squats, one step at a time.',
      programGoal: ProgramGoal.home,
      steps: [
        _step(
          0,
          name: 'Box squats',
          focus: 'Legs',
          goal: 'Sit back to the box and stand up without using your hands.',
          minutes: 10,
          exercises: [
            _prep('cal-wu-bodyweight-squat-with-2-s-pause'),
            _main('EX-0098', sets: 3, reps: 10, rest: 45),
            _main('EX-0089', sets: 3, reps: 12, rest: 45),
            _cool('cal-wu-couch-stretch-hip-flexor'),
          ],
        ),
        _step(
          1,
          name: 'Slow squats and split squats',
          focus: 'Legs',
          goal: 'Three seconds down, knees tracking over your toes.',
          minutes: 12,
          exercises: [
            _prep('cal-wu-bodyweight-squat-with-2-s-pause'),
            _main('EX-0097', sets: 3, reps: 10, rest: 60),
            _main('EX-0105', sets: 3, reps: 8, rest: 60),
            _cool('cal-wu-couch-stretch-hip-flexor'),
          ],
        ),
        _step(
          2,
          name: 'Single-leg squats',
          focus: 'Legs',
          goal:
              'Control the way down on one leg; the box is there to catch '
              'you.',
          minutes: 14,
          exercises: [
            _prep('cal-wu-ankle-knee-to-wall'),
            _main('EX-0099', sets: 3, reps: 8, rest: 60),
            _main('EX-0096', sets: 3, reps: 5, rest: 90),
            _cool('cal-wu-couch-stretch-hip-flexor'),
          ],
        ),
      ],
    ),
    _progression(
      id: '${calisthenicsPrefix}frogstand',
      name: 'Frogstand Balance',
      description:
          'Your first hand balance, from wrist prep to a full '
          'frogstand.',
      programGoal: ProgramGoal.mobility,
      steps: [
        _step(
          0,
          name: 'Wrist prep and frog lean',
          focus: 'Balance',
          goal: 'Lean only as far as your wrists feel comfortable.',
          minutes: 8,
          exercises: [
            _prep('cal-wu-wrist-circuit-palm-lifts-finger-lifts-rocks'),
            _main('EX-0150', sets: 2, reps: 10, rest: 30),
            _main('EX-0141', sets: 3, reps: 15, rest: 45),
            _cool('cal-wu-wrist-flexor-extensor-stretch'),
          ],
        ),
        _step(
          1,
          name: 'Single-foot lifts',
          focus: 'Balance',
          goal: 'Lift one foot at a time and keep your gaze slightly ahead.',
          minutes: 10,
          exercises: [
            _prep('cal-wu-wrist-circuit-palm-lifts-finger-lifts-rocks'),
            _main('EX-0141', sets: 2, reps: 15, rest: 45),
            _main('EX-0144', sets: 3, reps: 6, rest: 45),
            _cool('cal-wu-wrist-flexor-extensor-stretch'),
          ],
        ),
        _step(
          2,
          name: 'Frogstand hold',
          focus: 'Balance',
          goal: 'Both feet off the floor; put a pillow in front of you.',
          minutes: 10,
          exercises: [
            _prep('cal-wu-wrist-circuit-palm-lifts-finger-lifts-rocks'),
            _main('EX-0142', sets: 4, reps: 10, rest: 60),
            _main('EX-0136', sets: 3, reps: 10, rest: 45),
            _cool('cal-wu-wrist-flexor-extensor-stretch'),
          ],
        ),
      ],
    ),
  ];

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
