import 'dart:math' as math;

import 'package:floww/config/entities/workout_exercise_entity.dart';
import 'package:floww/config/entities/workout_program_entity.dart';
import 'package:floww/core/calisthenics/models/cal_gear.dart';
import 'package:floww/core/calisthenics/services/calisthenics_profile_builder.dart';
import 'package:floww/core/gym/models/gym_profile.dart';
import 'package:floww/core/gym/models/gym_taxonomy.dart';
import 'package:floww/core/gym/services/gym_library.dart';
import 'package:floww/core/workout/models/custom_exercise.dart';
import 'package:floww/core/workout/models/custom_plan.dart';
import 'package:floww/core/workout/models/program_goal.dart';
import 'package:floww/core/workout/models/set_type.dart';
import 'package:floww/core/workout/models/workout_day_request.dart';
import 'package:floww/core/workout/models/workout_discipline.dart';
import 'package:floww/core/workout/models/workout_exercise_request.dart';
import 'package:floww/core/workout/models/workout_plan_request.dart';
import 'package:floww/core/workout/models/workout_section_kind.dart';
import 'package:floww/core/workout/services/custom_exercise_finder.dart';
import 'package:floww/core/workout/services/custom_exercise_pool.dart';
import 'package:floww/core/workout/services/joint_safety.dart';
import 'package:floww/core/workout/services/workout_firestore.dart';
import 'package:floww/core/yoga/services/yoga_class_builder.dart';
import 'package:floww/core/yoga/services/yoga_course_service.dart';

typedef _Dose = ({int sets, int reps, int rest});

class CustomPlanBuilder {
  CustomPlanBuilder({
    required this.request,
    required this.days,
    required GymProfile profile,
    required this.answers,
    required this.goal,
    required this.style,
    required List<ExerciseCatalogEntry> catalog,
  }) : _asked = profile,
       _profile = profile.copyWith(
         level: request.wantedLevel ?? profile.level,
         painJoints: {
           ...profile.painJoints,
           ...JointSafety.jointsIn(request.avoid),
         },
       ) {
    final all = {
      false: CustomExercisePool.gym(_profile),
      true: CustomExercisePool.bodyweight(_profile, _gear),
    };
    _pools = {
      for (final MapEntry(:key, :value) in all.entries)
        key: [
          for (final item in value)
            if (!request.avoid.any(
              (term) => CustomExerciseFinder.isAvoided(item, term),
            ))
              item,
        ],
    };
    final library = CustomExercisePool.library;
    _avoided = [
      for (final term in request.avoid)
        if (JointSafety.isJoint(term) ||
            library.any((item) => CustomExerciseFinder.isAvoided(item, term)))
          term,
    ];
    _finder = CustomExerciseFinder(
      pool: _pools[_isBodyweight]!,
      catalog: catalog,
    );
  }

  static const String programId = 'wave-custom-plan';
  static const String programName = 'Your Custom Plan';
  static const int weeks = 8;
  static const int _defaultMinutes = 60;
  static const int _minutesPerSet = 3;
  static const int _minMinutes = 10;
  static const int _leastExercises = 3;
  static const int _yogaClassMinutes = 45;
  static const int _maxCount = 9;
  static const int _leastSeconds = 20;
  static const String _back = 'Back';
  static const List<(int, int)> _countByMinutes = [
    (20, 3),
    (30, 4),
    (45, 5),
    (60, 6),
    (75, 7),
    (90, 8),
  ];
  static const Map<String, List<String>> _shareNames = {
    'Quads': ['Quadriceps'],
    'Hamstrings & glutes': ['Hamstrings', 'Glutes'],
    'Rear delts': ['Shoulders'],
    'Lower back': ['Back'],
  };
  static const Map<ProgramGoal, (_Dose, _Dose)> _doses = {
    ProgramGoal.strength: (
      (sets: 5, reps: 5, rest: 180),
      (sets: 3, reps: 8, rest: 90),
    ),
    ProgramGoal.muscle: (
      (sets: 4, reps: 10, rest: 90),
      (sets: 3, reps: 12, rest: 60),
    ),
    ProgramGoal.fatLoss: (
      (sets: 3, reps: 12, rest: 45),
      (sets: 3, reps: 15, rest: 45),
    ),
    ProgramGoal.cardio: (
      (sets: 3, reps: 15, rest: 30),
      (sets: 3, reps: 20, rest: 30),
    ),
  };

  final WorkoutPlanRequest request;
  final List<WorkoutDayRequest> days;
  final Map<String, dynamic> answers;
  final ProgramGoal goal;
  final WorkoutDiscipline style;
  final GymProfile _asked;
  final GymProfile _profile;
  late final Map<bool, List<CustomExercise>> _pools;
  late final List<String> _avoided;
  late final CustomExerciseFinder _finder;
  final Set<String> _usedInWeek = {};
  final Set<String> _straining = {};
  final Set<String> _demanding = {};

  bool get _isBodyweight =>
      style == WorkoutDiscipline.calisthenics || request.hasNoEquipment;

  Set<CalGear> get _gear {
    if (request.hasNoEquipment) return const {};
    final owned = CalisthenicsProfileBuilder.profileOf(answers).gear;
    if (owned.isNotEmpty ||
        WorkoutDiscipline.fromAnswers(answers) ==
                WorkoutDiscipline.calisthenics &&
            answers.containsKey(CalisthenicsProfileBuilder.equipmentKey)) {
      return owned;
    }
    final isAtHome =
        _asked.gymType == GymType.home ||
        request.equipment == GymType.home.label;
    return isAtHome ? const {} : CustomExercisePool.gymGear;
  }

  bool get _lacksBar =>
      _isBodyweight &&
      days.any((day) => day.muscles.contains(_back)) &&
      !_pools[true]!.any((item) => item.muscle == _back);

  static int countFor(int minutes) {
    for (final (limit, count) in _countByMinutes) {
      if (minutes <= limit) return count;
    }
    return _maxCount;
  }

  CustomPlan build() {
    final built = [for (final (index, day) in days.indexed) _dayOf(day, index)];
    final length = request.planDays > 0
        ? request.planDays
        : weeks * DateTime.daysPerWeek;
    return CustomPlan(
      program: WorkoutProgramEntity(
        id: programId,
        name: programName,
        description:
            'Built with WAVE around the days you chose: '
            '${[for (final day in days) day.label].join(', ')}.',
        level: _profile.level.experience,
        weeks: (length / DateTime.daysPerWeek).ceil(),
        lengthDays: length,
        goal: goal,
        isCustom: true,
        days: built,
      ),
      newExercises: [..._finder.created.values],
      notes: _notes,
      avoided: _avoided,
    );
  }

  List<String> get _notes => [
    if (request.wantedLevel case final wanted?
        when wanted.order > _asked.level.order &&
            wanted.experience != _asked.level.experience)
      'You asked for ${request.level}. Your tested level is '
          '${_asked.level.experience}, so start light and stop a set when '
          'your form slips.',
    if (_straining.isNotEmpty)
      '${_straining.join(', ')} can load a joint you reported pain in. Stop '
          'if it hurts.',
    if (_demanding.isNotEmpty)
      '${_demanding.join(', ')} ${_demanding.length == 1 ? 'is' : 'are'} '
          'above your tested level. Start light and stop a set when your form '
          'slips.',
    if (_lacksBar)
      'Without a bar or bands there are no rows or pull-ups, so your back '
          'gets floor exercises.',
    if (_finder.created.isNotEmpty)
      '${[for (final entry in _finder.created.values) entry.name].join(', ')} '
          '${_finder.created.length == 1 ? 'is' : 'are'} not in the exercise '
          'library, so approving adds '
          '${_finder.created.length == 1 ? 'it' : 'them'} to your own '
          'exercises.',
    for (final term in request.avoid)
      if (!_avoided.contains(term))
        'WAVE could not match "$term" to any exercise. Check the days before '
            'you approve.',
    if (days.length == DateTime.daysPerWeek)
      'This week has no full rest day. Tell WAVE if you need an easier day.',
  ];

  ProgramDayEntry _dayOf(WorkoutDayRequest day, int index) {
    final asked = day.minutes > 0 ? day.minutes : request.sessionMinutes;
    final minutes = asked > 0
        ? asked
        : _asked.sessionMinutes ??
              (day.isYoga ? _yogaClassMinutes : _defaultMinutes);
    final yogaMinutes = !day.hasYoga
        ? 0
        : day.isYoga && day.exercises.isEmpty
        ? minutes
        : minutes ~/ (day.focuses.length + (day.isYoga ? 1 : 0));
    final strength = day.isYoga && day.exercises.isEmpty
        ? const <ProgramExerciseEntry>[]
        : _strengthOf(day, minutes - yogaMinutes);
    final entries = [
      ...strength,
      if (day.hasYoga && (strength.isEmpty || !day.onlyThese))
        ..._yogaOf(yogaMinutes, index, isClass: strength.isEmpty),
    ];
    if (entries.isEmpty) {
      throw WorkoutException(
        'Nothing is left for ${day.label} after what you asked to avoid.',
      );
    }
    return ProgramDayEntry(
      weekday: day.weekday,
      name: day.label,
      focus: day.label,
      goal: 'Your ${day.label.toLowerCase()} day',
      durationMinutes: asked == 0 && day.onlyThese
          ? _estimateOf(entries)
          : minutes,
      exercises: entries,
    );
  }

  bool _isAboveLevel(CustomExercise exercise) {
    final gym = GymLibrary.exercise(exercise.id);
    return gym != null && !_profile.level.isAtLeast(gym.minLevel);
  }

  static int _estimateOf(List<ProgramExerciseEntry> entries) => math.max(
    _minMinutes,
    entries.fold(0, (total, entry) => total + (entry.sets ?? 1)) *
        _minutesPerSet,
  );

  List<ProgramExerciseEntry> _strengthOf(WorkoutDayRequest day, int minutes) {
    final muscles = day.muscles;
    final entries = <ProgramExerciseEntry>[];
    final picked = <CustomExercise>[];
    for (final named in day.exercises) {
      final exercise = _finder.named(named, muscles);
      if (picked.any((item) => item.id == exercise.id)) continue;
      if (JointSafety.loads(exercise.entry, _profile.painJoints)) {
        _straining.add(exercise.entry.name);
      }
      if (_isAboveLevel(exercise)) _demanding.add(exercise.entry.name);
      picked.add(exercise);
      _usedInWeek.add(exercise.id);
      entries.add(_entryOf(exercise, named));
    }
    if (day.onlyThese && picked.isNotEmpty) return entries;
    final count = request.exercisesPerDay > 0
        ? request.exercisesPerDay
        : countFor(minutes);
    final added = _fill(
      muscles,
      count,
      _pools[_isBodyweight || day.isCalisthenics]!,
      picked,
    );
    return [...entries, for (final exercise in added) _entryOf(exercise)];
  }

  List<CustomExercise> _fill(
    List<String> muscles,
    int count,
    List<CustomExercise> pool,
    List<CustomExercise> named,
  ) {
    final picked = [...named];
    bool isFree(CustomExercise exercise) =>
        !picked.any((item) => item.id == exercise.id);
    bool isVaried(CustomExercise exercise) =>
        !picked.any((item) => item.variety == exercise.variety);
    void add(List<CustomExercise> options) {
      final free = options.where(isFree).toList();
      if (free.isEmpty) return;
      final fresh = free.where((item) => !_usedInWeek.contains(item.id));
      final choice =
          fresh.where(isVaried).firstOrNull ??
          free.where(isVaried).firstOrNull ??
          fresh.firstOrNull ??
          free.first;
      picked.add(choice);
      _usedInWeek.add(choice.id);
    }

    final covered = [for (final item in named) item.muscle];
    final wanted = [
      for (final muscle in muscles)
        if (!covered.remove(muscle)) muscle,
      ...muscles,
      if (request.exercisesPerDay > 0) ...muscles,
    ];
    for (final muscle in wanted) {
      if (picked.length >= count) break;
      add([
        for (final item in pool)
          if (item.muscle == muscle) item,
      ]);
    }
    final least = math.min(count, _leastExercises);
    for (final muscle in {...muscles}) {
      if (picked.length >= least) break;
      final options = _byShare(pool, _shareNames[muscle] ?? [muscle]);
      for (var tries = picked.length; tries < least; tries++) {
        add(options);
      }
    }
    return picked.sublist(named.length);
  }

  static List<CustomExercise> _byShare(
    List<CustomExercise> pool,
    List<String> names,
  ) {
    double shareOf(CustomExercise item) => names.fold(
      0,
      (best, name) => math.max(best, item.entry.muscleShares[name] ?? 0),
    );
    final shares = [
      for (final (index, item) in pool.indexed)
        if (shareOf(item) case final share when share > 0) (item, share, index),
    ]..sort((a, b) => a.$2 == b.$2 ? a.$3 - b.$3 : b.$2.compareTo(a.$2));
    return [for (final (item, _, _) in shares) item];
  }

  ProgramExerciseEntry _entryOf(
    CustomExercise exercise, [
    WorkoutExerciseRequest? named,
  ]) {
    final entry = exercise.entry;
    final isTimed = entry.trackingMode == TrackingMode.duration;
    final doses = _doses[request.wantedGoal];
    final dose = isTimed || doses == null
        ? null
        : exercise.isCompound
        ? doses.$1
        : doses.$2;
    final askedSets = (named?.sets ?? 0) > 0 ? named!.sets : request.sets;
    final namedAmount = isTimed ? named?.seconds ?? 0 : named?.reps ?? 0;
    final askedAmount = namedAmount > 0
        ? namedAmount
        : isTimed
        ? 0
        : request.reps;
    return ProgramExerciseEntry(
      exerciseId: entry.id,
      section: WorkoutSectionKind.main,
      sets: askedSets > 0 ? askedSets : dose?.sets ?? entry.defaultSets,
      reps: askedAmount > 0
          ? askedAmount
          : isTimed
          ? math.max(entry.defaultReps, _leastSeconds)
          : dose?.reps ?? entry.defaultReps,
      restSeconds: dose?.rest ?? entry.defaultRestSeconds,
      repsInReserve: entry.defaultRepsInReserve,
      weightKg: (named?.weightKg ?? 0) > 0 ? named!.weightKg : null,
      isFixed: askedSets > 0,
    );
  }

  List<ProgramExerciseEntry> _yogaOf(
    int minutes,
    int index, {
    required bool isClass,
  }) {
    final saved = YogaCourseService.profileOf(answers);
    final profile = saved.withCautions(
      JointSafety.cautionsOf(_profile.painJoints),
    );
    final plan = const YogaClassBuilder().build(
      week: profile.startWeek + index,
      minutes: minutes,
      profile: profile,
    );
    return [
      for (final (position, block) in plan.blocks.indexed)
        ProgramExerciseEntry(
          exerciseId: block.postureId,
          section: block.section.workoutSection,
          sets: block.repeats,
          reps: block.holdSeconds,
          restSeconds: block.transitionSeconds,
          isFixed: true,
          entryId: isClass
              ? block.section.entryIdFor(block.postureId, position)
              : null,
        ),
    ];
  }
}
